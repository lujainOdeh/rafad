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
}
