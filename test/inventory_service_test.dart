import 'package:flutter_test/flutter_test.dart';
import 'package:aoun/services/inventory_service.dart';

void main() {
  group('InventoryService query helpers', () {
    test('normalizes search queries', () {
      expect(InventoryService.normalizeQuery('  WheelChair  '), 'wheelchair');
    });

    test('returns an empty normalized query for whitespace input', () {
      expect(InventoryService.normalizeQuery('   '), isEmpty);
    });

    test('rejects malformed or oversized search queries', () {
      expect(
        () => InventoryService.normalizeQuery('invalid\nquery'),
        throwsA(isA<InventoryQueryException>()),
      );
      expect(
        () => InventoryService.normalizeQuery('a' * 101),
        throwsA(isA<InventoryQueryException>()),
      );
    });

    test('accepts only approved inventory types', () {
      expect(InventoryService.validateType('For_Donation'), 'For_Donation');
      expect(
        () => InventoryService.validateType('Borrowed'),
        throwsA(isA<InventoryQueryException>()),
      );
    });

    test('trims and validates optional string filters', () {
      expect(InventoryService.validateCategory(' Mobility '), 'Mobility');
      expect(
        () => InventoryService.validateManagingEntityId('  '),
        throwsA(isA<InventoryQueryException>()),
      );
    });

    test('normalizes inventory names for stored search fields', () {
      expect(InventoryService.normalizeName('  WheelChair  '), 'wheelchair');
    });
  });
}
