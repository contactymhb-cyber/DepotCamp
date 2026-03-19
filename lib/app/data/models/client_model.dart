import "package:depotcamp/app/domain/entities/client.dart";

class ClientModel extends Client {
  const ClientModel({
    required super.id,
    required super.firstName,
    required super.lastName,
    required super.email,
    required super.phone,
    required super.isModeHivernage,
    required super.isModeChargeComplete,
    required super.isModeTestEtancheite,
    required super.lockNonScheduledVisitors,
    required super.vehicleStatus,
    required super.vehicleBrand,
    required super.vehicleModel,
    required super.vehiclePlate,
    required super.vehicleLocationLat,
    required super.vehicleLocationLng,
    required super.sellPrice,
    required super.immediateSellPrice,
    required super.referralPlate1,
    required super.referralPlate2,
    required super.referralPlate3,
    required super.marketPrice,
  });

  factory ClientModel.fromJson(Map<String, dynamic> json) => ClientModel(
      id: json["uid"].toString(),
      firstName: json["firstName"].toString(),
      lastName: json["lastName"].toString(),
      email: json["email"].toString(),
      phone: json["phone"].toString(),
      isModeHivernage: json["isModeHivernage"] as bool,
      isModeChargeComplete: json["isModeChargeComplete"] as bool,
      isModeTestEtancheite: json["isModeTestEtancheite"] as bool,
      lockNonScheduledVisitors: json["lockNonScheduledVisitors"] as bool? ?? false,
      vehicleBrand: json["vehicleBrand"].toString(),
      vehicleModel: json["vehicleModel"].toString(),
      vehiclePlate: json["vehiclePlate"].toString(),
      vehicleStatus: json["vehicleStatus"].toString().toVehicleStatus,
      vehicleLocationLat: json["vehicleLocationLat"].toString(),
      vehicleLocationLng: json["vehicleLocationLng"].toString(),
      immediateSellPrice: json["offerPrice"] == null
          ? null
          : num.tryParse(json["offerPrice"].toString())?.toDouble(),
      sellPrice: json["sellPrice"] == null
          ? null
          : num.tryParse(json["sellPrice"].toString())?.toDouble(),
      referralPlate1: json["referralPlate1"] as String?,
      referralPlate2: json["referralPlate2"] as String?,
      referralPlate3: json["referralPlate3"] as String?,
      marketPrice: json["marketPrice"] == null
          ? null
          : num.tryParse(json["marketPrice"].toString())?.toDouble(),
    );
}
