import "package:depotcamp/home/domain/entities/price_level.dart";

class PriceLevelModel extends PriceLevel {
  const PriceLevelModel({
    required super.name,
    required super.order,
    required super.minPrice,
    required super.maxPrice,
    required super.message,
    required super.colorCode,
  });

  factory PriceLevelModel.fromJson(Map<String, dynamic> json) => PriceLevelModel(
    name: json["name"] as String,
    order: json["order"] as int,
    minPrice: (json["minPrice"] as num).toDouble(),
    maxPrice: (json["maxPrice"] as num).toDouble(),
    message: json["message"] as String,
    colorCode: json["colorCode"] as String,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    "name": name,
    "order": order,
    "minPrice": minPrice,
    "maxPrice": maxPrice,
    "message": message,
    "colorCode": colorCode,
  };
}

