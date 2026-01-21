import "package:cloud_firestore/cloud_firestore.dart";
import "package:depotcamp/home/domain/entities/price_gauge.dart";
import "package:depotcamp/home/domain/entities/price_level.dart";

class PriceGaugeModel extends PriceGauge {
  const PriceGaugeModel({
    required super.boostPercentage,
    required super.levels,
    super.createdAt,
    super.updatedAt,
    super.updatedBy,
    super.minPrice,
    super.maxPrice,
  });

  /// Create from main document (without levels - will be fetched separately)
  /// Note: history is also stored in a separate subcollection, not in this model
  factory PriceGaugeModel.fromJson(Map<String, dynamic> json) => PriceGaugeModel(
    boostPercentage: (json["boostPercentage"] as num).toDouble(),
    levels: const <PriceLevel>[], // Levels fetched from subcollection
    createdAt: json["createdAt"] != null 
        ? (json["createdAt"] as Timestamp).toDate()
        : null,
    updatedAt: json["updatedAt"] != null
        ? (json["updatedAt"] as Timestamp).toDate()
        : null,
    updatedBy: json["updatedBy"] as String?,
    minPrice: json["minPrice"] != null
        ? (json["minPrice"] as num).toDouble()
        : 0,
    maxPrice: json["maxPrice"] != null
        ? (json["maxPrice"] as num).toDouble()
        : 100000,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    "boostPercentage": boostPercentage,
    "createdAt": createdAt != null ? Timestamp.fromDate(createdAt!) : null,
    "updatedAt": updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    "updatedBy": updatedBy,
    "minPrice": minPrice,
    "maxPrice": maxPrice,
    // Note: history not included here - it's in a separate subcollection
  };
  
  /// Copy with levels from subcollection
  PriceGaugeModel copyWithLevels(List<PriceLevel> levels) => PriceGaugeModel(
    boostPercentage: boostPercentage,
    levels: levels,
    createdAt: createdAt,
    updatedAt: updatedAt,
    updatedBy: updatedBy,
    minPrice: minPrice,
    maxPrice: maxPrice,
  );
}

