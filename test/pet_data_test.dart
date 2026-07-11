import 'package:flutter_test/flutter_test.dart';
import 'package:petagain/models/check_in.dart';
import 'package:petagain/models/corgi_animation_config.dart';
import 'package:petagain/models/letter.dart';
import 'package:petagain/models/letter_category.dart';
import 'package:petagain/models/memory.dart';
import 'package:petagain/models/pet_data.dart';

void main() {
  group('PetData dates', () {
    test('daysTogether counts inclusive span', () {
      final data = PetData.initial().copyWith(
        birthDate: DateTime(2020, 1, 1),
        passedDate: DateTime(2024, 1, 1),
      );
      expect(data.daysTogether, 1461);
    });

    test('daysSincePassing from passedDate', () {
      final today = DateTime.now();
      final data = PetData.initial().copyWith(
        passedDate: today.subtract(const Duration(days: 30)),
      );
      expect(data.daysSincePassing, 30);
    });

    test('isMemorialDay true on anniversary', () {
      final now = DateTime.now();
      final data = PetData.initial().copyWith(
        passedDate: DateTime(2020, now.month, now.day),
      );
      expect(data.isMemorialDay, isTrue);
    });

    test('isBirthday true on birth anniversary', () {
      final now = DateTime.now();
      final data = PetData.initial().copyWith(
        birthDate: DateTime(2015, now.month, now.day),
      );
      expect(data.isBirthday, isTrue);
    });
  });

  group('PetData JSON roundtrip', () {
    test('serializes and deserializes full profile', () {
      final original = PetData.initial().copyWith(
        petName: '코코',
        isOnboarded: true,
        birthDate: DateTime(2019, 5, 1),
        passedDate: DateTime(2024, 5, 1),
        memorialStory: '사랑했어',
        favoriteSnack: '닭가슴살',
        favoriteWalkSpot: '한강공원',
        corgiVariant: CorgiVariant.noTail,
        homeBackgroundId: 'rainbow',
        letters: [
          Letter(
            id: '1',
            content: '보고싶어',
            createdAt: DateTime(2024, 6, 1),
            category: LetterCategory.longing,
          ),
        ],
        memories: [
          Memory(
            id: 'm1',
            title: '첫 산책',
            content: '꼬리 흔들었어',
            createdAt: DateTime(2024, 6, 2),
            memoryDate: DateTime(2020, 1, 1),
          ),
        ],
        checkIns: [
          CheckIn(
            id: 'c1',
            mood: CheckInMood.calm,
            note: '괜찮아',
            createdAt: DateTime(2024, 6, 3),
          ),
        ],
        completedMilestones: const ['first_letter', 'week_1'],
      );

      final restored = PetData.fromJson(original.toJson());
      expect(restored.petName, '코코');
      expect(restored.isOnboarded, isTrue);
      expect(restored.favoriteSnack, '닭가슴살');
      expect(restored.favoriteWalkSpot, '한강공원');
      expect(restored.corgiVariant, CorgiVariant.noTail);
      expect(restored.homeBackgroundId, 'rainbow');
      expect(restored.letters.length, 1);
      expect(restored.letters.first.category, LetterCategory.longing);
      expect(restored.memories.length, 1);
      expect(restored.checkIns.first.mood, CheckInMood.calm);
      expect(restored.completedMilestones, ['first_letter', 'week_1']);
    });
  });

  group('PetData mutations', () {
    test('withMilestone does not duplicate', () {
      var data = PetData.initial().withMilestone('week_1');
      data = data.withMilestone('week_1');
      expect(data.completedMilestones, ['week_1']);
    });
  });
}
