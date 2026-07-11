import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:petagain/models/check_in.dart';
import 'package:petagain/models/corgi_animation_config.dart';
import 'package:petagain/models/dog_state.dart';
import 'package:petagain/models/letter_category.dart';
import 'package:petagain/models/pet_data.dart';
import 'package:petagain/models/pet_mood.dart';
import 'package:petagain/services/pet_controller.dart';
import 'package:petagain/services/pet_storage.dart';

import 'helpers/fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Memorial onboarding', () {
    test('saves profile fields', () async {
      final c = await createOnboardedControllerViaWizard(
        petName: '바둑이',
      );
      await c.updateMemorialProfile(
        favoriteSnack: '고구마',
        favoriteWalkSpot: '공원',
      );
      expect(c.isOnboarded, isTrue);
      expect(c.petName, '바둑이');
      expect(c.favoriteSnack, '고구마');
      expect(c.favoriteWalkSpot, '공원');
      expect(c.daysLivedTogether, greaterThan(0));
      c.dispose();
    });

    test('defaults empty name to 우리 아이', () async {
      final c = PetController();
      await c.completeMemorialOnboarding(
        petName: '   ',
        birthDate: DateTime(2020, 1, 1),
        passedDate: DateTime(2024, 1, 1),
      );
      expect(c.petName, '우리 아이');
      c.dispose();
    });
  });

  group('Home interactions', () {
    late PetController c;

    setUp(() async {
      c = await createOnboardedController();
    });

    tearDown(() => c.dispose());

    test('pet increases affection and plays jump', () {
      final before = c.affectionScore;
      c.pet();
      expect(c.affectionScore, greaterThan(before));
      expect(c.currentDogState, DogState.jump);
      expect(c.lastActionMessage, isNotNull);
    });

    test('feed increases hunger and starts walk', () {
      c = PetController(
        initialData: PetData.initial().copyWith(
          petName: '몽이',
          isOnboarded: true,
          hungerScore: 50,
          affectionScore: 70,
        ),
      );
      final ok = c.feed();
      expect(ok, isTrue);
      expect(c.hungerScore, greaterThan(50));
      expect(c.currentDogState, DogState.walk);
    });

    test('feed blocked when too full', () {
      c = PetController(
        initialData: PetData.initial().copyWith(
          petName: '몽이',
          isOnboarded: true,
          hungerScore: 96,
          affectionScore: 70,
        ),
      );
      expect(c.feed(), isFalse);
    });

    test('play requires affection 40+', () {
      c = PetController(
        initialData: PetData.initial().copyWith(
          petName: '몽이',
          isOnboarded: true,
          hungerScore: 80,
          affectionScore: 30,
        ),
      );
      expect(c.play(), isFalse);

      c = PetController(
        initialData: PetData.initial().copyWith(
          petName: '몽이',
          isOnboarded: true,
          hungerScore: 80,
          affectionScore: 50,
        ),
      );
      expect(c.play(), isTrue);
      expect(c.currentDogState, DogState.run);
    });

    test('takeWalk starts walk animation', () {
      c.takeWalk();
      expect(c.currentDogState, DogState.walk);
      expect(c.lastActionMessage, contains('산책'));
    });

    test('sniffAround plays sniff one-shot', () {
      c.sniffAround();
      expect(c.currentDogState, DogState.sniff);
    });

    test('sitDown plays sit one-shot', () {
      c.sitDown();
      expect(c.currentDogState, DogState.sit);
    });

    test('explore starts sniff walk', () {
      c.explore();
      expect(c.currentDogState, DogState.sniffWalk);
    });

    test('feed uses favoriteSnack in speech when set', () async {
      c.dispose();
      c = await createOnboardedController(favoriteSnack: '치킨');
      c.feed();
      expect(c.speechMessage, contains('치킨'));
    });

    test('mood reflects hunger and affection', () {
      c = PetController(
        initialData: PetData.initial().copyWith(
          petName: '몽이',
          hungerScore: 20,
          affectionScore: 70,
        ),
      );
      expect(c.mood, PetMood.hungry);

      c = PetController(
        initialData: PetData.initial().copyWith(
          petName: '몽이',
          hungerScore: 80,
          affectionScore: 20,
        ),
      );
      expect(c.mood, PetMood.lonely);

      c = PetController(
        initialData: PetData.initial().copyWith(
          petName: '몽이',
          hungerScore: 80,
          affectionScore: 80,
        ),
      );
      expect(c.mood, PetMood.happy);
    });
  });

  group('Letters', () {
    late PetController c;

    setUp(() async {
      c = await createOnboardedController();
    });

    tearDown(() => c.dispose());

    test('deliverLetter adds letter and schedules delayed reply', () async {
      await c.deliverLetter('보고싶어', category: LetterCategory.longing);
      expect(c.letters.length, 1);
      expect(c.letters.first.content, '보고싶어');
      expect(c.letters.first.category, LetterCategory.longing);
      expect(c.lastComfortReply, isNull);
      expect(c.pendingMessengerReplies, isNotEmpty);
      expect(c.currentDogState, DogState.sit);
    });

    test('processDueMessengerReplies delivers when time passed', () async {
      await c.deliverLetter('지연 답장');
      final pending = c.pendingMessengerReplies.first;
      expect(
        c.processDueMessengerReplies(
          pending.deliverAt.add(const Duration(seconds: 1)),
        ),
        isTrue,
      );
      expect(c.pendingMessengerReplies, isEmpty);
      expect(c.unreadMessengerReplies, isNotEmpty);
      expect(c.lastComfortReply, isNotNull);
    });

    test('markMessengerReplyRead clears unread', () async {
      await c.deliverLetter('읽기 테스트');
      final pending = c.pendingMessengerReplies.first;
      c.processDueMessengerReplies(
        pending.deliverAt.add(const Duration(seconds: 1)),
      );
      final id = c.unreadMessengerReplies.first.id;
      await c.markMessengerReplyRead(id);
      expect(c.unreadMessengerReplies, isEmpty);
    });

    test('first letter unlocks milestone', () async {
      await c.deliverLetter('첫 편지');
      expect(c.completedMilestones, contains('first_letter'));
    });

    test('lettersByCategory filters correctly', () async {
      await c.deliverLetter('a', category: LetterCategory.longing);
      await c.deliverLetter('b', category: LetterCategory.daily);
      expect(c.lettersByCategory(LetterCategory.longing).length, 1);
      expect(c.lettersByCategory(null).length, 2);
    });

    test('deleteLetter removes entry', () async {
      await c.deliverLetter('삭제할 편지');
      final id = c.letters.first.id;
      await c.deleteLetter(id);
      expect(c.letters, isEmpty);
    });

    test('clearComfortReply resets', () async {
      await c.deliverLetter('test');
      final pending = c.pendingMessengerReplies.first;
      c.processDueMessengerReplies(
        pending.deliverAt.add(const Duration(seconds: 1)),
      );
      expect(c.lastComfortReply, isNotNull);
      c.clearComfortReply();
      expect(c.lastComfortReply, isNull);
    });
  });

  group('Memories', () {
    late PetController c;

    setUp(() async {
      c = await createOnboardedController();
    });

    tearDown(() => c.dispose());

    test('addMemory stores entry', () async {
      await c.addMemory(
        title: '산책',
        content: '즐거웠어',
        memoryDate: DateTime(2020, 5, 1),
      );
      expect(c.memories.length, 1);
      expect(c.memories.first.title, '산책');
      expect(c.lastActionMessage, contains('저장'));
    });

    test('deleteMemory removes entry', () async {
      await c.addMemory(title: 't', content: 'c');
      await c.deleteMemory(c.memories.first.id);
      expect(c.memories, isEmpty);
    });
  });

  group('Check-ins', () {
    late PetController c;

    setUp(() async {
      c = await createOnboardedController();
    });

    tearDown(() => c.dispose());

    test('addCheckIn marks today', () async {
      await c.addCheckIn(mood: CheckInMood.calm, note: '오늘 괜찮아');
      expect(c.hasCheckedInToday, isTrue);
      expect(c.checkIns.first.note, '오늘 괜찮아');
    });

    test('checkInsLast7Days returns 7 slots', () async {
      await c.addCheckIn(mood: CheckInMood.okay);
      expect(c.checkInsLast7Days.length, 7);
      expect(c.checkInsLast7Days.last, isNotNull);
    });
  });

  group('Healing milestones', () {
    test('auto-unlocks day thresholds', () async {
      final c = await createOnboardedController(
        passedDate: DateTime.now().subtract(const Duration(days: 35)),
      );
      expect(c.reachedMilestones.map((m) => m.id), contains('month_1'));
      expect(c.upcomingMilestones.map((m) => m.id), contains('day_49'));
      c.dispose();
    });

    test('newlyUnlockedMilestone set on unlock', () async {
      final c = PetController(
        initialData: PetData.initial().copyWith(
          petName: '몽이',
          isOnboarded: true,
          birthDate: DateTime(2020, 1, 1),
          passedDate: DateTime.now().subtract(const Duration(days: 8)),
          completedMilestones: const ['first_letter'],
        ),
      );
      c.start();
      expect(c.newlyUnlockedMilestone?.id, 'week_1');
      c.clearNewlyUnlockedMilestone();
      expect(c.newlyUnlockedMilestone, isNull);
      c.dispose();
    });
  });

  group('Special days', () {
    test('memorial day triggers dialog flag on start', () async {
      final c = await createMemorialDayController();
      c.start();
      expect(c.showMemorialDayDialog, isTrue);
      expect(c.isMemorialDay, isTrue);
      c.clearMemorialDayDialog();
      expect(c.showMemorialDayDialog, isFalse);
      c.dispose();
    });
  });

  group('Profile & settings', () {
    test('updateMemorialProfile changes fields', () async {
      final c = await createOnboardedController();
      await c.updateMemorialProfile(
        petName: '뭉치',
        favoriteSnack: '간식',
      );
      expect(c.petName, '뭉치');
      expect(c.favoriteSnack, '간식');
      c.dispose();
    });

    test('setCorgiVariant persists variant', () async {
      final c = await createOnboardedController(variant: CorgiVariant.withTail);
      await c.setCorgiVariant(CorgiVariant.noTail);
      expect(c.corgiVariant, CorgiVariant.noTail);
      c.dispose();
    });
  });

  group('Persistence', () {
    test('initializeFromStorage restores data', () async {
      final storage = PetStorage();
      final c1 = await createOnboardedController(storage: storage, petName: '저장테스트');
      await c1.deliverLetter('persist me');
      c1.dispose();

      final c2 = PetController(storage: storage);
      await c2.initializeFromStorage();
      expect(c2.petName, '저장테스트');
      expect(c2.letters.length, 1);
      c2.dispose();
    });

    test('offline decay reduces stats after hours away', () async {
      final storage = PetStorage();
      await storage.save(
        PetData.initial().copyWith(
          petName: '몽이',
          isOnboarded: true,
          hungerScore: 80,
          affectionScore: 80,
          lastActiveAt: DateTime.now().subtract(const Duration(hours: 12)),
        ),
      );

      final c = PetController(storage: storage);
      await c.initializeFromStorage();
      expect(c.hungerScore, lessThan(80));
      expect(c.affectionScore, lessThan(80));
      c.dispose();
    });
  });

  group('Animation config', () {
    test('all 8 dog states have config', () {
      for (final state in DogState.values) {
        final config = CorgiAnimationConfig.forState(state);
        expect(config.frames, greaterThan(0));
        expect(config.fileName, startsWith('corgi_'));
      }
    });

    test('sit loops then returns to idle after holdAfter', () {
      fakeAsync((async) {
        final c = PetController();
        c.sitDown();
        expect(c.currentDogState, DogState.sit);
        expect(CorgiAnimationConfig.forState(DogState.sit).loop, isTrue);

        // Looping one-shots ignore onAnimationComplete
        c.onAnimationComplete();
        expect(c.currentDogState, DogState.sit);

        async.elapse(const Duration(seconds: 3));
        expect(c.currentDogState, DogState.sit);

        async.elapse(const Duration(seconds: 1));
        expect(c.currentDogState, DogState.idle);
        c.dispose();
      });
    });

    test('jump loops then returns to idle after holdAfter', () {
      fakeAsync((async) {
        final c = PetController();
        c.pet();
        expect(c.currentDogState, DogState.jump);
        async.elapse(const Duration(seconds: 2));
        expect(c.currentDogState, DogState.idle);
        c.dispose();
      });
    });
  });
}
