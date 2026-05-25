import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  AuthService._();

  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static User? get currentUser => _auth.currentUser;

  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  static Future<UserCredential> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );

    await credential.user?.updateDisplayName(name.trim());
    await _syncUserProfile(credential.user, name: name, provider: 'password');

    return credential;
  }

  static Future<UserCredential> loginWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
    await _syncUserProfile(credential.user, provider: 'password');
    return credential;
  }

  static Future<UserCredential?> signInWithGoogle() async {
    final GoogleSignInAccount googleUser = await GoogleSignIn.instance.authenticate();
    final GoogleSignInAuthentication googleAuth = googleUser.authentication;

    final OAuthCredential credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    final userCredential = await _auth.signInWithCredential(credential);
    await _syncUserProfile(userCredential.user, provider: 'google.com');
    return userCredential;
  }

  static Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  static Future<void> logout() async {
    try {
      await GoogleSignIn.instance.signOut().timeout(const Duration(seconds: 3));
    } catch (_) {
      // Ignore Google sign-out errors for email/password users or web sessions.
    }

    await _auth.signOut();
  }

  static Future<void> _syncUserProfile(
    User? user, {
    String? name,
    String? provider,
  }) async {
    if (user == null) return;

    final docRef = _firestore.collection('users').doc(user.uid);
    final snapshot = await docRef.get();
    final data = snapshot.data();

    await docRef.set({
      'uid': user.uid,
      'name': (name?.trim().isNotEmpty ?? false) ? name!.trim() : (user.displayName ?? data?['name'] ?? ''),
      'email': (user.email ?? data?['email'] ?? '').toString().toLowerCase(),
      'phone': user.phoneNumber ?? data?['phone'] ?? '',
      'role': data?['role'] ?? 'user',
      'status': data?['status'] ?? 'active',
      'photoUrl': user.photoURL ?? data?['photoUrl'] ?? '',
      'provider': provider ?? (user.providerData.isNotEmpty ? user.providerData.first.providerId : 'password'),
      'createdAt': data?['createdAt'] ?? FieldValue.serverTimestamp(),
      'lastLoginAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
