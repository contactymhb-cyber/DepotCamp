import "package:depotcamp/anomaly/domain/entities/anomaly_severity.dart";
import "package:equatable/equatable.dart";

/// Represents a vehicle anomaly detected by the workshop
class Anomaly extends Equatable {
  final String id;
  final String title;
  final String imageUrl;
  final String clientEmail;
  final String clientUid;
  final bool readByClient;
  final AnomalySeverity severityLevel;
  final DateTime createdAt;
  final String? createdBy;
  final DateTime? updatedAt;

  const Anomaly({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.clientEmail,
    required this.clientUid,
    required this.readByClient,
    this.severityLevel = AnomalySeverity.mineur,
    required this.createdAt,
    this.createdBy,
    this.updatedAt,
  });

  /// Check if anomaly is unread
  bool get isUnread => !readByClient;

  @override
  List<Object?> get props => <Object?>[
        id,
        title,
        imageUrl,
        clientEmail,
        clientUid,
        readByClient,
        severityLevel,
        createdAt,
        createdBy,
        updatedAt,
      ];

  @override
  bool? get stringify => true;
}
