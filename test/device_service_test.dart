import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aoun/services/device_service.dart';
import 'package:aoun/services/inventory_service.dart';

class TestFirebaseAuth implements FirebaseAuth {
  TestFirebaseAuth(this.currentUser);

  @override
  User? currentUser;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class TestUser implements User {
  TestUser(this.idToken, {this.uid = 'test-user'});

  final String? idToken;

  @override
  final String uid;

  @override
  Future<String?> getIdToken([bool forceRefresh = false]) async => idToken;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const itemId = 'item-123';
  const entityId = 'entity-456';

  late FakeFirebaseFirestore firestore;
  late TestFirebaseAuth auth;
  late TestUser user;
  late DeviceService deviceService;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    user = TestUser('test-id-token');
    auth = TestFirebaseAuth(user);
    deviceService = DeviceService(firestore: firestore, auth: auth);
  });

  Future<void> seedItem({
    String status = 'In_Entity_Stock',
    Object? managingEntityId = entityId,
  }) async {
    await firestore.collection('inventory').doc(itemId).set({
      'name': 'Wheelchair',
      'category': 'Mobility',
      'type': 'For_Donation',
      'status': status,
      'available_from': DateTime.utc(2026, 1, 1),
      'managing_entity_id': managingEntityId,
    });
  }

  Future<String> createOffer({
    String deviceType = 'Wheelchair',
    String condition = 'Good',
    String location = 'Amman',
    String availability = 'Available now',
    String offerType = 'Donation',
    String imageUrl = 'https://example.com/device.jpg',
    int? lendingDurationDays,
  }) {
    return deviceService.createDeviceOffer(
      deviceType: deviceType,
      condition: condition,
      location: location,
      availability: availability,
      offerType: offerType,
      imageUrl: imageUrl,
      lendingDurationDays: lendingDurationDays,
    );
  }

  group('DeviceService.createDeviceOffer', () {
    test('creates a donation offer in Pending_Review', () async {
      final createdId = await createOffer();
      final document = await firestore
          .collection('inventory')
          .doc(createdId)
          .get();
      final offer = document.data();

      expect(document.exists, isTrue);
      expect(offer?['owner_id'], 'test-user');
      expect(offer?['device_type'], 'Wheelchair');
      expect(offer?['condition'], 'Good');
      expect(offer?['location'], 'Amman');
      expect(offer?['availability'], 'Available now');
      expect(offer?['offer_type'], 'Donation');
      expect(offer?['image_url'], 'https://example.com/device.jpg');
      expect(offer?['lending_duration'], isNull);
      expect(offer?['status'], 'Pending_Review');
    });

    test('creates a lending offer with its duration', () async {
      final createdId = await createOffer(
        offerType: 'Lending',
        lendingDurationDays: 14,
      );
      final offer =
          (await firestore.collection('inventory').doc(createdId).get()).data();

      expect(offer?['offer_type'], 'Lending');
      expect(offer?['lending_duration'], 14);
      expect(offer?['status'], 'Pending_Review');
    });

    test('rejects missing mandatory offer fields', () async {
      final invalidOffers = <Future<String> Function()>[
        () => createOffer(deviceType: ' '),
        () => createOffer(condition: ' '),
        () => createOffer(location: ' '),
        () => createOffer(availability: ' '),
        () => createOffer(imageUrl: ' '),
        () => createOffer(offerType: 'For_Lending'),
      ];

      for (final createInvalidOffer in invalidOffers) {
        await expectLater(
          createInvalidOffer(),
          throwsA(
            isA<InventoryQueryException>().having(
              (error) => error.code,
              'code',
              'INVALID_INPUT',
            ),
          ),
        );
      }

      expect((await firestore.collection('inventory').get()).docs, isEmpty);
    });

    test('rejects missing or non-positive lending duration', () async {
      for (final duration in <int?>[null, 0, -1]) {
        await expectLater(
          createOffer(offerType: 'Lending', lendingDurationDays: duration),
          throwsA(
            isA<InventoryQueryException>().having(
              (error) => error.code,
              'code',
              'INVALID_LENDING_DURATION',
            ),
          ),
        );
      }
    });

    test('requires an authenticated owner', () async {
      auth.currentUser = null;

      await expectLater(
        createOffer(),
        throwsA(
          isA<InventoryQueryException>().having(
            (error) => error.code,
            'code',
            'UNAUTHENTICATED',
          ),
        ),
      );
    });
  });

  group('DeviceService.getDeviceDetails', () {
    test('returns item and approved managing entity details', () async {
      await seedItem();
      await firestore.collection('entities').doc(entityId).set({
        'name': 'Rafad Center',
        'status': 'Approved',
      });

      final result = await deviceService.getDeviceDetails(itemId);

      expect(result['item_id'], itemId);
      expect(result['name'], 'Wheelchair');
      expect(result['type'], 'For_Donation');
      expect(result['status'], 'In_Entity_Stock');
      expect(result['managing_entity_id'], entityId);
      expect(result['managing_entity_info'], {
        'entity_id': entityId,
        'name': 'Rafad Center',
        'status': 'Approved',
      });

      final storedItem =
          (await firestore.collection('inventory').doc(itemId).get()).data();
      final storedEntity =
          (await firestore.collection('entities').doc(entityId).get()).data();
      expect(storedItem?['status'], 'In_Entity_Stock');
      expect(storedEntity?['status'], 'Approved');
    });

    test('rejects an empty item ID', () async {
      await expectLater(
        deviceService.getDeviceDetails('  '),
        throwsA(
          isA<InventoryQueryException>().having(
            (error) => error.code,
            'code',
            'NOT_FOUND',
          ),
        ),
      );
    });

    test('requires an authenticated user and a non-empty ID token', () async {
      auth.currentUser = null;
      await expectLater(
        deviceService.getDeviceDetails(itemId),
        throwsA(
          isA<InventoryQueryException>().having(
            (error) => error.code,
            'code',
            'UNAUTHENTICATED',
          ),
        ),
      );

      auth.currentUser = TestUser('');
      await expectLater(
        deviceService.getDeviceDetails(itemId),
        throwsA(
          isA<InventoryQueryException>().having(
            (error) => error.code,
            'code',
            'UNAUTHENTICATED',
          ),
        ),
      );
    });

    test('returns NOT_FOUND when the inventory item does not exist', () async {
      await expectLater(
        deviceService.getDeviceDetails(itemId),
        throwsA(
          isA<InventoryQueryException>().having(
            (error) => error.code,
            'code',
            'NOT_FOUND',
          ),
        ),
      );
    });

    test('returns NOT_FOUND when the item is not in entity stock', () async {
      await seedItem(status: 'Reserved');
      await firestore.collection('entities').doc(entityId).set({
        'name': 'Rafad Center',
        'status': 'Approved',
      });

      await expectLater(
        deviceService.getDeviceDetails(itemId),
        throwsA(
          isA<InventoryQueryException>().having(
            (error) => error.code,
            'code',
            'NOT_FOUND',
          ),
        ),
      );
    });

    test('returns NOT_FOUND when the managing entity ID is missing', () async {
      await seedItem(managingEntityId: '  ');

      await expectLater(
        deviceService.getDeviceDetails(itemId),
        throwsA(
          isA<InventoryQueryException>().having(
            (error) => error.code,
            'code',
            'NOT_FOUND',
          ),
        ),
      );
    });

    test(
      'returns PERMISSION_DENIED when the managing entity is missing',
      () async {
        await seedItem();

        await expectLater(
          deviceService.getDeviceDetails(itemId),
          throwsA(
            isA<InventoryQueryException>().having(
              (error) => error.code,
              'code',
              'PERMISSION_DENIED',
            ),
          ),
        );
      },
    );

    test(
      'returns PERMISSION_DENIED when the managing entity is not approved',
      () async {
        await seedItem();
        await firestore.collection('entities').doc(entityId).set({
          'name': 'Rafad Center',
          'status': 'Pending',
        });

        await expectLater(
          deviceService.getDeviceDetails(itemId),
          throwsA(
            isA<InventoryQueryException>().having(
              (error) => error.code,
              'code',
              'PERMISSION_DENIED',
            ),
          ),
        );
      },
    );
  });

  group('DeviceService.confirmDeviceHandover', () {
    Future<void> seedArrangedHandover({
      String requestStatus = 'Handover_Arranged',
      String handoverStatus = 'Scheduled',
      String offerType = 'Lending',
      String requestType = 'Borrow',
      Map<String, dynamic>? handoverDetails,
    }) async {
      await firestore.collection('requests').doc('request-1').set({
        'request_id': 'request-1',
        'requester_id': 'borrower-1',
        'item_id': itemId,
        'request_type': requestType,
        'status': requestStatus,
      });
      await firestore.collection('inventory').doc(itemId).set({
        'owner_id': 'owner-1',
        'offer_type': offerType,
        'lending_duration': 14,
        'status': 'Published',
      });
      await firestore.collection('handovers').doc('handover-1').set({
        'request_id': 'request-1',
        'owner_id': 'owner-1',
        'borrower_id': 'borrower-1',
        'status': handoverStatus,
        'handover_details':
            handoverDetails ??
            {
              'location': 'Amman',
              'date': DateTime.utc(2026, 11, 21),
              'time': '10:00',
            },
      });
    }

    test('activates the loan atomically after both parties confirm', () async {
      await seedArrangedHandover();
      auth.currentUser = TestUser('borrower-token', uid: 'borrower-1');

      final borrowerConfirmation = await deviceService.confirmDeviceHandover(
        requestId: 'request-1',
        handoverConfirmation: true,
      );
      expect(borrowerConfirmation.completed, isFalse);
      expect(borrowerConfirmation.status, 'Handover_Arranged');

      auth.currentUser = TestUser('owner-token', uid: 'owner-1');
      final ownerConfirmation = await deviceService.confirmDeviceHandover(
        requestId: 'request-1',
        handoverConfirmation: true,
      );

      expect(ownerConfirmation.completed, isTrue);
      expect(ownerConfirmation.status, 'Active');
      expect(ownerConfirmation.loanId, isNotNull);
      final loan =
          (await firestore
                  .collection('loans')
                  .doc(ownerConfirmation.loanId)
                  .get())
              .data();
      expect(loan?['status'], 'Active');
      expect(loan?['handover_id'], 'handover-1');
      expect(loan?['item_id'], itemId);
      expect(loan?['request_id'], 'request-1');
      expect(loan?['owner_id'], 'owner-1');
      expect(loan?['borrower_id'], 'borrower-1');
      expect(loan?['start_date'], isA<Timestamp>());
      expect(loan?['due_date'], isA<Timestamp>());
      expect(
        (loan!['due_date'] as Timestamp).millisecondsSinceEpoch -
            (loan['start_date'] as Timestamp).millisecondsSinceEpoch,
        const Duration(days: 14).inMilliseconds,
      );
      expect(
        (await firestore.collection('inventory').doc(itemId).get())
            .data()?['status'],
        'Lent_Out',
      );
      expect(
        (await firestore.collection('requests').doc('request-1').get())
            .data()?['status'],
        'Active',
      );
      expect(
        (await firestore.collection('handovers').doc('handover-1').get())
            .data()?['status'],
        'Completed',
      );
    });

    test('completes an approved donation without creating a loan', () async {
      await seedArrangedHandover(
        offerType: 'Donation',
        requestType: 'Donation',
      );
      auth.currentUser = TestUser('recipient-token', uid: 'borrower-1');

      final recipientConfirmation = await deviceService.confirmDeviceHandover(
        requestId: 'request-1',
        handoverConfirmation: true,
      );
      expect(recipientConfirmation.completed, isFalse);

      auth.currentUser = TestUser('owner-token', uid: 'owner-1');
      final custodianConfirmation = await deviceService.confirmDeviceHandover(
        requestId: 'request-1',
        handoverConfirmation: true,
      );

      expect(custodianConfirmation.completed, isTrue);
      expect(custodianConfirmation.status, 'Completed');
      expect(custodianConfirmation.loanId, isNull);
      expect((await firestore.collection('loans').get()).docs, isEmpty);
      expect(
        (await firestore.collection('inventory').doc(itemId).get())
            .data()?['status'],
        'Donated',
      );
      expect(
        (await firestore.collection('inventory').doc(itemId).get())
            .data()?['inventory_status'],
        'Donated',
      );
      expect(
        (await firestore.collection('requests').doc('request-1').get())
            .data()?['status'],
        'Completed',
      );
    });

    test(
      'blocks confirmation when an active loan already uses the item',
      () async {
        await seedArrangedHandover();
        await firestore.collection('loans').doc('existing-loan').set({
          'item_id': itemId,
          'status': 'Active',
        });
        auth.currentUser = TestUser('borrower-token', uid: 'borrower-1');

        await expectLater(
          deviceService.confirmDeviceHandover(
            requestId: 'request-1',
            handoverConfirmation: true,
          ),
          throwsA(
            isA<InventoryQueryException>().having(
              (error) => error.code,
              'code',
              'DEVICE_UNAVAILABLE',
            ),
          ),
        );
      },
    );

    test('rejects a request outside Handover_Arranged', () async {
      await seedArrangedHandover(requestStatus: 'Approved');

      await expectLater(
        deviceService.confirmDeviceHandover(
          requestId: 'request-1',
          handoverConfirmation: true,
        ),
        throwsA(
          isA<InventoryQueryException>().having(
            (error) => error.code,
            'code',
            'INVALID_STATE',
          ),
        ),
      );
    });

    test('rejects a donation offer in the lending flow', () async {
      await seedArrangedHandover(offerType: 'Donation');
      auth.currentUser = TestUser('borrower-token', uid: 'borrower-1');

      await expectLater(
        deviceService.confirmDeviceHandover(
          requestId: 'request-1',
          handoverConfirmation: true,
        ),
        throwsA(
          isA<InventoryQueryException>().having(
            (error) => error.code,
            'code',
            'INVALID_STATE',
          ),
        ),
      );
    });

    test('rejects a non-participant confirmation', () async {
      await seedArrangedHandover();
      auth.currentUser = TestUser('stranger-token', uid: 'stranger-1');

      await expectLater(
        deviceService.confirmDeviceHandover(
          requestId: 'request-1',
          handoverConfirmation: true,
        ),
        throwsA(
          isA<InventoryQueryException>().having(
            (error) => error.code,
            'code',
            'UNAUTHORIZED_CONFIRMATION',
          ),
        ),
      );
    });
  });

  group('DeviceService.arrangeDeviceHandover', () {
    Future<void> seedApprovedRequest({
      String status = 'Approved',
      String requestType = 'Borrow',
    }) async {
      await firestore.collection('requests').doc('request-arrange').set({
        'request_id': 'request-arrange',
        'requester_id': 'recipient-1',
        'request_type': requestType,
        'item_id': itemId,
        'status': status,
      });
      await firestore.collection('inventory').doc(itemId).set({
        'owner_id': 'owner-1',
        'status': 'Published',
      });
    }

    test(
      'creates a scheduled handover and advances the approved request',
      () async {
        await seedApprovedRequest(requestType: 'Need');
        auth.currentUser = TestUser('recipient-token', uid: 'recipient-1');

        final result = await deviceService.arrangeDeviceHandover(
          requestId: 'request-arrange',
          handoverDetails: {
            'location': 'Amman',
            'date': DateTime.utc(2026, 12, 1),
            'time': '10:30',
          },
        );

        expect(result.completed, isTrue);
        expect(result.status, 'Handover_Arranged');
        expect(result.handoverId, isNotNull);
        final handover =
            (await firestore
                    .collection('handovers')
                    .doc(result.handoverId)
                    .get())
                .data();
        expect(handover?['request_id'], 'request-arrange');
        expect(handover?['owner_id'], 'owner-1');
        expect(handover?['borrower_id'], 'recipient-1');
        expect(handover?['status'], 'Scheduled');
        expect(handover?['handover_details']?['date'], isA<Timestamp>());
        expect(
          (await firestore.collection('requests').doc('request-arrange').get())
              .data()?['status'],
          'Handover_Arranged',
        );
      },
    );

    test('allows the managing entity creator to arrange a handover', () async {
      await seedApprovedRequest();
      await firestore.collection('inventory').doc(itemId).update({
        'managing_entity_id': entityId,
      });
      await firestore.collection('entities').doc(entityId).set({
        'created_by_uid': 'entity-admin',
      });
      auth.currentUser = TestUser('entity-admin-token', uid: 'entity-admin');

      final result = await deviceService.arrangeDeviceHandover(
        requestId: 'request-arrange',
        handoverDetails: {
          'location': 'Amman',
          'date': '2026-12-01',
          'time': '10:30',
        },
      );

      final handover =
          (await firestore.collection('handovers').doc(result.handoverId).get())
              .data();
      expect(handover?['custodian_ids'], contains('entity-admin'));
    });

    test('updates an existing handover for an approved request', () async {
      await seedApprovedRequest();
      await firestore.collection('handovers').doc('existing-handover').set({
        'request_id': 'request-arrange',
        'owner_id': 'owner-1',
        'borrower_id': 'recipient-1',
        'status': 'Scheduled',
        'handover_confirmations': {'owner-1': Timestamp.now()},
      });
      auth.currentUser = TestUser('owner-token', uid: 'owner-1');

      final result = await deviceService.arrangeDeviceHandover(
        requestId: 'request-arrange',
        handoverDetails: {
          'location': 'Updated location',
          'date': '2026-12-02',
          'time': '11:00',
        },
      );

      expect(result.handoverId, 'existing-handover');
      final handover =
          (await firestore
                  .collection('handovers')
                  .doc('existing-handover')
                  .get())
              .data();
      expect(handover?['handover_details']?['location'], 'Updated location');
      expect(handover?['handover_confirmations'], isNull);
      expect(
        (await firestore.collection('handovers').get()).docs,
        hasLength(1),
      );
    });

    test(
      'rejects non-approved requests and unauthorized participants',
      () async {
        await seedApprovedRequest(status: 'Pending_Review');
        await expectLater(
          deviceService.arrangeDeviceHandover(
            requestId: 'request-arrange',
            handoverDetails: {
              'location': 'Amman',
              'date': '2026-12-01',
              'time': '10:30',
            },
          ),
          throwsA(
            isA<InventoryQueryException>().having(
              (error) => error.code,
              'code',
              'INVALID_STATE',
            ),
          ),
        );

        await firestore.collection('requests').doc('request-arrange').update({
          'status': 'Approved',
        });
        auth.currentUser = TestUser('stranger-token', uid: 'stranger-1');
        await expectLater(
          deviceService.arrangeDeviceHandover(
            requestId: 'request-arrange',
            handoverDetails: {
              'location': 'Amman',
              'date': '2026-12-01',
              'time': '10:30',
            },
          ),
          throwsA(
            isA<InventoryQueryException>().having(
              (error) => error.code,
              'code',
              'UNAUTHORIZED_PARTICIPANT',
            ),
          ),
        );
      },
    );

    test('rejects incomplete handover details', () async {
      await expectLater(
        deviceService.arrangeDeviceHandover(
          requestId: 'request-arrange',
          handoverDetails: {'location': 'Amman', 'time': '10:30'},
        ),
        throwsA(
          isA<InventoryQueryException>().having(
            (error) => error.code,
            'code',
            'INVALID_INPUT',
          ),
        ),
      );
    });
  });

  group('DeviceService.confirmDeviceReturn', () {
    Future<void> seedActiveLoan({bool entityManaged = true}) async {
      await firestore.collection('loans').doc('loan-1').set({
        'loan_id': 'loan-1',
        'request_id': 'request-1',
        'item_id': itemId,
        'handover_id': 'handover-1',
        'owner_id': 'owner-1',
        'borrower_id': 'borrower-1',
        'status': 'Active',
      });
      await firestore.collection('inventory').doc(itemId).set({
        'owner_id': 'owner-1',
        if (entityManaged) 'managing_entity_id': entityId,
        'status': 'Lent_Out',
      });
      await firestore.collection('requests').doc('request-1').set({
        'request_id': 'request-1',
        'requester_id': 'borrower-1',
        'item_id': itemId,
        'status': 'Active',
      });
    }

    test(
      'closes the loan only after both parties confirm with proof',
      () async {
        await seedActiveLoan();
        auth.currentUser = TestUser('borrower-token', uid: 'borrower-1');

        final borrowerConfirmation = await deviceService.confirmDeviceReturn(
          loanId: 'loan-1',
          returnConfirmationProof: 'borrower-proof',
        );
        expect(borrowerConfirmation.completed, isFalse);
        expect(borrowerConfirmation.status, 'Active');
        expect(
          (await firestore.collection('loans').doc('loan-1').get())
              .data()?['status'],
          'Active',
        );

        auth.currentUser = TestUser('owner-token', uid: 'owner-1');
        final ownerConfirmation = await deviceService.confirmDeviceReturn(
          loanId: 'loan-1',
          returnConfirmationProof: 'owner-proof',
        );

        expect(ownerConfirmation.completed, isTrue);
        expect(ownerConfirmation.status, 'Completed');
        final loan = (await firestore.collection('loans').doc('loan-1').get())
            .data();
        expect(loan?['status'], 'Completed');
        expect(loan?['returned_at'], isA<Timestamp>());
        expect(loan?['return_confirmation_proofs'], {
          'borrower-1': 'borrower-proof',
          'owner-1': 'owner-proof',
        });
        expect(
          (await firestore.collection('inventory').doc(itemId).get())
              .data()?['status'],
          'In_Entity_Stock',
        );
        expect(
          (await firestore.collection('requests').doc('request-1').get())
              .data()?['status'],
          'Completed',
        );
      },
    );

    test('restores an individually managed item to Available', () async {
      await seedActiveLoan(entityManaged: false);
      auth.currentUser = TestUser('borrower-token', uid: 'borrower-1');
      await deviceService.confirmDeviceReturn(
        loanId: 'loan-1',
        returnConfirmationProof: 'borrower-proof',
      );
      auth.currentUser = TestUser('owner-token', uid: 'owner-1');

      await deviceService.confirmDeviceReturn(
        loanId: 'loan-1',
        returnConfirmationProof: 'owner-proof',
      );

      final item = (await firestore.collection('inventory').doc(itemId).get())
          .data();
      expect(item?['status'], 'Available');
      expect(item?['inventory_status'], 'Available');
    });

    test('rejects return confirmation without an active loan', () async {
      await firestore.collection('loans').doc('loan-1').set({
        'status': 'Completed',
      });

      await expectLater(
        deviceService.confirmDeviceReturn(
          loanId: 'loan-1',
          returnConfirmationProof: 'proof',
        ),
        throwsA(
          isA<InventoryQueryException>().having(
            (error) => error.code,
            'code',
            'LOAN_NOT_ACTIVE',
          ),
        ),
      );
    });

    test('requires a return proof', () async {
      await expectLater(
        deviceService.confirmDeviceReturn(
          loanId: 'loan-1',
          returnConfirmationProof: ' ',
        ),
        throwsA(
          isA<InventoryQueryException>().having(
            (error) => error.code,
            'code',
            'INVALID_INPUT',
          ),
        ),
      );
    });

    test('rejects a non-participant confirmation', () async {
      await seedActiveLoan();
      auth.currentUser = TestUser('stranger-token', uid: 'stranger-1');

      await expectLater(
        deviceService.confirmDeviceReturn(
          loanId: 'loan-1',
          returnConfirmationProof: 'proof',
        ),
        throwsA(
          isA<InventoryQueryException>().having(
            (error) => error.code,
            'code',
            'UNAUTHORIZED_CONFIRMATION',
          ),
        ),
      );
    });
  });
}
