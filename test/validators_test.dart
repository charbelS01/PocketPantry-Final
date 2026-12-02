import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/domain/item_validators.dart';
import 'package:pocket_pantry/domain/storage_location.dart';

void main() {
  final today = DateTime(2026, 12, 2);

  group('name', () {
    test('is required', () {
      expect(ItemValidators.name(''), 'Name is required');
      expect(ItemValidators.name('   '), 'Name is required');
      expect(ItemValidators.name(null), 'Name is required');
    });

    test('accepts 40 characters, rejects 41', () {
      expect(ItemValidators.name('a' * 40), isNull);
      expect(ItemValidators.name('a' * 41), contains('at most 40'));
    });

    test('spaces count too, like the counter under the field', () {
      expect(ItemValidators.name(' ${'a' * 40}'), contains('(41 now)'));
    });
  });

  group('expiry date', () {
    test('is required', () {
      expect(
        ItemValidators.expiryDate(null, today: today),
        'Choose an expiry date',
      );
    });

    test('today and later are accepted', () {
      expect(ItemValidators.expiryDate(today, today: today), isNull);
      expect(
        ItemValidators.expiryDate(DateTime(2026, 12, 9), today: today),
        isNull,
      );
    });

    test('cannot be in the past when adding', () {
      expect(
        ItemValidators.expiryDate(DateTime(2026, 12, 1), today: today),
        'Expiry date cannot be in the past',
      );
    });

    test('cannot be changed to a past date when editing', () {
      expect(
        ItemValidators.expiryDate(
          DateTime(2026, 11, 25),
          today: today,
          savedDate: DateTime(2026, 12, 9),
        ),
        'Expiry date cannot be in the past',
      );
    });

    test('an expired item may keep its own date when edited', () {
      final saved = DateTime(2026, 11, 20);
      expect(
        ItemValidators.expiryDate(saved, today: today, savedDate: saved),
        isNull,
      );
    });
  });

  group('storage location (Rule C)', () {
    test('must be chosen from the list', () {
      expect(ItemValidators.location(null), isNotNull);
      for (final location in StorageLocation.values) {
        expect(ItemValidators.location(location), isNull);
      }
    });

    test('is shown as the word', () {
      expect(StorageLocation.values.map((l) => l.label), [
        'Fridge',
        'Freezer',
        'Pantry',
      ]);
    });
  });
}
