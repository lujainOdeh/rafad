import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/entity_model.dart';

class EntityService {
  final FirebaseFirestore _db;

  EntityService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _entitiesCollection =>
      _db.collection('entities');

  CollectionReference<Map<String, dynamic>> get _licensesCollection =>
      _db.collection('digital_licenses');

  Future<String> registerEntity(EntityModel entity) async {
    try {
      final docRef = entity.entity_id.isEmpty
          ? _entitiesCollection.doc()
          : _entitiesCollection.doc(entity.entity_id);

      final Map<String, dynamic> data = entity.toJson();
      data['entity_id'] = docRef.id;

      await docRef.set(data);
      return docRef.id;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        Exception('Failed to register entity: $error'),
        stackTrace,
      );
    }
  }

  Future<EntityModel?> getEntityById(String entityId) async {
    try {
      final doc = await _entitiesCollection.doc(entityId).get();
      if (!doc.exists || doc.data() == null) return null;
      return EntityModel.fromJson({
        ...doc.data()!,
        'entity_id': doc.id,
      });
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        Exception('Failed to fetch entity $entityId: $error'),
        stackTrace,
      );
    }
  }

  Future<List<EntityModel>> getApprovedEntities({String? type}) async {
    try {
      Query<Map<String, dynamic>> query =
          _entitiesCollection.where('status', isEqualTo: 'Approved');

      if (type != null && type.isNotEmpty) {
        query = query.where('type', isEqualTo: type);
      }

      final snapshot = await query.get();
      return snapshot.docs.map((doc) {
        return EntityModel.fromJson({
          ...doc.data(),
          'entity_id': doc.id,
        });
      }).toList();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        Exception('Failed to fetch approved entities: $error'),
        stackTrace,
      );
    }
  }

  Future<void> updateEntityStatus(String entityId, String status) async {
    try {
      await _entitiesCollection.doc(entityId).update({'status': status});
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        Exception('Failed to update entity status: $error'),
        stackTrace,
      );
    }
  }

  Future<Map<String, dynamic>?> getMemberDigitalLicense(String memberUid) async {
    try {
      final snapshot = await _licensesCollection
          .where('member_uid', isEqualTo: memberUid)
          .where('status', isEqualTo: 'Active')
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return null;
      return snapshot.docs.first.data();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        Exception('Failed to fetch digital license for member $memberUid: $error'),
        stackTrace,
      );
    }
  }

  Future<String> issueDigitalLicense({
    required String memberUid,
    required String entityId,
    required String awqafApprovalNumber,
    required DateTime issueDate,
    required DateTime expiryDate,
  }) async {
    try {
      final docRef = _licensesCollection.doc();
      final licenseData = {
        'license_id': docRef.id,
        'member_uid': memberUid,
        'entity_id': entityId,
        'awqaf_approval_number': awqafApprovalNumber,
        'issue_date': Timestamp.fromDate(issueDate),
        'expiry_date': Timestamp.fromDate(expiryDate),
        'status': 'Active',
      };

      await docRef.set(licenseData);
      return docRef.id;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        Exception('Failed to issue digital license: $error'),
        stackTrace,
      );
    }
  }

  Future<bool> verifyLicenseValidity(String licenseId) async {
    try {
      final doc = await _licensesCollection.doc(licenseId).get();
      if (!doc.exists) return false;

      final data = doc.data()!;
      final status = data['status'] as String?;
      final expiryDate = (data['expiry_date'] as Timestamp?)?.toDate();

      if (status == 'Active' && expiryDate != null) {
        return expiryDate.isAfter(DateTime.now());
      }
      return false;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        Exception('Failed to verify license validity: $error'),
        stackTrace,
      );
    }
  }
}