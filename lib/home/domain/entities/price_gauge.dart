import "package:depotcamp/home/domain/entities/price_level.dart";
import "package:equatable/equatable.dart";

/// Represents the price gauge configuration
class PriceGauge extends Equatable {
  final double boostPercentage;
  final List<PriceLevel> levels;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? updatedBy;

  const PriceGauge({
    required this.boostPercentage,
    required this.levels,
    this.createdAt,
    this.updatedAt,
    this.updatedBy,
  });

  /// Get the price level for a given price
  PriceLevel? getLevelForPrice(double price) {
    for (final PriceLevel level in levels) {
      if (price >= level.minPrice && price <= level.maxPrice) {
        return level;
      }
    }
    return null;
  }

  /// Get minimum allowed price (from lowest level)
  double get minimumPrice {
    if (levels.isEmpty) return 0;
    return levels.first.minPrice;
  }

  @override
  List<Object?> get props => <Object?>[
    boostPercentage,
    levels,
    createdAt,
    updatedAt,
    updatedBy,
  ];

  @override
  bool? get stringify => true;
}

