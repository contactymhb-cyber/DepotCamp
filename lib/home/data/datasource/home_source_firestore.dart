import "package:cloud_firestore/cloud_firestore.dart";
import "package:depotcamp/app/data/models/client_model.dart";
import "package:depotcamp/app/data/models/notification_model.dart";
import "package:depotcamp/home/data/models/chat_message_model.dart";
import "package:depotcamp/home/data/models/chat_metadata_model.dart";
import "package:flutter/foundation.dart";

abstract class HomeSourceFirestore {
  Stream<ClientModel?> watchClient(String uid);

  Stream<List<ChatMessageModel>> watchMessages(String clientUid);

  Stream<ChatMetadataModel?> getChatMetadata(String clientUid);

  Stream<List<NotificationModel>> watchNotifications({
    required String clientUid,
    required String clientEmail,
    String? vehicleStatus,
  });
}

class HomeSourceFirestoreImpl implements HomeSourceFirestore {
  final FirebaseFirestore _firestore;

  HomeSourceFirestoreImpl({required FirebaseFirestore firestore})
    : _firestore = firestore;

  @override
  Stream<ClientModel?> watchClient(String uid) => _firestore
      .collection("clients")
      .doc(uid)
      .snapshots()
      .map((DocumentSnapshot<Map<String, dynamic>> snapshot) {
        if (snapshot.exists) {
          return ClientModel.fromJson(snapshot.data()!);
        }
        return null;
      });

  @override
  Stream<List<ChatMessageModel>> watchMessages(String clientUid) {
    try {
      return _firestore
          .collection("chat")
          .doc(clientUid)
          .collection("messages")
          .orderBy("timestamp", descending: true)
          .snapshots()
          .map(
            (QuerySnapshot<Map<String, dynamic>> snapshot) =>
                snapshot.docs.map(ChatMessageModel.fromFirestore).toList(),
          )
          .handleError((error) {
            debugPrint("Error fetching messages: $error");
            return <ChatMessageModel>[];
          });
    } catch (e) {
      debugPrint("Error setting up messages stream: $e");
      return Stream.value(<ChatMessageModel>[]);
    }
  }

  @override
  Stream<ChatMetadataModel?> getChatMetadata(String clientUid) {
    try {
      return _firestore
          .collection("chat")
          .doc(clientUid)
          .snapshots()
          .map((DocumentSnapshot<Map<String, dynamic>> snapshot) {
            if (!snapshot.exists) return null;
            return ChatMetadataModel.fromMap(snapshot.data()!);
          })
          .handleError((error) {
            debugPrint("Error fetching metadata: $error");
            return null;
          });
    } catch (e) {
      debugPrint("Error setting up metadata stream: $e");
      return Stream.value(null);
    }
  }

  @override
  Stream<List<NotificationModel>> watchNotifications({
    required String clientUid,
    required String clientEmail,
    String? vehicleStatus,
  }) {
    try {
      return _firestore
          .collection("notifications")
          .orderBy("timestamp", descending: true)
          .snapshots()
          .asyncMap((QuerySnapshot<Map<String, dynamic>> snapshot) async {
            final List<NotificationModel> notifications = <NotificationModel>[];

            for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
                in snapshot.docs) {
              final Map<String, dynamic> data = doc.data();
              final String target = data["target"] as String? ?? "";

              // Exclude support notifications (not for clients)
              if (target == "support") continue;

              // Check if notification is relevant for this client
              final bool isRelevant =
                  target == "all" ||
                  (target == "individual" && data["client"] == clientEmail) ||
                  (vehicleStatus != null && target == vehicleStatus);

              if (!isRelevant) continue;

              // Parse notification data
              final Map<String, dynamic> notificationData = <String, dynamic>{
                "id": doc.id,
                ...data,
              };

              // Get read status based on target type
              bool readByClient = false;
              if (target == "individual") {
                // For individual notifications, read status is in the document
                readByClient =
                    data["readByClient"] as bool? ??
                    true; // Default to read for old notifications
              } else {
                // For group notifications, check notificationReadStatus collection
                try {
                  final DocumentSnapshot<Map<String, dynamic>> readStatusDoc =
                      await _firestore
                          .collection("notificationReadStatus")
                          .doc("${doc.id}_$clientUid")
                          .get();

                  if (readStatusDoc.exists) {
                    readByClient =
                        readStatusDoc.data()?["readByClient"] as bool? ?? false;
                  } else {
                    // If no read status document exists, assume old notification is read
                    readByClient = true;
                  }
                } catch (e) {
                  debugPrint("Error fetching read status for ${doc.id}: $e");
                  // On error (like permission denied), assume old notification is read
                  readByClient = true;
                }
              }

              // Add readByClient to notification data
              notificationData["readByClient"] = readByClient;

              // Parse to model
              try {
                notifications.add(NotificationModel.fromJson(notificationData));
              } catch (e) {
                debugPrint("Error parsing notification ${doc.id}: $e");
              }
            }

            return notifications;
          })
          .handleError((error) {
            debugPrint("Error watching notifications: $error");
            return <NotificationModel>[];
          });
    } catch (e) {
      debugPrint("Error setting up notifications stream: $e");
      return Stream.value(<NotificationModel>[]);
    }
  }

}
