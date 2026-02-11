class Anomaly {
  final String id;
  final String title;
  final String imageUrl;
  final String clientEmail;
  final String clientUid;
  final bool readByClient;
  final String severityLevel; // French: "majeur", "moyen", "mineur"
  final DateTime createdAt;
  final String createdBy;
  final DateTime? updatedAt;

  Anomaly({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.clientEmail,
    required this.clientUid,
    required this.readByClient,
    this.severityLevel = 'mineur', // Default to minor
    required this.createdAt,
    required this.createdBy,
    this.updatedAt,
  });

  factory Anomaly.fromJson(Map<String, dynamic> json) {
    return Anomaly(
      id: json['id'] as String,
      title: json['title'] as String,
      imageUrl: json['imageUrl'] as String,
      clientEmail: json['clientEmail'] as String,
      clientUid: json['clientUid'] as String,
      readByClient: json['readByClient'] as bool? ?? false,
      severityLevel: json['severityLevel'] as String? ?? 'mineur',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      createdBy: json['createdBy'] as String? ?? 'Admin',
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'imageUrl': imageUrl,
      'clientEmail': clientEmail,
      'clientUid': clientUid,
      'readByClient': readByClient,
      'severityLevel': severityLevel,
      'createdAt': createdAt.toIso8601String(),
      'createdBy': createdBy,
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  Anomaly copyWith({
    String? id,
    String? title,
    String? imageUrl,
    String? clientEmail,
    String? clientUid,
    bool? readByClient,
    String? severityLevel,
    DateTime? createdAt,
    String? createdBy,
    DateTime? updatedAt,
  }) {
    return Anomaly(
      id: id ?? this.id,
      title: title ?? this.title,
      imageUrl: imageUrl ?? this.imageUrl,
      clientEmail: clientEmail ?? this.clientEmail,
      clientUid: clientUid ?? this.clientUid,
      readByClient: readByClient ?? this.readByClient,
      severityLevel: severityLevel ?? this.severityLevel,
      createdAt: createdAt ?? this.createdAt,
      createdBy: createdBy ?? this.createdBy,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Anomaly{id: $id, title: $title, clientEmail: $clientEmail, readByClient: $readByClient, severityLevel: $severityLevel, createdAt: $createdAt}';
  }
}

