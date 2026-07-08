import 'package:flutter_test/flutter_test.dart';
import 'package:petagain/data/comfort_wisdom_library.dart';
import 'package:petagain/models/comfort_wisdom.dart';

void main() {
  test('library has wisdom entries in every category', () {
    for (final category in ComfortWisdomCategory.values) {
      expect(
        ComfortWisdomLibrary.byCategory(category),
        isNotEmpty,
        reason: category.label,
      );
    }
  });

  test('pickDaily returns stable quote for same day', () {
    final date = DateTime(2026, 3, 15);
    expect(
      ComfortWisdomLibrary.pickDaily(date: date),
      ComfortWisdomLibrary.pickDaily(date: date),
    );
  });

  test('departure wisdom includes family worry theme', () {
    final items = ComfortWisdomLibrary.byCategory(ComfortWisdomCategory.departure);
    expect(
      items.any((w) => w.body.contains('엄마') || w.body.contains('가족')),
      isTrue,
    );
  });
}
