import 'package:cloud_firestore/cloud_firestore.dart';

class DeviceService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // BO-06: Load Home Content using official field name 'available_from'[cite: 10, 14]
  Stream<List<Map<String, dynamic>>> getHomeInventoryStream() {
    return _db
        .collection('inventory')
        .where('status', isEqualTo: 'In_Entity_Stock')
        .orderBy('available_from', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => {'id': doc.id, ...doc.data()})
            .toList());
  }

  // BO-07: Search Devices[cite: 10]
  Future<List<Map<String, dynamic>>> searchDevices(String queryText) async {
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
          .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
          .toList();
    } catch (e) {
      throw 'Failed to search devices: $e';
    }
  }

  // BO-08: Filter Devices using official field name 'managing_entity_id'[cite: 10, 14]
  Future<List<Map<String, dynamic>>> filterDevices({
    String? category,
    String? type, 
    String? managingEntityId,
  }) async {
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
          .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
          .toList();
    } catch (e) {
      throw 'Failed to filter devices: $e';
    }
  }
}