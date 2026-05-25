import 'package:cloud_firestore/cloud_firestore.dart';

class BloodRequestModel {
  final String id;
  final String patientName;
  final String bloodGroup;
  final int bagsNeeded;
  final String hospitalName;
  final String district;
  final String area;
  final String contactNumber;
  final String reason;
  final String urgency;
  final String status;
  final String requestedBy;
  final String requesterEmail;
  final DateTime createdAt;
  final DateTime updatedAt;

  BloodRequestModel({
    required this.id,
    required this.patientName,
    required this.bloodGroup,
    required this.bagsNeeded,
    required this.hospitalName,
    required this.district,
    required this.area,
    required this.contactNumber,
    required this.reason,
    required this.urgency,
    required this.status,
    required this.requestedBy,
    required this.requesterEmail,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'patientName': patientName,
      'bloodGroup': bloodGroup,
      'bagsNeeded': bagsNeeded,
      'hospitalName': hospitalName,
      'district': district,
      'area': area,
      'contactNumber': contactNumber,
      'reason': reason,
      'urgency': urgency,
      'status': status,
      'requestedBy': requestedBy,
      'requesterEmail': requesterEmail,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory BloodRequestModel.fromMap(Map<String, dynamic> map) {
    return BloodRequestModel(
      id: map['id'] ?? '',
      patientName: map['patientName'] ?? '',
      bloodGroup: map['bloodGroup'] ?? '',
      bagsNeeded: map['bagsNeeded'] ?? 1,
      hospitalName: map['hospitalName'] ?? '',
      district: map['district'] ?? '',
      area: map['area'] ?? '',
      contactNumber: map['contactNumber'] ?? '',
      reason: map['reason'] ?? '',
      urgency: map['urgency'] ?? 'Normal',
      status: map['status'] ?? 'Open',
      requestedBy: map['requestedBy'] ?? '',
      requesterEmail: map['requesterEmail'] ?? '',
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}
