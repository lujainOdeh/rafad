import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'inventory_service.dart';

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
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => {'item_id': doc.id, ...doc.data()})
              .toList(),
        );
  }

  /// البحث عن الأجهزة مع التحقق من المصادقة
  Future<List<Map<String, dynamic>>> searchDevices(String queryText) async {
    try {
      await InventoryService.verifyAuthenticated(_auth);
      final normalizedQuery = InventoryService.normalizeQuery(queryText);
      if (normalizedQuery.isEmpty) return [];

      final QuerySnapshot<Map<String, dynamic>> snapshot = await _db
          .collection('inventory')
          .where('status', isEqualTo: 'In_Entity_Stock')
          .where('name', isGreaterThanOrEqualTo: normalizedQuery)
          .where('name', isLessThanOrEqualTo: '$normalizedQuery\uf8ff')
          .orderBy('name')
          .get();

      return snapshot.docs
          .map((doc) => {'item_id': doc.id, ...doc.data()})
          .toList();
    } on InventoryQueryException {
      rethrow;
    } on FirebaseException catch (e) {
      if (e.code == 'unauthenticated') {
        throw const InventoryQueryException(
          'UNAUTHENTICATED',
          'Firebase rejected the current ID Token.',
        );
      }
      throw InventoryQueryException(
        'INTERNAL_ERROR',
        'Failed to search devices: ${e.message}',
      );
    } catch (e) {
      throw InventoryQueryException('INTERNAL_ERROR', '$e');
    }
  }

  Future<List<Map<String, dynamic>>> filterDevices({
    String? category,
    String? type,
    String? managingEntityId,
  }) async {
    try {
      await InventoryService.verifyAuthenticated(_auth);
      final normalizedCategory = InventoryService.validateCategory(category);
      final normalizedType = InventoryService.validateType(type);
      final normalizedManagingEntityId =
          InventoryService.validateManagingEntityId(managingEntityId);

      Query<Map<String, dynamic>> query = _db
          .collection('inventory')
          .where('status', isEqualTo: 'In_Entity_Stock');

      if (normalizedCategory != null) {
        query = query.where('category', isEqualTo: normalizedCategory);
      }
      if (normalizedType != null) {
        query = query.where('type', isEqualTo: normalizedType);
      }
      if (normalizedManagingEntityId != null) {
        query = query.where(
          'managing_entity_id',
          isEqualTo: normalizedManagingEntityId,
        );
      }

      final QuerySnapshot<Map<String, dynamic>> snapshot = await query.get();
      return snapshot.docs
          .map((doc) => {'item_id': doc.id, ...doc.data()})
          .toList();
    } on InventoryQueryException {
      rethrow;
    } on FirebaseException catch (e) {
      if (e.code == 'unauthenticated') {
        throw const InventoryQueryException(
          'UNAUTHENTICATED',
          'Firebase rejected the current ID Token.',
        );
      }
      throw InventoryQueryException(
        'INTERNAL_ERROR',
        'Failed to filter devices: ${e.message}',
      );
    } catch (e) {
      throw InventoryQueryException('INTERNAL_ERROR', '$e');
    }
  }
}
