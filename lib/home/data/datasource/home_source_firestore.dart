import "package:cloud_firestore/cloud_firestore.dart";
import "package:depotcamp/app/data/models/client_model.dart";
import "package:depotcamp/home/data/models/chat_message_model.dart";
import "package:depotcamp/home/data/models/chat_metadata_model.dart";
import "package:flutter/foundation.dart";

abstract class HomeSourceFirestore {
  Stream<ClientModel?> watchClient(String uid);
  Stream<List<ChatMessageModel>> watchMessages(String clientUid);
  Stream<ChatMetadataModel?> getChatMetadata(String clientUid);
}

class HomeSourceFirestoreImpl implements HomeSourceFirestore {
  final FirebaseFirestore _firestore;

  HomeSourceFirestoreImpl({required FirebaseFirestore firestore})
    : _firestore = firestore;

  @override
  Stream<ClientModel?> watchClient(String uid) => _firestore.collection("clients").doc(uid).snapshots().map((
      DocumentSnapshot<Map<String, dynamic>> snapshot,
    ) {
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
          .map((QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs
                .map(ChatMessageModel.fromFirestore)
                .toList())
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
}
