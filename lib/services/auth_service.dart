import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get userStatus => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<bool> isEmailRegistered(String email) async {
    final querySnapshot = await _db
        .collection('users')
        .where('email', isEqualTo: email)
        .limit(1)
        .get();
    return querySnapshot.docs.isNotEmpty;
  }

  Future<UserCredential?> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String role,
  }) async {
    User? user;
    try {
      if (await isEmailRegistered(email)) {
        throw FirebaseAuthException(
          code: 'email-already-in-use',
          message: 'The email address is already in use.',
        );
      }

      // Password strength validation
      if (password.length < 8 ||
          !password.contains(RegExp(r'[A-Z]')) ||
          !password.contains(RegExp(r'[0-9]')) ||
          !password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
        throw FirebaseAuthException(
          code: 'weak-password',
          message: 'Password must be at least 8 characters long, contain at least one uppercase letter, one number, and one special character.',
        );
      }

      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      user = result.user;

      if (user != null) {
        try {
          await _db.collection('users').doc(user.uid).set({
            'uid': user.uid,
            'full_name': fullName,
            'email': email,
            'phone': phone,
            'roles': [role],
            'account_status': 'Active',
            'created_at': FieldValue.serverTimestamp(),
          });
        } catch (firestoreError) {
          await user.delete();
          rethrow;
        }
      }

      return result;
    } catch (e) {
      if (user != null && _auth.currentUser != null) {
        try {
          await user.delete();
        } catch (_) {}
      }
      rethrow;
    }
  }

  Future<UserCredential?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found for that email.';
      case 'wrong-password':
        return 'Wrong password provided for that user.';
      case 'email-already-in-use':
        return 'The account already exists for that email.';
      case 'weak-password':
        return 'Password must be at least 8 characters long, contain at least one uppercase letter, one number, and one special character.';
      case 'invalid-email':
        return 'The email address is invalid.';
      default:
        return e.message ?? 'An unknown error occurred.';
    }
  }
}
