import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DeviceService {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  DeviceService({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

 
  Stream<List<Map<String, dynamic>>> getHomeInventoryStream() {
    return _db
        .collection('inventory')
        .where('status', isEqualTo: 'In_Entity_Stock')
        .orderBy('available_from', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => {'item_id': doc.id, ...doc.data()})
            .toList());
  }

  /// البحث عن الأجهزة مع التحقق من المصادقة
  Future<List<Map<String, dynamic>>> searchDevices(String queryText) async {
    final User? currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw Exception('UNAUTHENTICATED: User session is missing or invalid.');
    }

    if (queryText.trim().isEmpty) return [];

    String normalizedQuery = queryText.trim().toLowerCase();

    try {
      QuerySnapshot snapshot = await _db
          .collection('inventory')
          .where('status', isEqualTo: 'In_Entity_Stock')
          .where('name', isGreaterThanOrEqualTo: normalizedQuery)
          .where('name', isLessThan: '$normalizedQuery\uf8ff')
          .orderBy('name')
          .get();

      return snapshot.docs
          .map((doc) => {'item_id': doc.id, ...doc.data() as Map<String, dynamic>})
          .toList();
    } on FirebaseException catch (e) {
      throw Exception('INTERNAL_ERROR: Failed to search devices: ${e.message}');
    } catch (e) {
      throw Exception('INTERNAL_ERROR: $e');
    }
  }


  Future<List<Map<String, dynamic>>> filterDevices({
    String? category,
    String? type, 
    String? managingEntityId,
  }) async {
    final User? currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw Exception('UNAUTHENTICATED: User session is missing or invalid.');
    }

    try {
      Query query = _db.collection('inventory').where('status', isEqualTo: 'In_Entity_Stock');

      if (category != null && category.isNotEmpty) {
        query = query.where('category', isEqualTo: category);
      }
      if (type != null && type.isNotEmpty) {
        query = query.where('type', isEqualTo: type);
      }
      if (managingEntityId != null && managingEntityId.isNotEmpty) {
        query = query.where('managing_entity_id', isEqualTo: managingEntityId);
      }

      QuerySnapshot snapshot = await query.get();
      return snapshot.docs
          .map((doc) => {'item_id': doc.id, ...doc.data() as Map<String, dynamic>})
          .toList();
    } on FirebaseException catch (e) {
      throw Exception('INTERNAL_ERROR: Failed to filter devices: ${e.message}');
    } catch (e) {
      throw Exception('INTERNAL_ERROR: $e');
    }
  }
}