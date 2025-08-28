// class Client {
//   final String id;
//   final String firstName;
//   final String lastName;
//   final String email;
//   final String phone;
//   final AppMode? mode;
//   final bool isSelected;
//   final VehicleStatus vehicleStatus;
//   final String vehicleBrand;
//   final String vehicleModel;
//   final String vehiclePlate;
//   final String vehicleLocationLat;
//   final String vehicleLocationLng;
//   final double? sellPrice;
//   final double? immediateSellPrice;
//   final String? referralPlate1;
//   final String? referralPlate2;
//   final String? referralPlate3;

//   Client({
//     required this.id,
//     required this.firstName,
//     required this.lastName,
//     required this.email,
//     required this.phone,
//     required this.mode,
//     required this.isSelected,
//     required this.vehicleStatus,
//     required this.vehicleBrand,
//     required this.vehicleModel,
//     required this.vehiclePlate,
//     required this.vehicleLocationLat,
//     required this.vehicleLocationLng,
//     required this.sellPrice,
//     required this.immediateSellPrice,
//     required this.referralPlate1,
//     required this.referralPlate2,
//     required this.referralPlate3,
//   });

//   Client copyWith({
//     bool? isSelected,
//     double? immediateSellPrice,
//     String? vehicleLocationLat,
//     String? vehicleLocationLng,
//   }) {
//     return Client(
//       id: id,
//       firstName: firstName,
//       lastName: lastName,
//       email: email,
//       phone: phone,
//       mode: mode,
//       vehicleBrand: vehicleBrand,
//       vehicleModel: vehicleModel,
//       vehiclePlate: vehiclePlate,
//       vehicleStatus: vehicleStatus,
//       vehicleLocationLat: vehicleLocationLat ?? this.vehicleLocationLat,
//       vehicleLocationLng: vehicleLocationLng ?? this.vehicleLocationLng,
//       immediateSellPrice: immediateSellPrice ?? this.immediateSellPrice,
//       sellPrice: sellPrice,
//       referralPlate1: referralPlate1,
//       referralPlate2: referralPlate2,
//       referralPlate3: referralPlate3,
//       isSelected: isSelected ?? this.isSelected,
//     );
//   }

//   factory Client.fromJson(Map<String, dynamic> json) {
//     return Client(
//       id: json['uid'].toString(),
//       firstName: json['firstName'].toString(),
//       lastName: json['lastName'].toString(),
//       email: json['email'].toString(),
//       phone: json['phone'].toString(),
//       mode: (json['mode'] as String?)?.toAppMode,
//       vehicleBrand: json['vehicleBrand'].toString(),
//       vehicleModel: json['vehicleModel'].toString(),
//       vehiclePlate: json['vehiclePlate'].toString(),
//       vehicleStatus: json['vehicleStatus'].toString().toVehicleStatus,
//       vehicleLocationLat: json['vehicleLocationLat'].toString(),
//       vehicleLocationLng: json['vehicleLocationLng'].toString(),
//       immediateSellPrice: json['offerPrice'] == null
//           ? null
//           : num.tryParse(json['offerPrice'].toString())?.toDouble(),
//       sellPrice: json['sellPrice'] == null
//           ? null
//           : num.tryParse(json['sellPrice'].toString())?.toDouble(),
//       referralPlate1: json['referralPlate1'] as String?,
//       referralPlate2: json['referralPlate2'] as String?,
//       referralPlate3: json['referralPlate3'] as String?,
//       isSelected: false,
//     );
//   }

//   String get fullName => '$firstName $lastName'.toUpperCase();
// }

// enum VehicleStatus { enVente, vendu }

// extension VehicleStatusExtensions on VehicleStatus {
//   String get label {
//     switch (this) {
//       case VehicleStatus.enVente:
//         return 'En vente';
//       case VehicleStatus.vendu:
//         return 'Vendu';
//     }
//   }

//   String get value {
//     switch (this) {
//       case VehicleStatus.enVente:
//         return 'enVente';
//       case VehicleStatus.vendu:
//         return 'vendu';
//     }
//   }
// }

// extension VehicleStatusStringExtensions on String {
//   VehicleStatus get toVehicleStatus {
//     if (toLowerCase() == 'enVente'.toLowerCase()) {
//       return VehicleStatus.enVente;
//     } else if (toLowerCase() == 'vendu'.toLowerCase()) {
//       return VehicleStatus.vendu;
//     } else {
//       throw Exception("Invalid vehicle status: $this");
//     }
//   }
// }

// enum AppMode { hivernage, chargeComplete, testEtancheite }

// extension AppModeExtensions on AppMode {
//   String get label => switch (this) {
//     AppMode.hivernage => "Hivernage",
//     AppMode.chargeComplete => "Charge complète",
//     AppMode.testEtancheite => "Test d'étancheité",
//   };

//   String get value => switch (this) {
//     AppMode.hivernage => "hivernage",
//     AppMode.chargeComplete => "chargeComplete",
//     AppMode.testEtancheite => "testEtancheite",
//   };
// }

// extension AppModeStringExtensions on String {
//   AppMode get toAppMode {
//     if (toLowerCase() == 'hivernage'.toLowerCase()) {
//       return AppMode.hivernage;
//     } else if (toLowerCase() == 'chargeComplete'.toLowerCase()) {
//       return AppMode.chargeComplete;
//     } else if (toLowerCase() == 'testEtancheite'.toLowerCase()) {
//       return AppMode.testEtancheite;
//     } else {
//       throw Exception("Invalid app mode status: $this");
//     }
//   }

//   AppMode get toAppModeFromLabel {
//     if (toLowerCase() == AppMode.hivernage.label.toLowerCase()) {
//       return AppMode.hivernage;
//     } else if (toLowerCase() == AppMode.chargeComplete.label.toLowerCase()) {
//       return AppMode.chargeComplete;
//     } else if (toLowerCase() == AppMode.testEtancheite.label.toLowerCase()) {
//       return AppMode.testEtancheite;
//     } else {
//       throw Exception("Invalid app mode status: $this");
//     }
//   }
// }

class Client {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final bool isModeHivernage;
  final bool isModeChargeComplete;
  final bool isModeTestEtancheite;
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

  Client({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.isModeHivernage,
    required this.isModeChargeComplete,
    required this.isModeTestEtancheite,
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
  }) {
    return Client(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      isModeHivernage: isModeHivernage ?? this.isModeHivernage,
      isModeChargeComplete: isModeChargeComplete ?? this.isModeChargeComplete,
      isModeTestEtancheite: isModeTestEtancheite ?? this.isModeTestEtancheite,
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
    );
  }

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['uid'].toString(),
      firstName: json['firstName'].toString(),
      lastName: json['lastName'].toString(),
      email: json['email'].toString(),
      phone: json['phone'].toString(),
      isModeHivernage: json['isModeHivernage'] as bool,
      isModeChargeComplete: json['isModeChargeComplete'] as bool,
      isModeTestEtancheite: json['isModeTestEtancheite'] as bool,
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
