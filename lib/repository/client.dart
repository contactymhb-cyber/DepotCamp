import 'package:cloud_firestore/cloud_firestore.dart';

class Client {
  final String uid;
  final String email;
  final String firstName;
  final String lastName;
  final String phone;
  final String mode;
  final double offerPrice;
  final double sellPrice;
  final String referralPlate1;
  final String referralPlate2;
  final String referralPlate3;
  final DateTime createdAt;
  final DateTime modeUpdatedAt;
  final DateTime referralsUpdatedAt;

  Client({
    required this.uid,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.mode,
    required this.offerPrice,
    required this.sellPrice,
    required this.referralPlate1,
    required this.referralPlate2,
    required this.referralPlate3,
    required this.createdAt,
    required this.modeUpdatedAt,
    required this.referralsUpdatedAt,
  });

  factory Client.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Client(
      uid: data['uid'] ?? '',
      email: data['email'] ?? '',
      firstName: data['firstName'] ?? '',
      lastName: data['lastName'] ?? '',
      phone: data['phone'] ?? '',
      mode: data['mode'] ?? '',
      offerPrice: (data['offerPrice'] ?? 0).toDouble(),
      sellPrice: (data['sellPrice'] ?? 0).toDouble(),
      referralPlate1: data['referralPlate1'] ?? '',
      referralPlate2: data['referralPlate2'] ?? '',
      referralPlate3: data['referralPlate3'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      modeUpdatedAt: (data['modeUpdatedAt'] as Timestamp).toDate(),
      referralsUpdatedAt: (data['referralsUpdatedAt'] as Timestamp).toDate(),
    );
  }
}
