import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/inventory_model.dart';

class InventoryQueryException implements Exception {
  const InventoryQueryException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => '$code: $message';
}

class InventoryService {
  static const allowedTypes = {'For_Donation', 'For_Lending'};
  static const _maxQueryLength = 100;
  static const _maxFilterLength = 256;
  static final _controlCharacters = RegExp(r'[\x00-\x1F\x7F]');

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  InventoryService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _db = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _inventoryCollection =>
      _db.collection('inventory');

  static String normalizeName(String name) => name.trim().toLowerCase();

  static String normalizeQuery(String query) {
    final normalized = normalizeName(query);
    if (normalized.isEmpty) return '';
    if (normalized.length > _maxQueryLength ||
        _controlCharacters.hasMatch(normalized)) {
      throw const InventoryQueryException(
        'INVALID_INPUT',
        'Search query is malformed or too long.',
      );
    }
    return normalized;
  }

  static String? validateCategory(String? category) =>
      _validateOptionalFilter(category, 'category');

  static String? validateManagingEntityId(String? managingEntityId) =>
      _validateOptionalFilter(managingEntityId, 'managing_entity_id');

  static String? validateType(String? type) {
    final normalized = _validateOptionalFilter(type, 'type');
    if (normalized != null && !allowedTypes.contains(normalized)) {
      throw const InventoryQueryException(
        'INVALID_INPUT',
        'type must be For_Donation or For_Lending.',
      );
    }
    return normalized;
  }

  static Future<void> verifyAuthenticated(FirebaseAuth auth) async {
    final user = auth.currentUser;
    if (user == null) {
      throw const InventoryQueryException(
        'UNAUTHENTICATED',
        'User session is missing or invalid.',
      );
    }

    try {
      final token = await user.getIdToken();
      if (token == null || token.isEmpty) {
        throw const InventoryQueryException(
          'UNAUTHENTICATED',
          'Failed to verify Firebase ID Token.',
        );
      }
    } on FirebaseAuthException {
      throw const InventoryQueryException(
        'UNAUTHENTICATED',
        'Failed to verify Firebase ID Token.',
      );
    }
  }

  static String? _validateOptionalFilter(String? value, String fieldName) {
    if (value == null) return null;

    final normalized = value.trim();
    if (normalized.isEmpty ||
        normalized.length > _maxFilterLength ||
        _controlCharacters.hasMatch(normalized)) {
      throw InventoryQueryException(
        'INVALID_INPUT',
        '$fieldName must be a non-empty, valid string.',
      );
    }
    return normalized;
  }

  Future<void> createDeviceOffer(InventoryModel item) async {
    try {
      final docRef = item.item_id.isEmpty
          ? _inventoryCollection.doc()
          : _inventoryCollection.doc(item.item_id);

      final data = item.toJson();
      data['item_id'] = docRef.id;
      data['name'] = normalizeName(item.name);

      await docRef.set(data);
    } on FirebaseException catch (e) {
      throw Exception(
        'INTERNAL_ERROR: Error creating device offer: ${e.message}',
      );
    }
  }

