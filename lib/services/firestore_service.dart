import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/blood_request_model.dart';
import '../models/donor_model.dart';

class FirestoreService {
  FirestoreService._();

  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> get _usersCollection {
    return _firestore.collection('users');
  }

  static CollectionReference<Map<String, dynamic>> get _donorsCollection {
    return _firestore.collection('donors');
  }

  static CollectionReference<Map<String, dynamic>>
  get _bloodRequestsCollection {
    return _firestore.collection('blood_requests');
  }

  // ---------------- USERS / ADMIN ----------------

  static Future<bool> isAdmin(String uid) async {
    final doc = await _usersCollection.doc(uid).get();

    if (!doc.exists || doc.data() == null) {
      return false;
    }

    final data = doc.data()!;
    return data['role'] == 'admin';
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> getAllUsers() {
    return _usersCollection.orderBy('email').snapshots();
  }

  static Future<int> getUsersCount() async {
    final snapshot = await _usersCollection.get();
    return snapshot.docs.length;
  }

  static Future<void> updateUserRole({
    required String uid,
    required String role,
  }) async {
    await _usersCollection.doc(uid).set({
      'role': role,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<void> updateUserStatus({
    required String uid,
    required String status,
  }) async {
    await _usersCollection.doc(uid).set({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<void> deleteUserData(String uid) async {
    await _usersCollection.doc(uid).delete();
  }

  static Future<void> deleteUserRelatedData(String uid) async {
    await _donorsCollection.doc(uid).delete();

    final requestSnapshot = await _bloodRequestsCollection
        .where('requestedBy', isEqualTo: uid)
        .get();

    final batch = _firestore.batch();

    for (final doc in requestSnapshot.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
  }

  // ---------------- DONORS ----------------

  static Future<void> saveDonorProfile(DonorModel donor) async {
    await _donorsCollection
        .doc(donor.uid)
        .set(donor.toMap(), SetOptions(merge: true));
  }

  static Future<DonorModel?> getDonorProfile(String uid) async {
    final doc = await _donorsCollection.doc(uid).get();

    if (!doc.exists || doc.data() == null) {
      return null;
    }

    return DonorModel.fromMap(doc.data()!);
  }

  static Stream<DonorModel?> donorProfileStream(String uid) {
    return _donorsCollection.doc(uid).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) {
        return null;
      }

      return DonorModel.fromMap(doc.data()!);
    });
  }

  static Stream<List<DonorModel>> getAvailableDonors({
    String? bloodGroup,
    String? district,
  }) {
    Query<Map<String, dynamic>> query = _donorsCollection.where(
      'isAvailable',
      isEqualTo: true,
    );

    if (bloodGroup != null && bloodGroup.isNotEmpty) {
      query = query.where('bloodGroup', isEqualTo: bloodGroup);
    }

    if (district != null && district.trim().isNotEmpty) {
      query = query.where('district', isEqualTo: district.trim());
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return DonorModel.fromMap(doc.data());
      }).toList();
    });
  }

  static Stream<List<DonorModel>> getAllDonors() {
    return _donorsCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return DonorModel.fromMap(doc.data());
      }).toList();
    });
  }

  static Future<int> getDonorsCount() async {
    final snapshot = await _donorsCollection.get();
    return snapshot.docs.length;
  }

  static Future<void> deleteDonor(String uid) async {
    await _donorsCollection.doc(uid).delete();
  }

  // ---------------- BLOOD REQUESTS ----------------

  static Future<void> createBloodRequest(BloodRequestModel request) async {
    final docRef = _bloodRequestsCollection.doc();

    final newRequest = BloodRequestModel(
      id: docRef.id,
      patientName: request.patientName,
      bloodGroup: request.bloodGroup,
      bagsNeeded: request.bagsNeeded,
      hospitalName: request.hospitalName,
      district: request.district,
      area: request.area,
      contactNumber: request.contactNumber,
      reason: request.reason,
      urgency: request.urgency,
      status: request.status,
      requestedBy: request.requestedBy,
      requesterEmail: request.requesterEmail,
      createdAt: request.createdAt,
      updatedAt: request.updatedAt,
    );

    await docRef.set(newRequest.toMap());
  }

  static Stream<List<BloodRequestModel>> getBloodRequests({
    String? bloodGroup,
    String? district,
  }) {
    Query<Map<String, dynamic>> query = _bloodRequestsCollection.where(
      'status',
      isEqualTo: 'Open',
    );

    if (bloodGroup != null && bloodGroup.isNotEmpty) {
      query = query.where('bloodGroup', isEqualTo: bloodGroup);
    }

    if (district != null && district.trim().isNotEmpty) {
      query = query.where('district', isEqualTo: district.trim());
    }

    return query.snapshots().map((snapshot) {
      final requests = snapshot.docs.map((doc) {
        return BloodRequestModel.fromMap(doc.data());
      }).toList();

      requests.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return requests;
    });
  }

  static Stream<List<BloodRequestModel>> getAllBloodRequests() {
    return _bloodRequestsCollection.snapshots().map((snapshot) {
      final requests = snapshot.docs.map((doc) {
        return BloodRequestModel.fromMap(doc.data());
      }).toList();

      requests.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return requests;
    });
  }

  static Future<int> getBloodRequestsCount() async {
    final snapshot = await _bloodRequestsCollection.get();
    return snapshot.docs.length;
  }

  static Future<void> closeBloodRequest(String requestId) async {
    await _bloodRequestsCollection.doc(requestId).update({
      'status': 'Closed',
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  static Future<void> deleteBloodRequest(String requestId) async {
    await _bloodRequestsCollection.doc(requestId).delete();
  }
}
