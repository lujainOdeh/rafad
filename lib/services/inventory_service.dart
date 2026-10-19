import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/inventory_model.dart';

class InventoryService {
  final CollectionReference _inventoryCollection =
      FirebaseFirestore.instance.collection('inventory');

  Future<void> createDeviceOffer(InventoryModel item) async {
    try {
      await _inventoryCollection.doc(item.item_id).set(item.toJson());
    } on FirebaseException catch (e) {
      print('Error creating device offer: ${e.message}');
      rethrow;
    }
  }

  Future<List<InventoryModel>> getAvailableDevices() async {
    try {
      final QuerySnapshot querySnapshot = await _inventoryCollection
          .where('status', isEqualTo: 'In_Entity_Stock')
          .get();
      return querySnapshot.docs
          .map((doc) => InventoryModel.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    } on FirebaseException catch (e) {
      print('Error getting available devices: ${e.message}');
      rethrow;
    }
  }

  Future<InventoryModel?> getDeviceById(String itemId) async {
    try {
      final DocumentSnapshot doc = await _inventoryCollection.doc(itemId).get();
      if (doc.exists) {
        return InventoryModel.fromJson(doc.data() as Map<String, dynamic>);
      }
      return null;
    } on FirebaseException catch (e) {
      print('Error getting device by ID: ${e.message}');
      rethrow;
    }
  }

  Future<void> updateDeviceStatus(String itemId, String newStatus) async {
    try {
      await _inventoryCollection.doc(itemId).update({'status': newStatus});
    } on FirebaseException catch (e) {
      print('Error updating device status: ${e.message}');
      rethrow;
    }
  }
}