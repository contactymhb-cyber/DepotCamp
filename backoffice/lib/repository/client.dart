class Client {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String password;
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

  Client({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.password,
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
    String? firstName,
    String? lastName,
    String? phone,
    String? password,
    bool? isModeHivernage,
    bool? isModeChargeComplete,
    bool? isModeTestEtancheite,
    bool? lockNonScheduledVisitors,
    String? vehicleBrand,
    String? vehicleModel,
    String? vehiclePlate,
    VehicleStatus? vehicleStatus,
    double? immediateSellPrice,
    String? vehicleLocationLat,
    String? vehicleLocationLng,
    double? sellPrice,
    String? referralPlate1,
    String? referralPlate2,
    String? referralPlate3,
    double? marketPrice,
  }) {
    return Client(
      id: id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      isModeHivernage: isModeHivernage ?? this.isModeHivernage,
      isModeChargeComplete: isModeChargeComplete ?? this.isModeChargeComplete,
      isModeTestEtancheite: isModeTestEtancheite ?? this.isModeTestEtancheite,
      lockNonScheduledVisitors: lockNonScheduledVisitors ?? this.lockNonScheduledVisitors,
      vehicleBrand: vehicleBrand ?? this.vehicleBrand,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      vehiclePlate: vehiclePlate ?? this.vehiclePlate,
      vehicleStatus: vehicleStatus ?? this.vehicleStatus,
      vehicleLocationLat: vehicleLocationLat ?? this.vehicleLocationLat,
      vehicleLocationLng: vehicleLocationLng ?? this.vehicleLocationLng,
      immediateSellPrice: immediateSellPrice ?? this.immediateSellPrice,
      sellPrice: sellPrice ?? this.sellPrice,
      referralPlate1: referralPlate1 ?? this.referralPlate1,
      referralPlate2: referralPlate2 ?? this.referralPlate2,
      referralPlate3: referralPlate3 ?? this.referralPlate3,
      marketPrice: marketPrice ?? this.marketPrice,
    );
  }

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['uid'].toString(),
      firstName: json['firstName'].toString(),
      lastName: json['lastName'].toString(),
      email: json['email'].toString(),
      phone: json['phone'].toString(),
      password: json['password'].toString(),
      isModeHivernage: json['isModeHivernage'] as bool,
      isModeChargeComplete: json['isModeChargeComplete'] as bool,
      isModeTestEtancheite: json['isModeTestEtancheite'] as bool,
      lockNonScheduledVisitors: (json['lockNonScheduledVisitors'] as bool?) ?? false, // Default to false if null
      vehicleBrand: json['vehicleBrand'].toString(),
      vehicleModel: json['vehicleModel'].toString(),
      vehiclePlate: json['vehiclePlate'].toString(),
      vehicleStatus: json['vehicleStatus'].toString().toVehicleStatus,
      vehicleLocationLat: json['vehicleLocationLat'].toString(),
      vehicleLocationLng: json['vehicleLocationLng'].toString(),
      immediateSellPrice: json['offerPrice'] == null
          ? null
          : num.tryParse(json['offerPrice'].toString())?.toDouble(),
      sellPrice: json['sellPrice'] == null
          ? null
          : num.tryParse(json['sellPrice'].toString())?.toDouble(),
      referralPlate1: json['referralPlate1'] as String?,
      referralPlate2: json['referralPlate2'] as String?,
      referralPlate3: json['referralPlate3'] as String?,
      marketPrice: json['marketPrice'] == null
          ? null
          : num.tryParse(json['marketPrice'].toString())?.toDouble(),
    );
  }

  String get fullName => '$firstName $lastName'.toUpperCase();
}

enum VehicleStatus { enVente, vendu }

extension VehicleStatusExtensions on VehicleStatus {
  String get label {
    switch (this) {
      case VehicleStatus.enVente:
        return 'En vente';
      case VehicleStatus.vendu:
        return 'Vendu';
    }
  }

  String get value {
    switch (this) {
      case VehicleStatus.enVente:
        return 'enVente';
      case VehicleStatus.vendu:
        return 'vendu';
    }
  }
}

extension VehicleStatusStringExtensions on String {
  VehicleStatus get toVehicleStatus {
    if (toLowerCase() == 'enVente'.toLowerCase()) {
      return VehicleStatus.enVente;
    } else if (toLowerCase() == 'vendu'.toLowerCase()) {
      return VehicleStatus.vendu;
    } else {
      throw Exception("Invalid vehicle status: $this");
    }
  }
}
