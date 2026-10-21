import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/inventory_model.dart';

class InventoryService {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  InventoryService({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _inventoryCollection =>
      _db.collection('inventory');

  Future<void> createDeviceOffer(InventoryModel item) async {
    try {
      final docRef = item.item_id.isEmpty
          ? _inventoryCollection.doc()
          : _inventoryCollection.doc(item.item_id);

      final data = item.toJson();
      data['item_id'] = docRef.id;

      await docRef.set(data);
    } on FirebaseException catch (e) {
      throw Exception('INTERNAL_ERROR: Error creating device offer: ${e.message}');
    }
  }

 
  Future<List<InventoryModel>> getHomeInventoryContent() async {
    try {
      final User? currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw Exception('UNAUTHENTICATED: User session is missing or invalid.');
      }

      final QuerySnapshot<Map<String, dynamic>> querySnapshot = await _inventoryCollection
          .where('status', isEqualTo: 'In_Entity_Stock')
          .orderBy('available_from', descending: true)
          .limit(20)
          .get();

      return querySnapshot.docs.map((doc) {
        return InventoryModel.fromJson({
          ...doc.data(),
          'item_id': doc.id,
        });
      }).toList();
      
    } on FirebaseAuthException catch (_) {
      throw Exception('UNAUTHENTICATED: Failed to verify Firebase ID Token.');
    } on FirebaseException catch (e) {
      throw Exception('INTERNAL_ERROR: Failed to load home content: ${e.message}');
    } catch (error) {
      throw Exception('INTERNAL_ERROR: $error');
    }
  }

  Future<List<InventoryModel>> searchDevices(String queryText) async {
    if (queryText.trim().isEmpty) return [];

    String normalizedQuery = queryText.trim().toLowerCase();

    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await _inventoryCollection
          .where('status', isEqualTo: 'In_Entity_Stock')
          .where('name', isGreaterThanOrEqualTo: normalizedQuery)
          .where('name', isLessThan: '$normalizedQuery\uf8ff')
          .orderBy('name')
          .get();

      return snapshot.docs.map((doc) {
        return InventoryModel.fromJson({
          ...doc.data(),
          'item_id': doc.id,
        });
      }).toList();
    } on FirebaseException catch (e) {
      throw Exception('INTERNAL_ERROR: Failed to search devices: ${e.message}');
    } catch (e) {
      throw Exception('INTERNAL_ERROR: $e');
    }
  }

  
  Future<List<InventoryModel>> filterDevices({
    String? category,
    String? type,
    String? managingEntityId,
  }) async {
    try {
      Query<Map<String, dynamic>> query = 
          _inventoryCollection.where('status', isEqualTo: 'In_Entity_Stock');

      if (category != null && category.isNotEmpty) {
        query = query.where('category', isEqualTo: category);
      }
      if (type != null && type.isNotEmpty) {
        query = query.where('type', isEqualTo: type);
      }
      if (managingEntityId != null && managingEntityId.isNotEmpty) {
        query = query.where('managing_entity_id', isEqualTo: managingEntityId);
      }

      final QuerySnapshot<Map<String, dynamic>> snapshot = await query.get();
      
      return snapshot.docs.map((doc) {
        return InventoryModel.fromJson({
          ...doc.data(),
          'item_id': doc.id,
        });
      }).toList();
    } on FirebaseException catch (e) {
      throw Exception('INTERNAL_ERROR: Failed to filter devices: ${e.message}');
    } catch (e) {
      throw Exception('INTERNAL_ERROR: $e');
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

   
      final DocumentSnapshot<Map<String, dynamic>> entityDoc = 
          await _db.collection('entities').doc(managingEntityId).get();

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
        'managing_entity_info': {
          'entity_id': entityDoc.id,
          ...entityData,
        },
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
      throw Exception('INTERNAL_ERROR: Error updating device status: ${e.message}');
    }
  }
}