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

  /// Loads item details only after the item and its managing entity are verified to exist and be in the correct state.
  Future<Map<String, dynamic>> getDeviceDetails(String itemId) async {
    try {
      await InventoryService.verifyAuthenticated(_auth);

      final trimmedId = itemId.trim();
      if (trimmedId.isEmpty) {
        throw const InventoryQueryException(
          'NOT_FOUND',
          'item_id is missing or invalid.',
        );
      }

      final DocumentSnapshot<Map<String, dynamic>> itemDoc = await _db
          .collection('inventory')
          .doc(trimmedId)
          .get();
      final itemData = itemDoc.data();
      if (!itemDoc.exists || itemData == null) {
        throw const InventoryQueryException(
          'NOT_FOUND',
          'Item does not exist in inventory.',
        );
      }
      if (itemData['status'] != 'In_Entity_Stock') {
        throw const InventoryQueryException(
          'NOT_FOUND',
          'Inventory status is not In_Entity_Stock.',
        );
      }

      final rawManagingEntityId = itemData['managing_entity_id'];
      if (rawManagingEntityId is! String ||
          rawManagingEntityId.trim().isEmpty) {
        throw const InventoryQueryException(
          'NOT_FOUND',
          'managing_entity_id is missing or invalid.',
        );
      }

      final DocumentSnapshot<Map<String, dynamic>> entityDoc = await _db
          .collection('entities')
          .doc(rawManagingEntityId.trim())
          .get();
      final entityData = entityDoc.data();
      if (!entityDoc.exists || entityData == null) {
        throw const InventoryQueryException(
          'PERMISSION_DENIED',
          'Managing entity is not Approved.',
        );
      }
      if (entityData['status'] != 'Approved') {
        throw const InventoryQueryException(
          'PERMISSION_DENIED',
          'Managing entity is not Approved.',
        );
      }

      return {
        ...itemData,
        'item_id': itemDoc.id,
        'managing_entity_info': {...entityData, 'entity_id': entityDoc.id},
      };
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
        'Failed to get device details: ${e.message}',
      );
    } catch (e) {
      throw InventoryQueryException('INTERNAL_ERROR', '$e');
    }
  }

  /// Creates an inventory offer and returns its generated document ID.
  Future<String> createDeviceOffer({
    required String deviceType,
    required String condition,
    required String location,
    required String availability,
    required String offerType,
    required String imageUrl,
    int? lendingDurationDays,
  }) async {
    try {
      await InventoryService.verifyAuthenticated(_auth);
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw const InventoryQueryException(
          'UNAUTHENTICATED',
          'User must be logged in to create a device offer.',
        );
      }

      final normalizedOfferType = offerType.trim();
      if (deviceType.trim().isEmpty ||
          condition.trim().isEmpty ||
          location.trim().isEmpty ||
          availability.trim().isEmpty ||
          imageUrl.trim().isEmpty ||
          !const {'Donation', 'Lending'}.contains(normalizedOfferType)) {
        throw const InventoryQueryException(
          'INVALID_INPUT',
          'Missing mandatory specs, image_url, or a valid offer_type.',
        );
      }

      if (normalizedOfferType == 'Lending' &&
          (lendingDurationDays == null || lendingDurationDays <= 0)) {
        throw const InventoryQueryException(
          'INVALID_LENDING_DURATION',
          'A positive lending duration is required for Lending offers.',
        );
      }

      final docRef = await _db.collection('inventory').add({
        'owner_id': currentUser.uid,
        'device_type': deviceType.trim(),
        'condition': condition.trim(),
        'location': location.trim(),
        'availability': availability.trim(),
        'offer_type': normalizedOfferType,
        'image_url': imageUrl.trim(),
        'lending_duration': normalizedOfferType == 'Lending'
            ? lendingDurationDays
            : null,
        'status': 'Pending_Review',
        'created_at': FieldValue.serverTimestamp(),
      });

      return docRef.id;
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
        'Failed to create device offer: ${e.message}',
      );
    } catch (e) {
      throw InventoryQueryException('INTERNAL_ERROR', '$e');
    }
  }
}
