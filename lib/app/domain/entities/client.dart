class Client {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final bool isModeHivernage;
  final bool isModeChargeComplete;
  final bool isModeTestEtancheite;
  final bool lockNonScheduledVisitors;
  final VehicleStatus vehicleStatus;
  final String vehicleBrand;
  final String vehicleModel;
  final String vehiclePlate;
  final String vehicleLocationLat;
  final String vehicleLocationLng;
  final double? sellPrice;
  final double? immediateSellPrice;
  final String? referralPlate1;
  final String? referralPlate2;
  final String? referralPlate3;
  final double? marketPrice;

  const Client({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.isModeHivernage,
    required this.isModeChargeComplete,
    required this.isModeTestEtancheite,
    required this.lockNonScheduledVisitors,
    required this.vehicleStatus,
    required this.vehicleBrand,
    required this.vehicleModel,
    required this.vehiclePlate,
    required this.vehicleLocationLat,
    required this.vehicleLocationLng,
    required this.sellPrice,
    required this.immediateSellPrice,
    required this.referralPlate1,
    required this.referralPlate2,
    required this.referralPlate3,
    required this.marketPrice,
  });

  Client copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    bool? isModeHivernage,
    bool? isModeChargeComplete,
    bool? isModeTestEtancheite,
    bool? lockNonScheduledVisitors,
    VehicleStatus? vehicleStatus,
    String? vehicleBrand,
    String? vehicleModel,
    String? vehiclePlate,
    String? vehicleLocationLat,
    String? vehicleLocationLng,
    double? sellPrice,
    double? immediateSellPrice,
    String? referralPlate1,
    String? referralPlate2,
    String? referralPlate3,
    double? marketPrice,
  }) => Client(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      isModeHivernage: isModeHivernage ?? this.isModeHivernage,
      isModeChargeComplete: isModeChargeComplete ?? this.isModeChargeComplete,
      isModeTestEtancheite: isModeTestEtancheite ?? this.isModeTestEtancheite,
      lockNonScheduledVisitors: lockNonScheduledVisitors ?? this.lockNonScheduledVisitors,
      vehicleStatus: vehicleStatus ?? this.vehicleStatus,
      vehicleBrand: vehicleBrand ?? this.vehicleBrand,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      vehiclePlate: vehiclePlate ?? this.vehiclePlate,
      vehicleLocationLat: vehicleLocationLat ?? this.vehicleLocationLat,
      vehicleLocationLng: vehicleLocationLng ?? this.vehicleLocationLng,
      sellPrice: sellPrice ?? this.sellPrice,
      immediateSellPrice: immediateSellPrice ?? this.immediateSellPrice,
      referralPlate1: referralPlate1 ?? this.referralPlate1,
      referralPlate2: referralPlate2 ?? this.referralPlate2,
      referralPlate3: referralPlate3 ?? this.referralPlate3,
      marketPrice: marketPrice ?? this.marketPrice,
    );

  String get fullName => "$firstName $lastName".toUpperCase();

  @override
  String toString() => "Client{id: $id, firstName: $firstName, lastName: $lastName, email: $email, phone: $phone, isModeHivernage: $isModeHivernage, isModeChargeComplete: $isModeChargeComplete, isModeTestEtancheite: $isModeTestEtancheite, lockNonScheduledVisitors: $lockNonScheduledVisitors, vehicleStatus: $vehicleStatus, vehicleBrand: $vehicleBrand, vehicleModel: $vehicleModel, vehiclePlate: $vehiclePlate, vehicleLocationLat: $vehicleLocationLat, vehicleLocationLng: $vehicleLocationLng, sellPrice: $sellPrice, immediateSellPrice: $immediateSellPrice, referralPlate1: $referralPlate1, referralPlate2: $referralPlate2, referralPlate3: $referralPlate3}";
}

enum VehicleStatus { enVente, vendu }

extension VehicleStatusExtensions on VehicleStatus {
  String get label {
    switch (this) {
      case VehicleStatus.enVente:
        return "En vente";
      case VehicleStatus.vendu:
        return "Vendu";
    }
  }

  String get value {
    switch (this) {
      case VehicleStatus.enVente:
        return "enVente";
      case VehicleStatus.vendu:
        return "vendu";
    }
  }
}

extension VehicleStatusStringExtensions on String {
  VehicleStatus get toVehicleStatus {
    if (toLowerCase() == "enVente".toLowerCase()) {
      return VehicleStatus.enVente;
    } else if (toLowerCase() == "vendu".toLowerCase()) {
      return VehicleStatus.vendu;
    } else {
      throw Exception("Invalid vehicle status: $this");
    }
  }
}
