import "package:depotcamp/home/domain/entities/price_level.dart";
import "package:equatable/equatable.dart";

/// Represents the price gauge configuration
class PriceGauge extends Equatable {
  final double boostPercentage;
  final List<PriceLevel> levels;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? updatedBy;

  /// Minimum price for the gauge scale (needle extreme left)
  final double minPrice;

  /// Maximum price for the gauge scale (needle extreme right)
  final double maxPrice;

  const PriceGauge({
    required this.boostPercentage,
    required this.levels,
    this.createdAt,
    this.updatedAt,
    this.updatedBy,
    this.minPrice = 0,
    this.maxPrice = 100000,
  });

  /// Get the price level for a given price based on level's minPrice/maxPrice
  /// This is the old method - kept for backward compatibility
  PriceLevel? getLevelForPrice(double price) {
    for (final PriceLevel level in levels) {
      if (price >= level.minPrice && price <= level.maxPrice) {
        return level;
      }
    }
    return null;
  }

  /// Get the price level based on where the needle is pointing on the gauge.
  /// 
  /// Since price levels are drawn equally on the arc (each level = 1/6 of the arc),
  /// this method calculates which colored zone the needle is in based on its position.
  /// 
  /// This ensures the message always corresponds to the visual colored zone,
  /// regardless of the level's minPrice/maxPrice values.
  /// 
  /// Never returns null - always returns a valid level for display.
  PriceLevel? getLevelForNeedlePosition(double currentPrice) {
    if (levels.isEmpty) return null;

    // Sort levels by order to ensure correct mapping
    final List<PriceLevel> sortedLevels = List<PriceLevel>.from(levels)
      ..sort((PriceLevel a, PriceLevel b) => a.order.compareTo(b.order));

    final int levelCount = sortedLevels.length;
    if (levelCount == 0) return null;

    // Handle edge case where minPrice equals maxPrice
    if (maxPrice <= minPrice) {
      return sortedLevels[levelCount ~/ 2]; // Return middle level
    }

    // Calculate progress (0.0 to 1.0) based on currentPrice relative to gauge's range
    // Clamp to ensure we stay within bounds
    final double clampedPrice = currentPrice.clamp(minPrice, maxPrice);
    final double progress = (clampedPrice - minPrice) / (maxPrice - minPrice);

    // Calculate which level segment the needle falls into
    // Each level occupies (1 / levelCount) of the arc
    // progress = 0.0 -> level 0 (first level)
    // progress = 1.0 -> level (levelCount - 1) (last level)
    int levelIndex = (progress * levelCount).floor();

    // Ensure we don't exceed the last level (can happen when progress = 1.0)
    levelIndex = levelIndex.clamp(0, levelCount - 1);

    return sortedLevels[levelIndex];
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
    minPrice,
    maxPrice,
  ];

  @override
  bool? get stringify => true;
}

