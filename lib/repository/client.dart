import 'package:cloud_firestore/cloud_firestore.dart';

class Client {
  final String uid;
  final String email;
  final String firstName;
  final String lastName;
  final String phone;
  final String? mode;
  final double? offerPrice;
  final double? sellPrice;
  final String? referralPlate1;
  final String? referralPlate2;
  final String? referralPlate3;
  final DateTime createdAt;
  final DateTime? modeUpdatedAt;
  final DateTime? referralsUpdatedAt;

  Client({
    required this.uid,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.phone,
    this.mode,
    this.offerPrice,
    this.sellPrice,
    this.referralPlate1,
    this.referralPlate2,
    this.referralPlate3,
    required this.createdAt,
    this.modeUpdatedAt,
    this.referralsUpdatedAt,
  });

  factory Client.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Client(
      uid: data['uid'] ?? '',
      email: data['email'] ?? '',
      firstName: data['firstName'] ?? '',
      lastName: data['lastName'] ?? '',
      phone: data['phone'] ?? '',
      mode: data['mode'],
      offerPrice: (data['offerPrice'] != null)
          ? (data['offerPrice'] as num).toDouble()
          : null,
      sellPrice: (data['sellPrice'] != null)
          ? (data['sellPrice'] as num).toDouble()
          : null,
      referralPlate1: data['referralPlate1'],
      referralPlate2: data['referralPlate2'],
      referralPlate3: data['referralPlate3'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      modeUpdatedAt: data['modeUpdatedAt'] != null
          ? (data['modeUpdatedAt'] as Timestamp).toDate()
          : null,
      referralsUpdatedAt: data['referralsUpdatedAt'] != null
          ? (data['referralsUpdatedAt'] as Timestamp).toDate()
          : null,
    );
  }
}
