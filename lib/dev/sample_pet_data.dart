import '../models/check_in.dart';
import '../models/corgi_animation_config.dart';
import '../models/letter.dart';
import '../models/letter_category.dart';
import '../models/memory.dart';
import '../models/pet_data.dart';

/// 앱 실행·UI 테스트용 샘플 프로필 (손포동)
class SamplePetData {
  SamplePetData._();

  static const String petName = '손포동';
  static const int daysLivedTogether = 4918;
  static const int daysSincePassing = 67;

  static PetData create({DateTime? now}) {
    final today = now ?? DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final passedDate = todayDate.subtract(const Duration(days: daysSincePassing));
    final birthDate = passedDate.subtract(const Duration(days: daysLivedTogether));

    final letters = [
      Letter(
        id: 'sample-letter-1',
        content: '포동아, 오늘도 하늘은 맑았어. 산책길에 벚꽃이 피기 시작했는데, '
            '너랑 같이 걷던 생각이 났어. 보고 싶다.',
        createdAt: todayDate.subtract(const Duration(days: 3)),
        category: LetterCategory.longing,
      ),
      Letter(
        id: 'sample-letter-2',
        content: '간식 줄 때마다 꼬리 치던 네 모습이 아직도 선명해. '
            '고마웠어, 우리 아이.',
        createdAt: todayDate.subtract(const Duration(days: 12)),
        category: LetterCategory.gratitude,
      ),
      Letter(
        id: 'sample-letter-3',
        content: '오늘은 회사에서 힘든 일이 있었는데, 집에 오니 네 사진이 먼저 보여. '
            '덕분에 조금 숨을 고를 수 있었어.',
        createdAt: todayDate.subtract(const Duration(days: 1)),
        category: LetterCategory.daily,
      ),
    ];

    final memories = [
      Memory(
        id: 'sample-memory-1',
        title: '첫 산책',
        content: '처음 목줄을 채우고 나갔을 때 겁먹지 않고 앞서 나가던 날.',
        createdAt: todayDate.subtract(const Duration(days: 20)),
        memoryDate: birthDate.add(const Duration(days: 120)),
      ),
      Memory(
        id: 'sample-memory-2',
        title: '좋아하던 간식',
        content: '닭가슴살 간식 냄새를 맡으면 앉은 자세에서 점프하려고 하던 버릇.',
        createdAt: todayDate.subtract(const Duration(days: 8)),
        memoryDate: passedDate.subtract(const Duration(days: 200)),
      ),
      Memory(
        id: 'sample-memory-3',
        title: '비 오는 날',
        content: '창밖 빗소리를 들으며 소파에 나란히 앉아 있던 오후.',
        createdAt: todayDate.subtract(const Duration(days: 2)),
        memoryDate: passedDate.subtract(const Duration(days: 30)),
      ),
    ];

    final checkIns = List<CheckIn>.generate(6, (index) {
      final day = todayDate.subtract(Duration(days: 5 - index));
      final moods = [
        CheckInMood.hard,
        CheckInMood.okay,
        CheckInMood.calm,
        CheckInMood.grateful,
        CheckInMood.okay,
        CheckInMood.calm,
      ];
      return CheckIn(
        id: 'sample-checkin-$index',
        mood: moods[index],
        note: index == 0 ? '조금 울었어' : '',
        createdAt: day,
      );
    });

    return PetData(
      petName: petName,
      adoptedAt: todayDate.subtract(const Duration(days: 10)),
      hungerScore: 82,
      affectionScore: 78,
      letters: letters,
      memories: memories,
      checkIns: checkIns,
      completedMilestones: const ['first_letter', 'week_1', 'month_1', 'day_49'],
      isOnboarded: true,
      birthDate: birthDate,
      passedDate: passedDate,
      memorialStory: '산책과 간식을 사랑하던 우리 가족의 코기.',
      favoriteSnack: '닭가슴살 간식',
      favoriteWalkSpot: '집 앞 공원 산책로',
      corgiVariant: CorgiVariant.withTail,
      lastFedAt: today.subtract(const Duration(hours: 2)),
      lastPettedAt: today.subtract(const Duration(hours: 5)),
      lastActiveAt: today,
    );
  }
}
