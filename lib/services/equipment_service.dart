import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/equipment_model.dart';
import 'inventory_service.dart';

class EquipmentService {
    EquipmentService({FirebaseFirestore? firestore})
        : _firestore = firestore ?? FirebaseFirestore.instance;

    static const String _collectionName = 'inventory';
    final FirebaseFirestore _firestore;

    CollectionReference<Map<String, dynamic>> get _equipmentCollection =>
        _firestore.collection(_collectionName);

    Future<String> addEquipment(EquipmentModel equipment) async {
    try {
        final DocumentReference<Map<String, dynamic>> document =
            equipment.id.isEmpty
                ? _equipmentCollection.doc()
                : _equipmentCollection.doc(equipment.id);
        final Map<String, dynamic> data = equipment.toJson();
        data['item_id'] = document.id;
        data['name'] = InventoryService.normalizeName(equipment.name);
        await document.set(data);
        return document.id;
    } catch (error, stackTrace) {
        Error.throwWithStackTrace(
        Exception('Failed to add equipment: $error'),
        stackTrace,
        );
    }
    }

    Future<List<EquipmentModel>> getAvailableEquipment() async {
    try {
        final QuerySnapshot<Map<String, dynamic>> snapshot =
            await _equipmentCollection
                .where('status', isEqualTo: 'In_Entity_Stock')
                .get();
        return snapshot.docs
            .map((DocumentSnapshot<Map<String, dynamic>> document) =>
                EquipmentModel.fromJson(<String, dynamic>{
                ...document.data()!,
                'item_id': document.id,
                }))
            .toList();
    } catch (error, stackTrace) {
        Error.throwWithStackTrace(
        Exception('Failed to fetch available equipment: $error'),
        stackTrace,
        );
    }
    }

    Future<EquipmentModel?> getEquipmentById(String equipmentId) async {
    try {
        final DocumentSnapshot<Map<String, dynamic>> document =
            await _equipmentCollection.doc(equipmentId).get();
        if (!document.exists || document.data() == null) {
        return null;
        }
        return EquipmentModel.fromJson(<String, dynamic>{
        ...document.data()!,
        'item_id': document.id,
        });
    } catch (error, stackTrace) {
        Error.throwWithStackTrace(
        Exception('Failed to fetch equipment $equipmentId: $error'),
        stackTrace,
        );
    }
    }

    Future<void> updateEquipment(EquipmentModel equipment) async {
    try {
        final data = equipment.toJson();
        data['name'] = InventoryService.normalizeName(equipment.name);
        await _equipmentCollection.doc(equipment.id).update(data);
    } catch (error, stackTrace) {
        Error.throwWithStackTrace(
        Exception('Failed to update equipment ${equipment.id}: $error'),
        stackTrace,
        );
    }
    }

    Future<void> updateEquipmentStatus(String equipmentId, String status) async {
    try {
        await _equipmentCollection.doc(equipmentId).update(<String, dynamic>{
        'status': status,
        });
    } catch (error, stackTrace) {
        Error.throwWithStackTrace(
        Exception('Failed to update equipment status: $error'),
        stackTrace,
        );
    }
    }
}