  Future<List<InventoryModel>> getHomeInventoryContent() async {
    try {
      final User? currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw Exception('UNAUTHENTICATED: User session is missing or invalid.');
      }

      final QuerySnapshot<Map<String, dynamic>> querySnapshot =
          await _inventoryCollection
              .where('status', isEqualTo: 'In_Entity_Stock')
              .orderBy('available_from', descending: true)
              .limit(20)
              .get();

      return querySnapshot.docs.map((doc) {
        return InventoryModel.fromJson({...doc.data(), 'item_id': doc.id});
      }).toList();
    } on FirebaseAuthException catch (_) {
      throw Exception('UNAUTHENTICATED: Failed to verify Firebase ID Token.');
    } on FirebaseException catch (e) {
      throw Exception(
        'INTERNAL_ERROR: Failed to load home content: ${e.message}',
      );
    } catch (error) {
      throw Exception('INTERNAL_ERROR: $error');
    }
  }

  Future<List<InventoryModel>> searchDevices(String queryText) async {
    try {
      await verifyAuthenticated(_auth);
      final normalizedQuery = normalizeQuery(queryText);
      if (normalizedQuery.isEmpty) return [];

      final QuerySnapshot<Map<String, dynamic>> snapshot =
          await _inventoryCollection
              .where('status', isEqualTo: 'In_Entity_Stock')
              .where('name', isGreaterThanOrEqualTo: normalizedQuery)
              .where('name', isLessThanOrEqualTo: '$normalizedQuery\uf8ff')
              .orderBy('name')
              .get();

      return snapshot.docs.map((doc) {
        return InventoryModel.fromJson({...doc.data(), 'item_id': doc.id});
      }).toList();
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

  Future<List<InventoryModel>> filterDevices({
    String? category,
    String? type,
    String? managingEntityId,
  }) async {
    try {
      await verifyAuthenticated(_auth);
      final normalizedCategory = validateCategory(category);
      final normalizedType = validateType(type);
      final normalizedManagingEntityId = validateManagingEntityId(
        managingEntityId,
      );

      Query<Map<String, dynamic>> query = _inventoryCollection.where(
        'status',
        isEqualTo: 'In_Entity_Stock',
      );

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

      return snapshot.docs.map((doc) {
        return InventoryModel.fromJson({...doc.data(), 'item_id': doc.id});
      }).toList();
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

  Future<Map<String, dynamic>> getDeviceDetails(String itemId) async {
    try {
      final User? currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw Exception('UNAUTHENTICATED: User session is missing or invalid.');
      }

      if (itemId.trim().isEmpty) {
        throw Exception('NOT_FOUND: item_id is missing or invalid.');
      }

      final DocumentSnapshot<Map<String, dynamic>> itemDoc =
          await _inventoryCollection.doc(itemId).get();

      if (!itemDoc.exists || itemDoc.data() == null) {
        throw Exception('NOT_FOUND: Item does not exist in inventory.');
      }

      final itemData = itemDoc.data()!;
      if (itemData['status'] != 'In_Entity_Stock') {
        throw Exception('NOT_FOUND: Inventory status is not In_Entity_Stock.');
      }

      final managingEntityId = itemData['managing_entity_id'] as String?;
      if (managingEntityId == null || managingEntityId.isEmpty) {
        throw Exception('NOT_FOUND: managing_entity_id is missing.');
      }

      final DocumentSnapshot<Map<String, dynamic>> entityDoc = await _db
          .collection('entities')
          .doc(managingEntityId)
          .get();

      if (!entityDoc.exists || entityDoc.data() == null) {
        throw Exception('PERMISSION_DENIED: Managing entity not found.');
      }

      final entityData = entityDoc.data()!;
      if (entityData['status'] != 'Approved') {
        throw Exception('PERMISSION_DENIED: Managing entity is not Approved.');
      }

      return {
        'item_id': itemDoc.id,
        ...itemData,
        'managing_entity_info': {'entity_id': entityDoc.id, ...entityData},
      };
    } on FirebaseAuthException catch (_) {
      throw Exception('UNAUTHENTICATED: Failed to verify Firebase ID Token.');
    } catch (error) {
      if (error.toString().contains('UNAUTHENTICATED') ||
          error.toString().contains('NOT_FOUND') ||
          error.toString().contains('PERMISSION_DENIED')) {
        rethrow;
      }
      throw Exception('INTERNAL_ERROR: $error');
    }
  }

  Future<void> updateDeviceStatus(String itemId, String newStatus) async {
    try {
      await _inventoryCollection.doc(itemId).update({'status': newStatus});
    } on FirebaseException catch (e) {
      throw Exception(
        'INTERNAL_ERROR: Error updating device status: ${e.message}',
      );
    }
  }
}
