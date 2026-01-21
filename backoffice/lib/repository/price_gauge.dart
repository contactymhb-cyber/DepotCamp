import 'package:cloud_firestore/cloud_firestore.dart';
import 'price_level.dart';

class PriceGauge {
  final int boostPercentage;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? updatedBy;
  final List<PriceLevel> levels;

  /// Minimum price for the gauge scale (needle extreme left)
  final int minPrice;

  /// Maximum price for the gauge scale (needle extreme right)
  final int maxPrice;

  PriceGauge({
    required this.boostPercentage,
    this.createdAt,
    this.updatedAt,
    this.updatedBy,
    required this.levels,
    this.minPrice = 0,
    this.maxPrice = 100000,
  });

  factory PriceGauge.fromMap(
    Map<String, dynamic> mainData,
    List<PriceLevel> levels,
  ) {
    return PriceGauge(
      boostPercentage: mainData['boostPercentage'] ?? 10,
      createdAt: mainData['createdAt'] is Timestamp
          ? (mainData['createdAt'] as Timestamp).toDate()
          : null,
      updatedAt: mainData['updatedAt'] is Timestamp
          ? (mainData['updatedAt'] as Timestamp).toDate()
          : null,
      updatedBy: mainData['updatedBy'] as String?,
      levels: levels,
      minPrice: mainData['minPrice'] ?? 0,
      maxPrice: mainData['maxPrice'] ?? 100000,
    );
  }

  PriceGauge copyWith({
    int? boostPercentage,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? updatedBy,
    List<PriceLevel>? levels,
    int? minPrice,
    int? maxPrice,
  }) {
    return PriceGauge(
      boostPercentage: boostPercentage ?? this.boostPercentage,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      levels: levels ?? this.levels,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
    );
  }

  @override
  String toString() {
    return 'PriceGauge{boostPercentage: $boostPercentage, minPrice: $minPrice, maxPrice: $maxPrice, updatedBy: $updatedBy, levels: ${levels.length}}';
  }
}

