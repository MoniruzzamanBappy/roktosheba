import 'package:cloud_firestore/cloud_firestore.dart';

class DonorModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String bloodGroup;
  final String district;
  final String area;
  final String lastDonationDate;
  final bool isAvailable;
  final DateTime createdAt;
  final DateTime updatedAt;

  DonorModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.bloodGroup,
    required this.district,
    required this.area,
    required this.lastDonationDate,
    required this.isAvailable,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'bloodGroup': bloodGroup,
      'district': district,
      'area': area,
      'lastDonationDate': lastDonationDate,
      'isAvailable': isAvailable,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory DonorModel.fromMap(Map<String, dynamic> map) {
    return DonorModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      bloodGroup: map['bloodGroup'] ?? '',
      district: map['district'] ?? '',
      area: map['area'] ?? '',
      lastDonationDate: map['lastDonationDate'] ?? '',
      isAvailable: map['isAvailable'] ?? true,
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}
