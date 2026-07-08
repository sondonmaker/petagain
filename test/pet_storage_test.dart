import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:petagain/models/pet_data.dart';
import 'package:petagain/services/pet_storage.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('save and load roundtrip', () async {
    final storage = PetStorage();
    final data = PetData.initial().copyWith(
      petName: '스토리지',
      isOnboarded: true,
      hungerScore: 55,
    );

    await storage.save(data);
    final loaded = await storage.load();

    expect(loaded, isNotNull);
    expect(loaded!.petName, '스토리지');
    expect(loaded.hungerScore, 55);
  });

  test('clear removes data', () async {
    final storage = PetStorage();
    await storage.save(PetData.initial().copyWith(petName: 'x', isOnboarded: true));
    await storage.clear();
    expect(await storage.load(), isNull);
  });

  test('load returns null when empty', () async {
    final storage = PetStorage();
    expect(await storage.load(), isNull);
  });
}
