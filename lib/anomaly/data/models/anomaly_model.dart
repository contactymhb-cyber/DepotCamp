import "package:cloud_firestore/cloud_firestore.dart";
import "package:depotcamp/anomaly/domain/entities/anomaly.dart";

class AnomalyModel extends Anomaly {
  const AnomalyModel({
    required super.id,
    required super.title,
    required super.imageUrl,
    required super.clientEmail,
    required super.clientUid,
    required super.readByClient,
    required super.createdAt,
    super.createdBy,
    super.updatedAt,
  });

  factory AnomalyModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final Map<String, dynamic> data = doc.data()!;
    return AnomalyModel(
      id: doc.id,
      title: data["title"] as String,
      imageUrl: data["imageUrl"] as String,
      clientEmail: data["clientEmail"] as String,
      clientUid: data["clientUid"] as String,
      readByClient: data["readByClient"] as bool? ?? false,
      createdAt: (data["createdAt"] as Timestamp).toDate(),
      createdBy: data["createdBy"] as String?,
      updatedAt: data["updatedAt"] != null
          ? (data["updatedAt"] as Timestamp).toDate()
          : null,
    );
  }

  factory AnomalyModel.fromJson(Map<String, dynamic> json) {
    return AnomalyModel(
      id: json["id"] as String,
      title: json["title"] as String,
      imageUrl: json["imageUrl"] as String,
      clientEmail: json["clientEmail"] as String,
      clientUid: json["clientUid"] as String,
      readByClient: json["readByClient"] as bool? ?? false,
      createdAt: DateTime.parse(json["createdAt"] as String),
      createdBy: json["createdBy"] as String?,
      updatedAt: json["updatedAt"] != null
          ? DateTime.parse(json["updatedAt"] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        "id": id,
        "title": title,
        "imageUrl": imageUrl,
        "clientEmail": clientEmail,
        "clientUid": clientUid,
        "readByClient": readByClient,
        "createdAt": createdAt.toIso8601String(),
        "createdBy": createdBy,
        "updatedAt": updatedAt?.toIso8601String(),
      };
}
