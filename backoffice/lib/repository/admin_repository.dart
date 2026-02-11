import 'dart:async';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:depotcamp_backoffice/environment.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:rxdart/rxdart.dart' hide Notification;

import 'anomaly.dart';
import 'chat_conversation.dart';
import 'chat_message.dart';
import 'chat_metadata.dart';
import 'client.dart';
import 'notification.dart';
import 'offer.dart';
import 'price_gauge.dart';
import 'price_level.dart';
import 'scheduled_notification.dart';

class ClientRepository {
  final Dio _dio;
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  ClientRepository({
    required Dio dio,
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
  }) : _dio = dio,
       _auth = auth,
       _firestore = firestore;

  Future<Either<String, List<Client>>> getAllClients(
    Environment environment,
  ) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.get(
        environment.apiGetAllClients,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data!['data'] as List<dynamic>;
        final List<Client> clients = data
            .map((json) => Client.fromJson(json))
            .toList();
        return Right(clients);
      } else {
        return const Left('Erreur lors de la récupération des clients');
      }
    } on DioException catch (e) {
      developer.log(e.toString());
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return const Left(
          'La requête a expiré. Veuillez vérifier votre connexion.',
        );
      } else if (e.type == DioExceptionType.connectionError) {
        return const Left(
          'Aucune connexion Internet. Veuillez vérifier votre connexion.',
        );
      } else if (e.type == DioExceptionType.badResponse) {
        final errorMessage = e.response?.data?['error'] ?? 'Erreur serveur';
        return Left(errorMessage);
      } else if (e.error is SocketException) {
        return const Left(
          'Aucune connexion Internet. Veuillez vérifier votre connexion.',
        );
      } else {
        return Left('Erreur de connexion: ${e.message ?? "Erreur inconnue"}');
      }
    } on SocketException catch (e) {
      developer.log(e.toString());
      return const Left(
        'Aucune connexion Internet. Veuillez vérifier votre connexion.',
      );
    } catch (e) {
      developer.log(e.toString());
      return Left('Une erreur inattendue s\'est produite: ${e.toString()}');
    }
  }

  Stream<List<Client>> watchClients() {
    return _firestore
        .collection('clients')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          try {
            if (snapshot.docs.isEmpty) {
              return <Client>[];
            }
            return snapshot.docs.map((doc) {
              final data = doc.data();
              data['id'] = doc.id;
              return Client.fromJson(data);
            }).toList();
          } catch (e) {
            developer.log('Error parsing client data: $e');
            return <Client>[];
          }
        })
        .handleError((error) {
          developer.log('Firestore stream error: $error');
          return Stream.value(<Client>[]);
        });
  }

  Stream<List<Notification>> watchNotifications() {
    return _firestore
        .collection('notifications')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
          try {
            if (snapshot.docs.isEmpty) {
              return <Notification>[];
            }
            return snapshot.docs.map((doc) {
              final data = doc.data();
              data['id'] = doc.id;
              return Notification.fromJson(data);
            }).toList();
          } catch (e) {
            developer.log('Error parsing notification data: $e');
            return <Notification>[];
          }
        })
        .handleError((error) {
          developer.log('Firestore stream error: $error');
          return Stream.value(<Notification>[]);
        });
  }

  Stream<List<ChatConversation>> watchClientsChats() {
    try {
      return _firestore
          .collection('chat')
          .snapshots()
          .switchMap<List<ChatConversation>>((chatsSnapshot) {
            try {
              if (chatsSnapshot.docs.isEmpty) {
                return Stream.value([]);
              }

              final List<Stream<ChatConversation>> conversationStreams = [];

              for (final chatDoc in chatsSnapshot.docs) {
                try {
                  if (!chatDoc.exists || chatDoc.data().isEmpty) {
                    continue;
                  }

                  // Create a combined stream that listens to both the document and its messages
                  final conversationStream = CombineLatestStream.combine2(
                    // Listen to the specific chat document for metadata changes
                    _firestore
                        .collection('chat')
                        .doc(chatDoc.id)
                        .snapshots()
                        .where((doc) => doc.exists)
                        .map(
                          (doc) => {
                            'data': doc.data() as Map<String, dynamic>,
                            'id': doc.id,
                          },
                        )
                        .onErrorReturn({
                          'data': chatDoc.data(),
                          'id': chatDoc.id,
                        }),
                    // Listen to messages subcollection
                    _firestore
                        .collection('chat')
                        .doc(chatDoc.id)
                        .collection('messages')
                        .orderBy('timestamp', descending: true)
                        .snapshots()
                        .map(
                          (snapshot) => snapshot.docs
                              .map(
                                (doc) => <String, dynamic>{
                                  'data': doc.data(),
                                  'id': doc.id,
                                },
                              )
                              .toList(),
                        )
                        .onErrorReturn(<Map<String, dynamic>>[]),
                    (
                      Map<String, dynamic> metadataMap,
                      List<Map<String, dynamic>> messagesData,
                    ) {
                      try {
                        // Create metadata
                        final metadata = ChatMetadata.fromMap({
                          ...metadataMap['data'],
                          'uid': metadataMap['id'],
                        });

                        // Create messages
                        final messages = messagesData
                            .map((msgData) {
                              try {
                                return ChatMessage(
                                  id: msgData['id'],
                                  message: msgData['data']['message'] ?? '',
                                  sender: msgData['data']['sender'] ?? '',
                                  senderName:
                                      msgData['data']['senderName'] ??
                                      'Support',
                                  isSenderClient:
                                      msgData['data']['isSenderClient'] ??
                                      false,
                                  timestamp:
                                      msgData['data']['timestamp'] != null
                                      ? (msgData['data']['timestamp']
                                                as Timestamp)
                                            .toDate()
                                      : DateTime.now(),
                                  isReadByClient:
                                      msgData['data']['isReadByClient'] ??
                                      false,
                                  isReadBySupport:
                                      msgData['data']['isReadBySupport'] ??
                                      false,
                                  type: msgData['data']['type'] ?? 'text',
                                  // Attachment fields
                                  attachmentUrl:
                                      msgData['data']['attachmentUrl']
                                          as String?,
                                  attachmentFileName:
                                      msgData['data']['attachmentFileName']
                                          as String?,
                                  attachmentFileSize:
                                      msgData['data']['attachmentFileSize']
                                          as int?,
                                  thumbnailUrl:
                                      msgData['data']['thumbnailUrl']
                                          as String?,
                                );
                              } catch (e) {
                                debugPrint('Error parsing message: $e');
                                return null;
                              }
                            })
                            .where((msg) => msg != null)
                            .cast<ChatMessage>()
                            .toList();

                        return ChatConversation(
                          metadata: metadata,
                          messages: messages,
                        );
                      } catch (e) {
                        debugPrint('Error creating conversation: $e');
                        return ChatConversation(
                          metadata: ChatMetadata.fromMap({
                            ...metadataMap['data'],
                            'uid': metadataMap['id'],
                          }),
                          messages: [],
                        );
                      }
                    },
                  );

                  conversationStreams.add(conversationStream);
                } catch (e) {
                  debugPrint(
                    'Error setting up stream for chat ${chatDoc.id}: $e',
                  );
                }
              }

              if (conversationStreams.isEmpty) {
                return Stream.value([]);
              }

              return CombineLatestStream.list(conversationStreams);
            } catch (e) {
              debugPrint('Error combining chat streams: $e');
              return Stream.value([]);
            }
          })
          .onErrorReturn(<ChatConversation>[]);
    } catch (e) {
      debugPrint('Error setting up realtime chat conversations stream: $e');
      return Stream.value([]);
    }
  }

  Future<Either<String, String>> markChatAsReadBySupport({
    required Environment environment,
    required String clientUid,
  }) async {
    // Validation simple
    if (clientUid.trim().isEmpty) {
      return const Left('Client UID est requis');
    }

    try {
      final response = await _dio.post(
        environment.apiMarkChatAsReadBySupport,
        data: {'uid': clientUid.trim()},
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      // Succès
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          if (data['success'] == true && data['message'] != null) {
            return Right(data['message'].toString());
          }
          final message =
              data['message']?.toString() ??
              'Chat marqué comme lu par le support';
          return Right(message);
        }
        return const Right('Chat marqué comme lu par le support');
      }

      // Erreurs côté client
      if (response.statusCode == 400) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return Left(data['error']?.toString() ?? 'Requête invalide');
        }
        return const Left('Requête invalide');
      }

      if (response.statusCode == 405) {
        return const Left('Méthode non autorisée');
      }

      // Erreur serveur
      if (response.statusCode == 500) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return Left(data['error']?.toString() ?? 'Erreur interne du serveur');
        }
        return const Left('Erreur interne du serveur');
      }

      return Left('Erreur inattendue (Code: ${response.statusCode})');
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout) {
        return const Left('Connexion expirée. Vérifiez votre connexion');
      }
      if (e.type == DioExceptionType.sendTimeout) {
        return const Left('Envoi expiré. Connexion trop lente');
      }
      if (e.type == DioExceptionType.receiveTimeout) {
        return const Left('Réception expirée. Le serveur met trop de temps');
      }
      if (e.type == DioExceptionType.connectionError) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet');
        }
        return const Left('Erreur de connexion au serveur');
      }
      if (e.type == DioExceptionType.cancel) {
        return const Left('Requête annulée');
      }
      if (e.type == DioExceptionType.badCertificate) {
        return const Left('Certificat de sécurité invalide');
      }
      if (e.type == DioExceptionType.unknown) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet disponible');
        }
        return Left('Erreur inconnue: ${e.message ?? "Erreur"}');
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet');
    } on TimeoutException {
      return const Left('La requête a expiré');
    } on FormatException {
      return const Left('Format de réponse invalide');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  Future<Either<String, String>> sendMessage({
    required Environment environment,
    required String message,
    required bool isSenderClient,
    required String clientUid,
    String? type,
    String? attachmentUrl,
    String? attachmentFileName,
    int? attachmentFileSize,
    String? thumbnailUrl,
  }) async {
    // Input validation
    final messageType = type ?? 'text';

    // Validate message based on type
    if (messageType == 'text' && message.trim().isEmpty) {
      return const Left('Le message ne peut pas être vide');
    }
    if (clientUid.trim().isEmpty) {
      return const Left('Client UID est requis');
    }
    if (message.length > 5000) {
      return const Left('Le message est trop long (max 5000 caractères)');
    }

    // Validate attachment fields
    if (messageType != 'text') {
      if (attachmentUrl == null || attachmentUrl.isEmpty) {
        return const Left('URL du fichier est requis pour les pièces jointes');
      }
      if (attachmentFileName == null || attachmentFileName.isEmpty) {
        return const Left('Nom du fichier est requis pour les pièces jointes');
      }
      if (attachmentFileSize == null) {
        return const Left(
          'Taille du fichier est requis pour les pièces jointes',
        );
      }
    }

    try {
      final data = {
        'message': message.trim(),
        'isSenderClient': isSenderClient,
        'clientUid': clientUid.trim(),
        'senderUid': _auth.currentUser!.uid,
        'type': messageType,
      };

      // Add attachment fields if present
      if (attachmentUrl != null) {
        data['attachmentUrl'] = attachmentUrl;
      }
      if (attachmentFileName != null) {
        data['attachmentFileName'] = attachmentFileName;
      }
      if (attachmentFileSize != null) {
        data['attachmentFileSize'] = attachmentFileSize;
      }
      if (thumbnailUrl != null) {
        data['thumbnailUrl'] = thumbnailUrl;
      }

      final response = await _dio.post(
        environment.apiSendMessage,
        data: data,
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      // Handle success
      if (response.statusCode == 200 || response.statusCode == 201) {
        return const Right('Message envoyé avec succès');
      }

      // Handle specific error codes
      if (response.statusCode == 400) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error =
              data['error']?.toString() ??
              'Message, isSenderClient, clientUid, and sender are required';
          final details = data['details']?.toString();
          if (details != null) {
            return Left('$error: $details');
          }
          return Left(error);
        }
        return const Left('Données invalides');
      }

      if (response.statusCode == 405) {
        return const Left('Méthode non autorisée');
      }

      if (response.statusCode == 500) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return Left(
            data['error']?.toString() ?? 'Erreur lors de l\'envoi du message',
          );
        }
        return const Left('Erreur serveur');
      }

      return Left('Erreur inattendue (Code: ${response.statusCode})');
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout) {
        return const Left('Connexion expirée. Vérifiez votre connexion');
      }
      if (e.type == DioExceptionType.sendTimeout) {
        return const Left('Envoi expiré. Connexion trop lente');
      }
      if (e.type == DioExceptionType.receiveTimeout) {
        return const Left('Réception expirée. Le serveur met trop de temps');
      }
      if (e.type == DioExceptionType.connectionError) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet');
        }
        return const Left('Erreur de connexion au serveur');
      }
      if (e.type == DioExceptionType.cancel) {
        return const Left('Requête annulée');
      }
      if (e.type == DioExceptionType.badCertificate) {
        return const Left('Certificat de sécurité invalide');
      }
      if (e.type == DioExceptionType.unknown) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet disponible');
        }
        return Left('Erreur inconnue: ${e.message ?? "Erreur"}');
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet');
    } on TimeoutException {
      return const Left('La requête a expiré');
    } on FormatException {
      return const Left('Format de réponse invalide');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  Future<Either<String, String>> createClient({
    required Environment environment,
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
    required String vehicleStatus,
    required String vehicleBrand,
    required String vehicleModel,
    required String plate,
    required String? sellPrice,
    required double? lat,
    required double? lng,
    required String? rachatImmediat,
    required bool isModeHivernage,
    required bool isModeChargeComplete,
    required bool isModeTestEtancheite,
    bool lockNonScheduledVisitors = false, // Default to false for new clients
    required String? plate1,
    required String? plate2,
    required String? plate3,
  }) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.post(
        environment.apiCreateClient,
        data: {
          "firstName": firstName,
          "lastName": lastName,
          "email": email,
          "phone": phone,
          "password": password,
          "vehicleStatus": vehicleStatus,
          "vehicleBrand": vehicleBrand,
          "vehicleModel": vehicleModel,
          "vehiclePlate": plate,
          "sellPrice": sellPrice,
          "vehicleLocationLat": lat,
          "vehicleLocationLng": lng,
          "offerPrice": rachatImmediat,
          "isModeHivernage": isModeHivernage,
          "isModeChargeComplete": isModeChargeComplete,
          "isModeTestEtancheite": isModeTestEtancheite,
          "lockNonScheduledVisitors": lockNonScheduledVisitors,
          "referralPlate1": plate1,
          "referralPlate2": plate2,
          "referralPlate3": plate3,
        },
      );

      final bool success =
          response.data != null && response.data!.containsKey("success");

      if (success) {
        return Right(
          response.data!['success']?.toString() ?? 'Client créé avec succès',
        );
      } else {
        return Left(
          response.data!['error']?.toString() ??
              'Erreur lors de la création du client',
        );
      }
    } on DioException catch (e) {
      developer.log(e.toString());
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return const Left(
          'La requête a expiré. Veuillez vérifier votre connexion.',
        );
      } else if (e.type == DioExceptionType.connectionError) {
        return const Left(
          'Aucune connexion Internet. Veuillez vérifier votre connexion.',
        );
      } else if (e.type == DioExceptionType.badResponse) {
        if (e.response?.statusCode == 409) {
          return const Left('Un utilisateur existe déjà avec cet email');
        } else if (e.response?.statusCode == 400) {
          final errorData = e.response?.data;
          if (errorData is Map<String, dynamic>) {
            final error = errorData['error']?.toString() ?? 'Données invalides';
            final details = errorData['details']?.toString();
            return Left(details != null ? '$error: $details' : error);
          }
        }
        final errorMessage = e.response?.data?['error'] ?? 'Erreur serveur';
        return Left(errorMessage.toString());
      } else if (e.error is SocketException) {
        return const Left(
          'Aucune connexion Internet. Veuillez vérifier votre connexion.',
        );
      } else {
        return Left('Erreur de connexion: ${e.message ?? "Erreur inconnue"}');
      }
    } on SocketException catch (e) {
      developer.log(e.toString());
      return const Left(
        'Aucune connexion Internet. Veuillez vérifier votre connexion.',
      );
    } catch (e) {
      developer.log(e.toString());
      return Left('Une erreur inattendue s\'est produite: ${e.toString()}');
    }
  }

  Future<Either<String, String>> updateClient({
    required Environment environment,
    required String email, // Required to identify the client
    String? firstName,
    String? lastName,
    String? phone,
    String? password,
    String? vehicleStatus,
    String? vehicleBrand,
    String? vehicleModel,
    String? vehiclePlate,
    String? sellPrice,
    String? offerPrice,
    bool? isModeHivernage,
    bool? isModeChargeComplete,
    bool? isModeTestEtancheite,
    bool? lockNonScheduledVisitors,
    String? referralPlate1,
    String? referralPlate2,
    String? referralPlate3,
  }) async {
    try {
      // Build data object with only non-null values
      final Map<String, dynamic> data = {
        'email': email, // Always include email
      };

      // Add optional fields only if provided
      if (firstName != null) data['firstName'] = firstName;
      if (lastName != null) data['lastName'] = lastName;
      if (phone != null) data['phone'] = phone;
      if (password != null) data['password'] = password;
      if (vehicleStatus != null) data['vehicleStatus'] = vehicleStatus;
      if (vehicleBrand != null) data['vehicleBrand'] = vehicleBrand;
      if (vehicleModel != null) data['vehicleModel'] = vehicleModel;
      if (vehiclePlate != null) data['vehiclePlate'] = vehiclePlate;
      if (sellPrice != null) data['sellPrice'] = sellPrice;
      if (offerPrice != null) data['offerPrice'] = offerPrice;
      if (isModeHivernage != null) data['isModeHivernage'] = isModeHivernage;
      if (isModeChargeComplete != null)
        data['isModeChargeComplete'] = isModeChargeComplete;
      if (isModeTestEtancheite != null)
        data['isModeTestEtancheite'] = isModeTestEtancheite;
      if (lockNonScheduledVisitors != null)
        data['lockNonScheduledVisitors'] = lockNonScheduledVisitors;
      if (referralPlate1 != null) data['referralPlate1'] = referralPlate1;
      if (referralPlate2 != null) data['referralPlate2'] = referralPlate2;
      if (referralPlate3 != null) data['referralPlate3'] = referralPlate3;

      // Check if at least one field to update is provided
      if (data.length == 1) {
        return const Left('Au moins un champ à mettre à jour doit être fourni');
      }

      final Response<Map<String, dynamic>> response = await _dio.post(
        environment.apiUpdateClient,
        data: data,
      );

      final bool success =
          response.data != null && response.data!.containsKey("success");

      if (success) {
        return Right(
          response.data!['success']?.toString() ??
              'Client mis à jour avec succès',
        );
      } else {
        return Left(
          response.data!['error']?.toString() ??
              'Erreur lors de la mise à jour du client',
        );
      }
    } on DioException catch (e) {
      developer.log(e.toString());
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return const Left(
          'La requête a expiré. Veuillez vérifier votre connexion.',
        );
      } else if (e.type == DioExceptionType.connectionError) {
        return const Left(
          'Aucune connexion Internet. Veuillez vérifier votre connexion.',
        );
      } else if (e.type == DioExceptionType.badResponse) {
        if (e.response?.statusCode == 404) {
          return const Left('Client non trouvé avec cet email');
        } else if (e.response?.statusCode == 400) {
          final errorData = e.response?.data;
          if (errorData is Map<String, dynamic>) {
            final error = errorData['error']?.toString() ?? 'Données invalides';
            final details = errorData['details']?.toString();
            final fields = errorData['fields'];
            if (fields != null && fields is List) {
              return Left('$error: ${fields.join(', ')}');
            }
            return Left(details != null ? '$error: $details' : error);
          }
        }
        final errorMessage = e.response?.data?['error'] ?? 'Erreur serveur';
        return Left(errorMessage.toString());
      } else if (e.error is SocketException) {
        return const Left(
          'Aucune connexion Internet. Veuillez vérifier votre connexion.',
        );
      } else {
        return Left('Erreur de connexion: ${e.message ?? "Erreur inconnue"}');
      }
    } on SocketException catch (e) {
      developer.log(e.toString());
      return const Left(
        'Aucune connexion Internet. Veuillez vérifier votre connexion.',
      );
    } catch (e) {
      developer.log(e.toString());
      return Left('Une erreur inattendue s\'est produite: ${e.toString()}');
    }
  }

  Future<Either<String, String>> deleteClient({
    required Environment environment,
    String? uid,
    String? email,
  }) async {
    try {
      // Validate that at least one parameter is provided
      if (uid == null && email == null) {
        return const Left('Au moins un UID ou email est requis');
      }

      final Map<String, dynamic> data = {};
      if (uid != null) data['uid'] = uid;
      if (email != null) data['email'] = email;

      final Response<Map<String, dynamic>> response = await _dio.delete(
        environment.apiDeleteClient,
        data: data,
      );

      final bool success =
          response.data != null && response.data!.containsKey("success");

      if (success) {
        return Right(
          response.data!['success']?.toString() ??
              'Client supprimé avec succès',
        );
      } else {
        return Left(
          response.data!['error']?.toString() ??
              'Erreur lors de la suppression du client',
        );
      }
    } on DioException catch (e) {
      developer.log(e.toString());
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return const Left(
          'La requête a expiré. Veuillez vérifier votre connexion.',
        );
      } else if (e.type == DioExceptionType.connectionError) {
        return const Left(
          'Aucune connexion Internet. Veuillez vérifier votre connexion.',
        );
      } else if (e.type == DioExceptionType.badResponse) {
        if (e.response?.statusCode == 404) {
          return const Left('Client introuvable');
        } else if (e.response?.statusCode == 400) {
          return const Left('Au moins un UID ou email est requis');
        }
        final errorMessage = e.response?.data?['error'] ?? 'Erreur serveur';
        return Left(errorMessage.toString());
      } else if (e.error is SocketException) {
        return const Left(
          'Aucune connexion Internet. Veuillez vérifier votre connexion.',
        );
      } else {
        return Left('Erreur de connexion: ${e.message ?? "Erreur inconnue"}');
      }
    } on SocketException catch (e) {
      developer.log(e.toString());
      return const Left(
        'Aucune connexion Internet. Veuillez vérifier votre connexion.',
      );
    } catch (e) {
      developer.log(e.toString());
      return Left("Une erreur inattendue s'est produite: ${e.toString()}");
    }
  }

  Future<Either<String, String>> updateImmediateSellPrice({
    required Environment environment,
    required String email,
    required double newPrice,
  }) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.post(
        environment.apiUpdateImmediateSellOffer,
        data: {"email": email, "newPrice": newPrice},
      );

      final bool success =
          response.data != null && response.data!.containsKey("success");

      if (success) {
        return Right(
          response.data!['success']?.toString() ??
              'Prix d\'offre mis à jour avec succès',
        );
      } else {
        return Left(
          response.data!['error']?.toString() ??
              'Erreur lors de la mise à jour du prix d\'offre',
        );
      }
    } on DioException catch (e) {
      developer.log(e.toString());
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return const Left(
          'La requête a expiré. Veuillez vérifier votre connexion.',
        );
      } else if (e.type == DioExceptionType.connectionError) {
        return const Left(
          'Aucune connexion Internet. Veuillez vérifier votre connexion.',
        );
      } else if (e.type == DioExceptionType.badResponse) {
        if (e.response?.statusCode == 404) {
          return const Left('Client introuvable avec cet email');
        } else if (e.response?.statusCode == 400) {
          final errorData = e.response?.data;
          if (errorData is Map<String, dynamic>) {
            final error = errorData['error']?.toString() ?? 'Données invalides';
            final details = errorData['details']?.toString();
            return Left(details != null ? '$error: $details' : error);
          }
        }
        final errorMessage = e.response?.data?['error'] ?? 'Erreur serveur';
        return Left(errorMessage.toString());
      } else if (e.error is SocketException) {
        return const Left(
          'Aucune connexion Internet. Veuillez vérifier votre connexion.',
        );
      } else {
        return Left('Erreur de connexion: ${e.message ?? "Erreur inconnue"}');
      }
    } on SocketException catch (e) {
      developer.log(e.toString());
      return const Left(
        'Aucune connexion Internet. Veuillez vérifier votre connexion.',
      );
    } catch (e) {
      developer.log(e.toString());
      return Left('Une erreur inattendue s\'est produite: ${e.toString()}');
    }
  }

  Future<Either<String, String>> notifyClient({
    required Environment environment,
    required String email,
    required String title,
    required String message,
    bool sendEmail = false,
  }) async {
    // Input validation
    if (email.trim().isEmpty) {
      return const Left('Email est requis');
    }
    if (title.trim().isEmpty) {
      return const Left('Titre est requis');
    }
    if (message.trim().isEmpty) {
      return const Left('Message est requis');
    }

    try {
      final response = await _dio.post(
        environment.apiNotifyClient,
        data: {
          'email': email.trim(),
          'title': title.trim(),
          'message': message.trim(),
          'sendEmail': sendEmail,
        },
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      // Handle success
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final successMessage =
              data['success']?.toString() ?? 'Notification envoyée avec succès';
          return Right(successMessage);
        }
        return const Right('Notification envoyée avec succès');
      }

      // Handle specific error status codes
      if (response.statusCode == 404) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error = data['error']?.toString();
          if (error != null) {
            return Left(error);
          }
          return Left(error ?? 'Client non trouvé avec cet email');
        }
        return const Left('Client non trouvé');
      }

      if (response.statusCode == 400) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return Left(data['error']?.toString() ?? 'Données invalides');
        }
        return const Left('Données invalides');
      }

      if (response.statusCode == 405) {
        return const Left('Méthode non autorisée');
      }

      if (response.statusCode == 500) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error = data['error']?.toString();
          final details = data['details']?.toString();
          if (details != null) {
            return Left('$error: $details');
          }
          return Left(error ?? 'Erreur serveur lors de l\'envoi');
        }
        return const Left('Erreur serveur lors de l\'envoi de la notification');
      }

      // Handle unexpected status codes
      return Left('Erreur inattendue (Code: ${response.statusCode})');
    } on DioException catch (e) {
      // Network and Dio specific errors
      if (e.type == DioExceptionType.connectionTimeout) {
        return const Left(
          'Connexion expirée. Vérifiez votre connexion internet',
        );
      }
      if (e.type == DioExceptionType.sendTimeout) {
        return const Left('Envoi expiré. Connexion trop lente');
      }
      if (e.type == DioExceptionType.receiveTimeout) {
        return const Left(
          'Réception expirée. Le serveur met trop de temps à répondre',
        );
      }
      if (e.type == DioExceptionType.connectionError) {
        if (e.error is SocketException) {
          return const Left(
            'Aucune connexion internet. Vérifiez votre connexion',
          );
        }
        return const Left('Erreur de connexion au serveur');
      }
      if (e.type == DioExceptionType.cancel) {
        return const Left('Requête annulée');
      }
      if (e.type == DioExceptionType.badCertificate) {
        return const Left('Certificat de sécurité invalide');
      }
      if (e.type == DioExceptionType.badResponse) {
        // This shouldn't happen as we handle all status codes above
        return Left('Réponse invalide du serveur: ${e.response?.statusCode}');
      }
      if (e.type == DioExceptionType.unknown) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet disponible');
        }
        return Left('Erreur inconnue: ${e.message ?? "Erreur de connexion"}');
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet. Vérifiez votre connexion');
    } on TimeoutException {
      return const Left('La requête a expiré. Réessayez plus tard');
    } on FormatException {
      return const Left('Format de réponse invalide du serveur');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  Future<Either<String, String>> notifyGroup({
    required Environment environment,
    required String title,
    required String message,
    required NotificationTarget group,
  }) async {
    try {
      final response = await _dio.post(
        environment.apiNotifyGroup,
        data: {
          'title': title.trim(),
          'message': message.trim(),
          'group': group.value,
        },
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      // Handle success
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          // Check if it's actually an error (no devices found)
          if (data.containsKey('error') && data['totalSent'] == 0) {
            final error = data['error']?.toString();
            if (error != null) {
              return Left(error);
            }
            return Left(error ?? 'Aucun appareil trouvé');
          }

          // Success case
          if (data.containsKey('success')) {
            final totalSent = data['totalSent'] ?? 0;
            final totalFailed = data['totalFailed'] ?? 0;
            final totalTokens = data['totalTokens'] ?? 0;

            if (totalSent == 0 && totalTokens > 0) {
              return const Left('Échec de l\'envoi à tous les appareils');
            }

            String successMessage =
                data['success']?.toString() ?? 'Notifications envoyées';
            if (totalSent > 0) {
              successMessage += ' ($totalSent réussies';
              if (totalFailed > 0) {
                successMessage += ', $totalFailed échouées';
              }
              successMessage += ')';
            }
            return Right(successMessage);
          }
        }
        return const Right('Notifications envoyées avec succès');
      }

      // Handle specific error status codes
      if (response.statusCode == 400) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error = data['error']?.toString();
          if (error != null) {
            if (error.contains('Groupe invalide')) {
              return const Left(
                'Groupe invalide. Doit être: all, enVente ou vendu',
              );
            }
            return Left(error);
          }
        }
        return const Left('Données invalides');
      }

      if (response.statusCode == 405) {
        return const Left('Méthode non autorisée');
      }

      if (response.statusCode == 500) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error = data['error']?.toString();
          return Left(
            error ?? 'Erreur serveur lors de l\'envoi des notifications',
          );
        }
        return const Left('Erreur serveur lors de l\'envoi des notifications');
      }

      // Handle unexpected status codes
      return Left('Erreur inattendue (Code: ${response.statusCode})');
    } on DioException catch (e) {
      // Network and Dio specific errors
      if (e.type == DioExceptionType.connectionTimeout) {
        return const Left(
          'Connexion expirée. Vérifiez votre connexion internet',
        );
      }
      if (e.type == DioExceptionType.sendTimeout) {
        return const Left('Envoi expiré. Connexion trop lente');
      }
      if (e.type == DioExceptionType.receiveTimeout) {
        return const Left(
          'Réception expirée. Le serveur met trop de temps à répondre',
        );
      }
      if (e.type == DioExceptionType.connectionError) {
        if (e.error is SocketException) {
          return const Left(
            'Aucune connexion internet. Vérifiez votre connexion',
          );
        }
        return const Left('Erreur de connexion au serveur');
      }
      if (e.type == DioExceptionType.cancel) {
        return const Left('Requête annulée');
      }
      if (e.type == DioExceptionType.badCertificate) {
        return const Left('Certificat de sécurité invalide');
      }
      if (e.type == DioExceptionType.badResponse) {
        return Left('Réponse invalide du serveur: ${e.response?.statusCode}');
      }
      if (e.type == DioExceptionType.unknown) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet disponible');
        }
        return Left('Erreur inconnue: ${e.message ?? "Erreur de connexion"}');
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet. Vérifiez votre connexion');
    } on TimeoutException {
      return const Left('La requête a expiré. Réessayez plus tard');
    } on FormatException {
      return const Left('Format de réponse invalide du serveur');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  Future<Either<String, String>> updateClientVehicleLocation({
    required Environment environment,
    required String email,
    required double lat,
    required double lng,
  }) async {
    // Input validation
    if (email.trim().isEmpty) {
      return const Left('Email est requis');
    }
    if (lat < -90 || lat > 90) {
      return const Left('Latitude invalide (doit être entre -90 et 90)');
    }
    if (lng < -180 || lng > 180) {
      return const Left('Longitude invalide (doit être entre -180 et 180)');
    }

    try {
      final response = await _dio.post(
        environment.apiUpdateVehicleLocation,
        data: {'email': email.trim(), 'lat': lat, 'lng': lng},
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      // Handle success
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final message =
              data['message']?.toString() ??
              'Emplacement du véhicule mis à jour avec succès';
          return Right(message);
        }
        return const Right('Emplacement mis à jour avec succès');
      }

      // Handle specific error codes
      if (response.statusCode == 404) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return Left(data['error']?.toString() ?? 'Client non trouvé');
        }
        return const Left('Client non trouvé avec cet email');
      }

      if (response.statusCode == 400) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final error = data['error']?.toString() ?? 'Données invalides';
          final details = data['details']?.toString();
          if (details != null) {
            return Left('$error: $details');
          }
          return Left(error);
        }
        return const Left('Données invalides');
      }

      if (response.statusCode == 405) {
        return const Left('Méthode non autorisée');
      }

      if (response.statusCode == 500) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return Left(
            data['error']?.toString() ??
                'Erreur lors de la mise à jour de l\'emplacement',
          );
        }
        return const Left('Erreur serveur');
      }

      return Left('Erreur inattendue (Code: ${response.statusCode})');
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout) {
        return const Left('Connexion expirée. Vérifiez votre connexion');
      }
      if (e.type == DioExceptionType.sendTimeout) {
        return const Left('Envoi expiré. Connexion trop lente');
      }
      if (e.type == DioExceptionType.receiveTimeout) {
        return const Left('Réception expirée. Le serveur met trop de temps');
      }
      if (e.type == DioExceptionType.connectionError) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet');
        }
        return const Left('Erreur de connexion au serveur');
      }
      if (e.type == DioExceptionType.cancel) {
        return const Left('Requête annulée');
      }
      if (e.type == DioExceptionType.badCertificate) {
        return const Left('Certificat de sécurité invalide');
      }
      if (e.type == DioExceptionType.unknown) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet disponible');
        }
        return Left('Erreur inconnue: ${e.message ?? "Erreur"}');
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet');
    } on TimeoutException {
      return const Left('La requête a expiré');
    } on FormatException {
      return const Left('Format de réponse invalide');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  // ============================================================================
  // PRICE GAUGE METHODS
  // ============================================================================

  /// Watch price gauge configuration from Firestore in real-time
  Stream<PriceGauge?> watchPriceGauge() {
    try {
      return _firestore
          .collection('config')
          .doc('priceGauge')
          .snapshots()
          .switchMap<PriceGauge?>((mainDoc) {
            if (!mainDoc.exists || mainDoc.data() == null) {
              debugPrint('Price gauge document does not exist');
              return Stream.value(null);
            }

            // Listen to levels subcollection
            return _firestore
                .collection('config')
                .doc('priceGauge')
                .collection('levels')
                .orderBy('order')
                .snapshots()
                .map((levelsSnapshot) {
                  try {
                    final levels = levelsSnapshot.docs
                        .map((doc) => PriceLevel.fromMap(doc.data()))
                        .toList();

                    if (levels.isEmpty) {
                      debugPrint('No price levels found');
                      return null;
                    }

                    return PriceGauge.fromMap(mainDoc.data()!, levels);
                  } catch (e) {
                    debugPrint('Error parsing price gauge: $e');
                    return null;
                  }
                });
          })
          .handleError((error) {
            debugPrint('Error watching price gauge: $error');
            return null;
          });
    } catch (e) {
      debugPrint('Error setting up price gauge stream: $e');
      return Stream.value(null);
    }
  }

  /// Update price gauge configuration via API
  Future<Either<String, String>> updatePriceGauge({
    required Environment environment,
    required String adminUid,
    int? boostPercentage,
    List<PriceLevel>? levels,
    int? minPrice,
    int? maxPrice,
  }) async {
    try {
      // Build request body
      final Map<String, dynamic> requestData = {'adminUid': adminUid};

      if (boostPercentage != null) {
        requestData['boostPercentage'] = boostPercentage;
      }

      if (levels != null && levels.isNotEmpty) {
        requestData['levels'] = levels.map((level) => level.toMap()).toList();
      }

      if (minPrice != null) {
        requestData['minPrice'] = minPrice;
      }

      if (maxPrice != null) {
        requestData['maxPrice'] = maxPrice;
      }

      debugPrint('Updating price gauge: $requestData');

      final Response<Map<String, dynamic>> response = await _dio.post(
        environment.apiUpdatePriceGauge,
        data: requestData,
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      // Success
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data != null && data['success'] != null) {
          debugPrint('Price gauge updated successfully');
          return Right(data['success'].toString());
        }
        return const Right('Configuration mise à jour avec succès');
      }

      // Client errors
      if (response.statusCode == 400) {
        final data = response.data;
        if (data != null && data['error'] != null) {
          return Left(data['error'].toString());
        }
        return const Left('Requête invalide');
      }

      if (response.statusCode == 403) {
        return const Left('Accès refusé - Droits administrateur requis');
      }

      if (response.statusCode == 405) {
        return const Left('Méthode non autorisée');
      }

      // Server error
      if (response.statusCode == 500) {
        final data = response.data;
        if (data != null && data['error'] != null) {
          return Left('Erreur serveur: ${data['error']}');
        }
        return const Left('Erreur interne du serveur');
      }

      return Left('Erreur ${response.statusCode}');
    } on DioException catch (e) {
      developer.log('DioException updating price gauge: $e');

      if (e.response?.data != null && e.response!.data is Map) {
        final data = e.response!.data as Map<String, dynamic>;
        if (data['error'] != null) {
          return Left(data['error'].toString());
        }
        if (data['details'] != null) {
          return Left(data['details'].toString());
        }
      }

      if (e.type == DioExceptionType.connectionTimeout) {
        return const Left('Délai de connexion dépassé');
      }
      if (e.type == DioExceptionType.receiveTimeout) {
        return const Left('Délai de réception dépassé');
      }
      if (e.type == DioExceptionType.sendTimeout) {
        return const Left('Délai d\'envoi dépassé');
      }
      if (e.type == DioExceptionType.connectionError) {
        return const Left('Erreur de connexion au serveur');
      }
      if (e.type == DioExceptionType.cancel) {
        return const Left('Requête annulée');
      }
      if (e.type == DioExceptionType.badCertificate) {
        return const Left('Certificat de sécurité invalide');
      }
      if (e.type == DioExceptionType.unknown) {
        if (e.error is SocketException) {
          return const Left('Aucune connexion internet disponible');
        }
        return Left('Erreur inconnue: ${e.message ?? "Erreur"}');
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet');
    } on TimeoutException {
      return const Left('La requête a expiré');
    } on FormatException {
      return const Left('Format de réponse invalide');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  /// Get all anomalies for a specific client
  Future<Either<String, List<Anomaly>>> getClientAnomalies({
    required Environment environment,
    required String clientUid,
  }) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.get(
        environment.apiGetClientAnomalies,
        queryParameters: {'clientUid': clientUid},
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null && data['data'] != null) {
          final List<dynamic> anomaliesJson = data['data'] as List<dynamic>;
          final anomalies = anomaliesJson
              .map((json) => Anomaly.fromJson(json as Map<String, dynamic>))
              .toList();
          debugPrint(
            'Fetched ${anomalies.length} anomalies for client $clientUid',
          );
          return Right(anomalies);
        }
        return const Right([]);
      }

      if (response.statusCode == 400) {
        final data = response.data;
        if (data != null && data['error'] != null) {
          return Left(data['error'].toString());
        }
        return const Left('Requête invalide');
      }

      return Left('Erreur ${response.statusCode}');
    } on DioException catch (e) {
      developer.log('DioException getting anomalies: $e');
      if (e.response?.data != null && e.response!.data is Map) {
        final data = e.response!.data as Map<String, dynamic>;
        if (data['error'] != null) {
          return Left(data['error'].toString());
        }
      }
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return const Left('Délai de connexion dépassé');
      }
      if (e.type == DioExceptionType.connectionError) {
        return const Left('Erreur de connexion au serveur');
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  /// Add a new anomaly for a client
  Future<Either<String, String>> addAnomaly({
    required Environment environment,
    required String clientUid,
    required String clientEmail,
    required String title,
    required String imageUrl,
    required String severityLevel,
    String? createdBy,
  }) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.post(
        environment.apiAddAnomaly,
        data: {
          'clientUid': clientUid,
          'clientEmail': clientEmail,
          'title': title,
          'imageUrl': imageUrl,
          'severityLevel': severityLevel,
          'createdBy': createdBy,
        },
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null && data['success'] != null) {
          debugPrint('Anomaly added successfully');
          return Right(data['success'].toString());
        }
        return const Right('Anomalie créée avec succès');
      }

      if (response.statusCode == 400) {
        final data = response.data;
        if (data != null && data['error'] != null) {
          return Left(data['error'].toString());
        }
        return const Left('Requête invalide');
      }

      return Left('Erreur ${response.statusCode}');
    } on DioException catch (e) {
      developer.log('DioException adding anomaly: $e');
      if (e.response?.data != null && e.response!.data is Map) {
        final data = e.response!.data as Map<String, dynamic>;
        if (data['error'] != null) {
          return Left(data['error'].toString());
        }
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  /// Update an existing anomaly
  Future<Either<String, String>> updateAnomaly({
    required Environment environment,
    required String anomalyId,
    String? title,
    String? imageUrl,
    String? severityLevel,
  }) async {
    try {
      if (title == null && imageUrl == null && severityLevel == null) {
        return const Left('Au moins un champ doit être fourni');
      }

      final Map<String, dynamic> data = {'anomalyId': anomalyId};
      if (title != null) data['title'] = title;
      if (imageUrl != null) data['imageUrl'] = imageUrl;
      if (severityLevel != null) data['severityLevel'] = severityLevel;

      final Response<Map<String, dynamic>> response = await _dio.post(
        environment.apiUpdateAnomaly,
        data: data,
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        if (responseData != null && responseData['success'] != null) {
          debugPrint('Anomaly updated successfully');
          return Right(responseData['success'].toString());
        }
        return const Right('Anomalie mise à jour avec succès');
      }

      if (response.statusCode == 404) {
        return const Left('Anomalie introuvable');
      }

      if (response.statusCode == 400) {
        final responseData = response.data;
        if (responseData != null && responseData['error'] != null) {
          return Left(responseData['error'].toString());
        }
        return const Left('Requête invalide');
      }

      return Left('Erreur ${response.statusCode}');
    } on DioException catch (e) {
      developer.log('DioException updating anomaly: $e');
      if (e.response?.data != null && e.response!.data is Map) {
        final data = e.response!.data as Map<String, dynamic>;
        if (data['error'] != null) {
          return Left(data['error'].toString());
        }
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  /// Delete an anomaly
  Future<Either<String, String>> deleteAnomaly({
    required Environment environment,
    required String anomalyId,
  }) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.post(
        environment.apiDeleteAnomaly,
        data: {'anomalyId': anomalyId},
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null && data['success'] != null) {
          debugPrint('Anomaly deleted successfully');
          return Right(data['success'].toString());
        }
        return const Right('Anomalie supprimée avec succès');
      }

      if (response.statusCode == 404) {
        return const Left('Anomalie introuvable');
      }

      if (response.statusCode == 400) {
        final data = response.data;
        if (data != null && data['error'] != null) {
          return Left(data['error'].toString());
        }
        return const Left('Requête invalide');
      }

      return Left('Erreur ${response.statusCode}');
    } on DioException catch (e) {
      developer.log('DioException deleting anomaly: $e');
      if (e.response?.data != null && e.response!.data is Map) {
        final data = e.response!.data as Map<String, dynamic>;
        if (data['error'] != null) {
          return Left(data['error'].toString());
        }
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  /// Get all offers for a specific client
  Future<Either<String, List<Offer>>> getAllClientOffers({
    required Environment environment,
    required String clientUid,
  }) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.get(
        environment.apiGetAllClientOffers,
        queryParameters: {'clientUid': clientUid},
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null && data['offers'] != null) {
          final List<dynamic> offersJson = data['offers'] as List<dynamic>;
          final offers = offersJson
              .map((json) => Offer.fromJson(json as Map<String, dynamic>))
              .toList();
          debugPrint('Fetched ${offers.length} offers for client $clientUid');
          return Right(offers);
        }
        return const Right([]);
      }

      if (response.statusCode == 400) {
        final data = response.data;
        if (data != null && data['error'] != null) {
          return Left(data['error'].toString());
        }
        return const Left('Requête invalide');
      }

      return Left('Erreur ${response.statusCode}');
    } on DioException catch (e) {
      developer.log('DioException getting offers: $e');
      if (e.response?.data != null && e.response!.data is Map) {
        final data = e.response!.data as Map<String, dynamic>;
        if (data['error'] != null) {
          return Left(data['error'].toString());
        }
      }
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return const Left('Délai de connexion dépassé');
      }
      if (e.type == DioExceptionType.connectionError) {
        return const Left('Erreur de connexion au serveur');
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  /// Create a new offer for a client
  Future<Either<String, String>> createOffer({
    required Environment environment,
    required String clientUid,
    required double price,
    required String notificationTitle,
    required String notificationBody,
    DateTime? scheduleTime,
  }) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.post(
        environment.apiCreateOffer,
        data: {
          'clientUid': clientUid,
          'price': price,
          'notificationTitle': notificationTitle,
          'notificationBody': notificationBody,
          if (scheduleTime != null)
            'scheduleTime': scheduleTime.toIso8601String(),
        },
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = response.data;
        if (data != null && data['offerId'] != null) {
          debugPrint('Offer created successfully: ${data['offerId']}');
          return Right(data['offerId'].toString());
        }
        return const Right('Offre créée avec succès');
      }

      if (response.statusCode == 400) {
        final data = response.data;
        if (data != null && data['error'] != null) {
          return Left(data['error'].toString());
        }
        return const Left('Requête invalide');
      }

      if (response.statusCode == 404) {
        return const Left('Client introuvable');
      }

      return Left('Erreur ${response.statusCode}');
    } on DioException catch (e) {
      developer.log('DioException creating offer: $e');
      if (e.response?.data != null && e.response!.data is Map) {
        final data = e.response!.data as Map<String, dynamic>;
        if (data['error'] != null) {
          return Left(data['error'].toString());
        }
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  /// Update an existing offer
  Future<Either<String, String>> updateOffer({
    required Environment environment,
    required String offerId,
    required String clientUid,
    required double price,
    required String notificationTitle,
    required String notificationBody,
    DateTime? scheduleTime,
  }) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.post(
        environment.apiUpdateOffer,
        data: {
          'offerId': offerId,
          'clientUid': clientUid,
          'price': price,
          'notificationTitle': notificationTitle,
          'notificationBody': notificationBody,
          'scheduleTime': scheduleTime?.toIso8601String(),
        },
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null && data['success'] != null) {
          debugPrint('Offer updated successfully');
          return Right(data['success'].toString());
        }
        return const Right('Offre mise à jour avec succès');
      }

      if (response.statusCode == 400) {
        final data = response.data;
        if (data != null && data['error'] != null) {
          return Left(data['error'].toString());
        }
        return const Left('Requête invalide');
      }

      if (response.statusCode == 403) {
        return const Left('Offre ne correspond pas au client');
      }

      if (response.statusCode == 404) {
        return const Left('Offre introuvable');
      }

      return Left('Erreur ${response.statusCode}');
    } on DioException catch (e) {
      developer.log('DioException updating offer: $e');
      if (e.response?.data != null && e.response!.data is Map) {
        final data = e.response!.data as Map<String, dynamic>;
        if (data['error'] != null) {
          return Left(data['error'].toString());
        }
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  /// Activate an offer
  Future<Either<String, String>> activateOffer({
    required Environment environment,
    required String clientUid,
    required String offerId,
  }) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.post(
        environment.apiActivateOffer,
        data: {'clientUid': clientUid, 'offerId': offerId},
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null && data['success'] != null) {
          debugPrint('Offer activated successfully');
          return Right(data['success'].toString());
        }
        return const Right('Offre activée avec succès');
      }

      if (response.statusCode == 400) {
        final data = response.data;
        if (data != null && data['error'] != null) {
          return Left(data['error'].toString());
        }
        return const Left('Requête invalide');
      }

      if (response.statusCode == 403) {
        return const Left('Offre ne correspond pas au client');
      }

      if (response.statusCode == 404) {
        return const Left('Offre introuvable');
      }

      return Left('Erreur ${response.statusCode}');
    } on DioException catch (e) {
      developer.log('DioException activating offer: $e');
      if (e.response?.data != null && e.response!.data is Map) {
        final data = e.response!.data as Map<String, dynamic>;
        if (data['error'] != null) {
          return Left(data['error'].toString());
        }
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  /// Get all scheduled notifications for a specific client
  Future<Either<String, List<ScheduledNotification>>>
  getClientScheduledNotifications({
    required Environment environment,
    required String clientUid,
  }) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.get(
        environment.apiGetClientScheduledNotifications,
        queryParameters: {'clientUid': clientUid},
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null && data['notifications'] != null) {
          final List<dynamic> notificationsJson =
              data['notifications'] as List<dynamic>;
          final notifications = notificationsJson
              .map(
                (json) => ScheduledNotification.fromJson(
                  json as Map<String, dynamic>,
                ),
              )
              .toList();
          debugPrint(
            'Fetched ${notifications.length} scheduled notifications for client $clientUid',
          );
          return Right(notifications);
        }
        return const Right([]);
      }

      if (response.statusCode == 400) {
        final data = response.data;
        if (data != null && data['error'] != null) {
          return Left(data['error'].toString());
        }
        return const Left('Requête invalide');
      }

      return Left('Erreur ${response.statusCode}');
    } on DioException catch (e) {
      developer.log('DioException getting scheduled notifications: $e');
      if (e.response?.data != null && e.response!.data is Map) {
        final data = e.response!.data as Map<String, dynamic>;
        if (data['error'] != null) {
          return Left(data['error'].toString());
        }
      }
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return const Left('Délai de connexion dépassé');
      }
      if (e.type == DioExceptionType.connectionError) {
        return const Left('Erreur de connexion au serveur');
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  /// Create a new scheduled notification
  Future<Either<String, String>> createScheduledNotification({
    required Environment environment,
    required String clientUid,
    required String title,
    required String body,
    required String type,
    required DateTime scheduleTime,
  }) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.post(
        environment.apiCreateScheduledNotification,
        data: {
          'clientUid': clientUid,
          'title': title,
          'body': body,
          'type': type,
          'scheduleTime': scheduleTime.toIso8601String(),
        },
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = response.data;
        if (data != null && data['notificationId'] != null) {
          debugPrint(
            'Scheduled notification created successfully: ${data['notificationId']}',
          );
          return Right(data['notificationId'].toString());
        }
        return const Right('Notification planifiée créée avec succès');
      }

      if (response.statusCode == 400) {
        final data = response.data;
        if (data != null && data['error'] != null) {
          return Left(data['error'].toString());
        }
        return const Left('Requête invalide');
      }

      if (response.statusCode == 404) {
        return const Left('Client introuvable');
      }

      return Left('Erreur ${response.statusCode}');
    } on DioException catch (e) {
      developer.log('DioException creating scheduled notification: $e');
      if (e.response?.data != null && e.response!.data is Map) {
        final data = e.response!.data as Map<String, dynamic>;
        if (data['error'] != null) {
          return Left(data['error'].toString());
        }
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  /// Update a scheduled notification
  Future<Either<String, String>> updateScheduledNotification({
    required Environment environment,
    required String notificationId,
    required String clientUid,
    required String title,
    required String body,
    required String type,
    required DateTime scheduleTime,
  }) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.post(
        environment.apiUpdateScheduledNotification,
        data: {
          'notificationId': notificationId,
          'clientUid': clientUid,
          'title': title,
          'body': body,
          'type': type,
          'scheduleTime': scheduleTime.toIso8601String(),
        },
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null && data['success'] != null) {
          debugPrint('Scheduled notification updated successfully');
          return Right(data['success'].toString());
        }
        return const Right('Notification mise à jour avec succès');
      }

      if (response.statusCode == 400) {
        final data = response.data;
        if (data != null && data['error'] != null) {
          return Left(data['error'].toString());
        }
        return const Left('Requête invalide');
      }

      if (response.statusCode == 403) {
        return const Left('Notification ne correspond pas au client');
      }

      if (response.statusCode == 404) {
        return const Left('Notification introuvable');
      }

      return Left('Erreur ${response.statusCode}');
    } on DioException catch (e) {
      developer.log('DioException updating scheduled notification: $e');
      if (e.response?.data != null && e.response!.data is Map) {
        final data = e.response!.data as Map<String, dynamic>;
        if (data['error'] != null) {
          return Left(data['error'].toString());
        }
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  /// Cancel a scheduled notification (set status to cancelled)
  Future<Either<String, String>> cancelScheduledNotification({
    required Environment environment,
    required String notificationId,
    required String clientUid,
  }) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.post(
        environment.apiCancelScheduledNotification,
        data: {'notificationId': notificationId, 'clientUid': clientUid},
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null && data['success'] != null) {
          debugPrint('Scheduled notification cancelled successfully');
          return Right(data['success'].toString());
        }
        return const Right('Notification annulée avec succès');
      }

      if (response.statusCode == 400) {
        final data = response.data;
        if (data != null && data['error'] != null) {
          return Left(data['error'].toString());
        }
        return const Left('Requête invalide');
      }

      if (response.statusCode == 403) {
        return const Left('Notification ne correspond pas au client');
      }

      if (response.statusCode == 404) {
        return const Left('Notification introuvable');
      }

      return Left('Erreur ${response.statusCode}');
    } on DioException catch (e) {
      developer.log('DioException cancelling scheduled notification: $e');
      if (e.response?.data != null && e.response!.data is Map) {
        final data = e.response!.data as Map<String, dynamic>;
        if (data['error'] != null) {
          return Left(data['error'].toString());
        }
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }

  /// Permanently delete a scheduled notification
  Future<Either<String, String>> deleteScheduledNotification({
    required Environment environment,
    required String notificationId,
    required String clientUid,
  }) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.post(
        environment.apiDeleteScheduledNotification,
        data: {'notificationId': notificationId, 'clientUid': clientUid},
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null && data['success'] != null) {
          debugPrint('Scheduled notification deleted successfully');
          return Right(data['success'].toString());
        }
        return const Right('Notification supprimée avec succès');
      }

      if (response.statusCode == 400) {
        final data = response.data;
        if (data != null && data['error'] != null) {
          return Left(data['error'].toString());
        }
        return const Left('Requête invalide');
      }

      if (response.statusCode == 403) {
        return const Left('Notification ne correspond pas au client');
      }

      if (response.statusCode == 404) {
        return const Left('Notification introuvable');
      }

      return Left('Erreur ${response.statusCode}');
    } on DioException catch (e) {
      developer.log('DioException deleting scheduled notification: $e');
      if (e.response?.data != null && e.response!.data is Map) {
        final data = e.response!.data as Map<String, dynamic>;
        if (data['error'] != null) {
          return Left(data['error'].toString());
        }
      }
      return Left('Erreur réseau: ${e.message ?? "Erreur inconnue"}');
    } on SocketException {
      return const Left('Aucune connexion internet');
    } catch (e) {
      return Left('Erreur inattendue: ${e.toString()}');
    }
  }
}
