import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'inventory_service.dart';

class DeviceWorkflowResult {
  const DeviceWorkflowResult({
    required this.completed,
    required this.status,
    required this.message,
    this.requestId,
    this.handoverId,
    this.loanId,
  });

  final bool completed;
  final String status;
  final String message;
  final String? requestId;
  final String? handoverId;
  final String? loanId;
}

class DeviceService {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  DeviceService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _db = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  Future<DeviceWorkflowResult> arrangeDeviceHandover({
    required String requestId,
    required Map<String, dynamic> handoverDetails,
  }) async {
    await InventoryService.verifyAuthenticated(_auth);
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw const InventoryQueryException(
        'UNAUTHENTICATED',
        'User must be logged in to arrange a handover.',
      );
    }

    final normalizedRequestId = requestId.trim();
    final location = _nonEmptyString(handoverDetails['location']);
    final time = _nonEmptyString(handoverDetails['time']);
    final date = handoverDetails['date'];
    if (normalizedRequestId.isEmpty ||
        location == null ||
        time == null ||
        !_hasHandoverDate(date)) {
      throw const InventoryQueryException(
        'INVALID_INPUT',
        'A request ID and valid handover location, date, and time are required.',
      );
    }

    final requestRef = _db.collection('requests').doc(normalizedRequestId);
    try {
      final existingHandovers = await _db
          .collection('handovers')
          .where('request_id', isEqualTo: normalizedRequestId)
          .get();
      if (existingHandovers.docs.length > 1) {
        throw const InventoryQueryException(
          'INVALID_STATE',
          'The request has multiple handover records.',
        );
      }
      final handoverRef = existingHandovers.docs.isEmpty
          ? _db.collection('handovers').doc()
          : existingHandovers.docs.single.reference;

      return await _db.runTransaction((transaction) async {
        final requestSnapshot = await transaction.get(requestRef);
        final requestData = requestSnapshot.data();
        if (!requestSnapshot.exists ||
            requestData == null ||
            requestData['status'] != 'Approved') {
          throw const InventoryQueryException(
            'INVALID_STATE',
            'Only an approved request can have a handover arranged.',
          );
        }

        final requestType = _handoverRequestType(requestData['request_type']);
        final itemId = _nonEmptyString(requestData['item_id']);
        final recipientId = _nonEmptyString(requestData['requester_id']);
        if (requestType == null || itemId == null || recipientId == null) {
          throw const InventoryQueryException(
            'INVALID_STATE',
            'The approved request is missing a supported type, item, or recipient.',
          );
        }

        final itemSnapshot = await transaction.get(
          _db.collection('inventory').doc(itemId),
        );
        final itemData = itemSnapshot.data();
        final ownerId = _nonEmptyString(itemData?['owner_id']);
        if (!itemSnapshot.exists || itemData == null || ownerId == null) {
          throw const InventoryQueryException(
            'INVALID_STATE',
            'The request inventory item has no verified custodian.',
          );
        }

        final custodianIds = await _custodianIds(
          transaction,
          itemData,
          ownerId,
        );
        if (!custodianIds.contains(currentUser.uid) &&
            currentUser.uid != recipientId) {
          throw const InventoryQueryException(
            'UNAUTHORIZED_PARTICIPANT',
            'Only the item custodian or request recipient may arrange this handover.',
          );
        }

        final handoverSnapshot = existingHandovers.docs.isEmpty
            ? null
            : await transaction.get(handoverRef);
        final oldHandoverData = handoverSnapshot?.data();
        if (handoverSnapshot != null &&
            (!handoverSnapshot.exists ||
                oldHandoverData == null ||
                oldHandoverData['request_id'] != normalizedRequestId)) {
          throw const InventoryQueryException(
            'INVALID_STATE',
            'The existing handover record is invalid.',
          );
        }

        final handover = <String, dynamic>{
          'handover_id': handoverRef.id,
          'request_id': normalizedRequestId,
          'owner_id': ownerId,
          'custodian_ids': custodianIds.toList(),
          'borrower_id': recipientId,
          'handover_details': {
            'location': location,
            'date': date is DateTime ? Timestamp.fromDate(date) : date,
            'time': time,
          },
          'status': 'Scheduled',
        };
        if (handoverSnapshot == null) {
          handover['created_at'] = FieldValue.serverTimestamp();
          handover['handover_confirmations'] = <String, dynamic>{};
          transaction.set(handoverRef, handover);
        } else {
          handover['handover_confirmations'] = FieldValue.delete();
          handover['completed_at'] = FieldValue.delete();
          transaction.update(handoverRef, handover);
        }
        transaction.update(requestRef, {'status': 'Handover_Arranged'});

        return DeviceWorkflowResult(
          completed: true,
          status: 'Handover_Arranged',
          message: 'Device handover arranged successfully.',
          requestId: normalizedRequestId,
          handoverId: handoverRef.id,
        );
      });
    } on InventoryQueryException {
      rethrow;
    } on FirebaseException catch (error) {
      throw _workflowFirebaseException(error, 'arrange handover');
    }
  }

  Future<DeviceWorkflowResult> confirmDeviceHandover({
    required String requestId,
    required bool handoverConfirmation,
  }) async {
    await InventoryService.verifyAuthenticated(_auth);
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw const InventoryQueryException(
        'UNAUTHENTICATED',
        'User must be logged in to confirm a handover.',
      );
    }

    final normalizedRequestId = requestId.trim();
    if (normalizedRequestId.isEmpty || !handoverConfirmation) {
      throw const InventoryQueryException(
        'INVALID_INPUT',
        'A request ID and positive handover confirmation are required.',
      );
    }

    final requestRef = _db.collection('requests').doc(normalizedRequestId);
    final handoversQuery = _db
        .collection('handovers')
        .where('request_id', isEqualTo: normalizedRequestId);

    try {
      final handoversSnapshot = await handoversQuery.get();
      if (handoversSnapshot.docs.length != 1) {
        throw const InventoryQueryException(
          'INVALID_STATE',
          'Exactly one arranged handover must exist for the request.',
        );
      }
      final handoverRef = handoversSnapshot.docs.single.reference;
      final requestBeforeTransaction = await requestRef.get();
      final itemIdBeforeTransaction = _nonEmptyString(
        requestBeforeTransaction.data()?['item_id'],
      );
      if (itemIdBeforeTransaction == null) {
        throw const InventoryQueryException(
          'INVALID_STATE',
          'The request does not reference an inventory item.',
        );
      }
      final existingLoans = await _db
          .collection('loans')
          .where('item_id', isEqualTo: itemIdBeforeTransaction)
          .get();

      return await _db.runTransaction((transaction) async {
        final requestSnapshot = await transaction.get(requestRef);
        final requestData = requestSnapshot.data();
        if (!requestSnapshot.exists ||
            requestData == null ||
            requestData['status'] != 'Handover_Arranged') {
          throw const InventoryQueryException(
            'INVALID_STATE',
            'The request is not ready for handover confirmation.',
          );
        }

        final handoverSnapshot = await transaction.get(handoverRef);
        final handoverData = handoverSnapshot.data();
        if (!handoverSnapshot.exists || handoverData == null) {
          throw const InventoryQueryException(
            'INVALID_STATE',
            'The arranged handover no longer exists.',
          );
        }

        final handoverDetails = _asStringMap(handoverData['handover_details']);
        final itemId = _nonEmptyString(requestData['item_id']);
        final borrowerId = _nonEmptyString(requestData['requester_id']);
        final handoverBorrowerId = _nonEmptyString(handoverData['borrower_id']);
        final handoverOwnerId = _nonEmptyString(handoverData['owner_id']);
        final detailsExist =
            _nonEmptyString(handoverDetails['location']) != null &&
            _nonEmptyString(handoverDetails['time']) != null &&
            _hasHandoverDate(handoverDetails['date']);

        if (handoverData['status'] != 'Scheduled' ||
            !detailsExist ||
            itemId == null ||
            borrowerId == null ||
            handoverBorrowerId != borrowerId ||
            handoverOwnerId == null) {
          throw const InventoryQueryException(
            'INVALID_STATE',
            'The arranged handover is missing valid participant or detail data.',
          );
        }

        final itemRef = _db.collection('inventory').doc(itemId);
        final itemSnapshot = await transaction.get(itemRef);
        final itemData = itemSnapshot.data();
        final ownerId = _nonEmptyString(itemData?['owner_id']);
        if (!itemSnapshot.exists ||
            itemData == null ||
            ownerId == null ||
            itemId != itemIdBeforeTransaction) {
          throw const InventoryQueryException(
            'DEVICE_UNAVAILABLE',
            'The handover inventory item is unavailable.',
          );
        }

        final requestType = _handoverRequestType(requestData['request_type']);
        if (requestType == null) {
          throw const InventoryQueryException(
            'INVALID_STATE',
            'The request type is not supported for handover confirmation.',
          );
        }
        final custodianIds = await _custodianIds(
          transaction,
          itemData,
          ownerId,
        );
        if (!custodianIds.contains(currentUser.uid) &&
            currentUser.uid != borrowerId) {
          throw const InventoryQueryException(
            'UNAUTHORIZED_CONFIRMATION',
            'Only an authorized custodian or request recipient may confirm this handover.',
          );
        }
        if (handoverOwnerId != ownerId) {
          throw const InventoryQueryException(
            'INVALID_STATE',
            'The handover custodian does not match the inventory owner.',
          );
        }

        final inventoryStatus = _nonEmptyString(
          itemData['inventory_status'] ?? itemData['status'],
        );
        final isAvailable =
            inventoryStatus == 'Available' ||
            inventoryStatus == 'In_Entity_Stock' ||
            (itemData['inventory_status'] == null &&
                inventoryStatus == 'Published');
        final lendingDuration = itemData['lending_duration'];
        final durationDays =
            lendingDuration is num &&
                lendingDuration > 0 &&
                lendingDuration == lendingDuration.toInt()
            ? lendingDuration.toInt()
            : null;
        if (!isAvailable) {
          throw const InventoryQueryException(
            'DEVICE_UNAVAILABLE',
            'The inventory item is not available for transfer.',
          );
        }

        final isLendingOffer =
            itemData['offer_type'] == 'Lending' ||
            itemData['type'] == 'For_Lending';
        final isDonationOffer =
            itemData['offer_type'] == 'Donation' ||
            itemData['type'] == 'For_Donation';
        if (requestType == 'Borrow' &&
            (!isLendingOffer || durationDays == null)) {
          throw const InventoryQueryException(
            'INVALID_STATE',
            'The borrowing request does not match an available lending offer.',
          );
        }
        if (requestType != 'Borrow' &&
            (itemData['offer_type'] != null || itemData['type'] != null) &&
            !isDonationOffer) {
          throw const InventoryQueryException(
            'INVALID_STATE',
            'The donation request does not match a donation item.',
          );
        }
        if (existingLoans.docs.any(
          (loan) => loan.data()['status'] == 'Active',
        )) {
          throw const InventoryQueryException(
            'DEVICE_UNAVAILABLE',
            'An active loan already exists for this item.',
          );
        }

        final confirmations = _asStringMap(
          handoverData['handover_confirmations'],
        );
        confirmations[currentUser.uid] = FieldValue.serverTimestamp();
        final mutualConfirmation =
            custodianIds.any(confirmations.containsKey) &&
            confirmations.containsKey(borrowerId);

        if (!mutualConfirmation) {
          transaction.update(handoverSnapshot.reference, {
            'handover_confirmations': confirmations,
          });
          return DeviceWorkflowResult(
            completed: false,
            status: 'Handover_Arranged',
            message: 'Handover confirmation recorded; waiting for the other participant.',
            requestId: normalizedRequestId,
            handoverId: handoverSnapshot.id,
          );
        }

        String? loanId;
        if (requestType == 'Borrow' && durationDays != null) {
          final startDate = DateTime.now();
          final loanRef = _db.collection('loans').doc();
          loanId = loanRef.id;
          transaction.set(loanRef, {
            'loan_id': loanRef.id,
            'handover_id': handoverSnapshot.id,
            'item_id': itemId,
            'request_id': normalizedRequestId,
            'owner_id': ownerId,
            'borrower_id': borrowerId,
            'status': 'Active',
            'start_date': Timestamp.fromDate(startDate),
            'due_date': Timestamp.fromDate(
              startDate.add(Duration(days: durationDays)),
            ),
          });
        } else if (requestType == 'Borrow') {
          throw const InventoryQueryException(
            'INVALID_STATE',
            'A positive lending duration is required to activate the loan.',
          );
        }

        final itemStatus = requestType == 'Borrow' ? 'Lent_Out' : 'Donated';
        transaction.update(itemRef, {
          'status': itemStatus,
          'inventory_status': itemStatus,
        });
        transaction.update(requestRef, {
          'status': requestType == 'Borrow' ? 'Active' : 'Completed',
        });
        transaction.update(handoverSnapshot.reference, {
          'handover_confirmations': confirmations,
          'status': 'Completed',
          'completed_at': FieldValue.serverTimestamp(),
        });

        return DeviceWorkflowResult(
          completed: true,
          status: requestType == 'Borrow' ? 'Active' : 'Completed',
          message: requestType == 'Borrow'
              ? 'Loan activated and handover completed.'
              : 'Donation handover completed.',
          requestId: normalizedRequestId,
          handoverId: handoverSnapshot.id,
          loanId: loanId,
        );
      });
    } on InventoryQueryException {
      rethrow;
    } on FirebaseException catch (error) {
      throw _workflowFirebaseException(error, 'confirm handover');
    }
  }

  Future<DeviceWorkflowResult> confirmDeviceReturn({
    required String loanId,
    required String returnConfirmationProof,
  }) async {
    await InventoryService.verifyAuthenticated(_auth);
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw const InventoryQueryException(
        'UNAUTHENTICATED',
        'User must be logged in to confirm a device return.',
      );
    }

    final normalizedLoanId = loanId.trim();
    final proof = returnConfirmationProof.trim();
    if (normalizedLoanId.isEmpty || proof.isEmpty) {
      throw const InventoryQueryException(
        'INVALID_INPUT',
        'A loan ID and non-empty return confirmation proof are required.',
      );
    }

    final loanRef = _db.collection('loans').doc(normalizedLoanId);

    try {
      return await _db.runTransaction((transaction) async {
        final loanSnapshot = await transaction.get(loanRef);
        final loanData = loanSnapshot.data();
        if (!loanSnapshot.exists ||
            loanData == null ||
            loanData['status'] != 'Active') {
          throw const InventoryQueryException(
            'LOAN_NOT_ACTIVE',
            'An active loan is required to confirm a return.',
          );
        }

        final ownerId = _nonEmptyString(loanData['owner_id']);
        final borrowerId = _nonEmptyString(loanData['borrower_id']);
        final itemId = _nonEmptyString(loanData['item_id']);
        final requestId = _nonEmptyString(loanData['request_id']);
        if (ownerId == null ||
            borrowerId == null ||
            ownerId == borrowerId ||
            itemId == null ||
            requestId == null) {
          throw const InventoryQueryException(
            'LOAN_NOT_ACTIVE',
            'The active loan is missing required participant or item data.',
          );
        }

        final itemRef = _db.collection('inventory').doc(itemId);
        final requestRef = _db.collection('requests').doc(requestId);
        final itemSnapshot = await transaction.get(itemRef);
        final requestSnapshot = await transaction.get(requestRef);
        final itemData = itemSnapshot.data();
        final requestData = requestSnapshot.data();
        final itemOwnerId = _nonEmptyString(itemData?['owner_id']);
        final custodianIds = itemData == null || itemOwnerId == null
            ? <String>{}
            : await _custodianIds(transaction, itemData, itemOwnerId);
        final inventoryStatus = _nonEmptyString(
          itemData?['inventory_status'] ?? itemData?['status'],
        );
        if (!itemSnapshot.exists ||
            !requestSnapshot.exists ||
            itemData == null ||
            requestData == null ||
            itemOwnerId != ownerId ||
            !custodianIds.contains(ownerId) ||
            inventoryStatus != 'Lent_Out' ||
            requestData['item_id'] != itemId ||
            requestData['requester_id'] != borrowerId ||
            requestData['status'] != 'Active') {
          throw const InventoryQueryException(
            'INVALID_STATE',
            'The active loan, item, and request records do not match.',
          );
        }

        final callerUid = currentUser.uid;
        if (!custodianIds.contains(callerUid) && callerUid != borrowerId) {
          throw const InventoryQueryException(
            'UNAUTHORIZED_CONFIRMATION',
            'Only a device custodian or borrower may confirm this return.',
          );
        }

        final confirmations = _asStringMap(loanData['return_confirmations']);
        final proofs = _asStringMap(loanData['return_confirmation_proofs']);
        confirmations[callerUid] = FieldValue.serverTimestamp();
        proofs[callerUid] = proof;
        final mutualConfirmation =
            custodianIds.any(confirmations.containsKey) &&
            confirmations.containsKey(borrowerId);

        if (!mutualConfirmation) {
          transaction.update(loanRef, {
            'return_confirmations': confirmations,
            'return_confirmation_proofs': proofs,
          });
          return DeviceWorkflowResult(
            completed: false,
            status: 'Active',
            message: 'Return confirmation recorded; waiting for the other participant.',
            requestId: requestId,
            loanId: normalizedLoanId,
          );
        }

        transaction.update(loanRef, {
          'status': 'Completed',
          'returned_at': FieldValue.serverTimestamp(),
          'return_confirmations': confirmations,
          'return_confirmation_proofs': proofs,
        });
        final restoredStatus =
            _nonEmptyString(itemData['managing_entity_id']) == null
            ? 'Available'
            : 'In_Entity_Stock';
        transaction.update(itemRef, {
          'status': restoredStatus,
          'inventory_status': restoredStatus,
        });
        transaction.update(requestRef, {'status': 'Completed'});

        return DeviceWorkflowResult(
          completed: true,
          status: 'Completed',
          message: 'Device return completed and loan closed.',
          requestId: requestId,
          loanId: normalizedLoanId,
        );
      });
    } on InventoryQueryException {
      rethrow;
    } on FirebaseException catch (error) {
      throw _workflowFirebaseException(error, 'confirm device return');
    }
  }

  InventoryQueryException _workflowFirebaseException(
    FirebaseException error,
    String operation,
  ) {
    if (error.code == 'aborted') {
      return InventoryQueryException(
        'TRANSACTION_FAILED',
        'Firestore aborted the transaction while attempting to $operation.',
      );
    }
    if (error.code == 'unauthenticated') {
      return const InventoryQueryException(
        'UNAUTHENTICATED',
        'Firebase rejected the current ID Token.',
      );
    }
    if (error.code == 'permission-denied') {
      return InventoryQueryException(
        'PERMISSION_DENIED',
        'Firebase denied the attempt to $operation: ${error.message}',
      );
    }
    return InventoryQueryException(
      'INTERNAL_ERROR',
      'Failed to $operation: ${error.message}',
    );
  }

  static String? _nonEmptyString(Object? value) =>
      value is String && value.trim().isNotEmpty ? value.trim() : null;

  static bool _hasHandoverDate(Object? value) =>
      (value is String && value.trim().isNotEmpty) ||
      value is Timestamp ||
      value is DateTime;

  static String? _handoverRequestType(Object? value) {
    if (value is! String) return null;
    final normalized = value.toLowerCase().replaceAll(RegExp('[^a-z]'), '');
    if (const {
      'borrow',
      'borrowrequest',
      'deviceborrow',
    }.contains(normalized)) {
      return 'Borrow';
    }
    if (const {
      'donation',
      'donationrequest',
      'devicedonation',
    }.contains(normalized)) {
      return 'Donation';
    }
    if (const {'need', 'needrequest', 'deviceneed'}.contains(normalized)) {
      return 'Need';
    }
    return null;
  }

  Future<Set<String>> _custodianIds(
    Transaction transaction,
    Map<String, dynamic> itemData,
    String ownerId,
  ) async {
    final custodianIds = <String>{ownerId};
    final managingEntityId = _nonEmptyString(itemData['managing_entity_id']);
    if (managingEntityId == null) return custodianIds;

    final entitySnapshot = await transaction.get(
      _db.collection('entities').doc(managingEntityId),
    );
    final entityCreatorId = _nonEmptyString(
      entitySnapshot.data()?['created_by_uid'],
    );
    if (entityCreatorId != null) custodianIds.add(entityCreatorId);
    return custodianIds;
  }

  static Map<String, dynamic> _asStringMap(Object? value) {
    if (value is! Map) return <String, dynamic>{};
    return value.map((key, entryValue) => MapEntry(key.toString(), entryValue));
  }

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
