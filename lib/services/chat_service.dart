import 'package:cloud_firestore/cloud_firestore.dart';

class UserService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Fetch user data by UID
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>?;
      }
      return null;
    } catch (e) {
      throw 'Failed to fetch user data: $e';
    }
  }

  // Update user profile information
  Future<void> updateUserData(String uid, Map<String, dynamic> updatedData) async {
    try {
      await _db.collection('users').doc(uid).update(updatedData);
    } catch (e) {
      throw 'Failed to update user data: $e';
    }
  }
}