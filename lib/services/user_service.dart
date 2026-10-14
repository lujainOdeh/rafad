import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class UserService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<UserModel?> getUserData(String uid) async {
    try {
      DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromJson({
          ...doc.data() as Map<String, dynamic>,
          'uid': doc.id,
        });
      }
      return null;
    } catch (e) {
      throw 'Failed to fetch user data: $e';
    }
  }

 
  Future<void> updateUserData(String uid, Map<String, dynamic> updatedData) async {
    try {
      await _db.collection('users').doc(uid).update(updatedData);
    } catch (e) {
      throw 'Failed to update user data: $e';
    }
  }
}