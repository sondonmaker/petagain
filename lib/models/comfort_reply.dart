import 'letter_category.dart';
import 'messenger_corgi.dart';

/// 편지 전달 후 — 떠난 아이의 마음을 [MessengerCorgi]가 전해 줌
class ComfortReply {
  static String forCategory(LetterCategory category, String petName) {
    final name = petName.isEmpty ? '우리 아이' : petName;
    final options = switch (category) {
      LetterCategory.longing => [
        '너를 그리워하고 있어. 꿈에서 꼭 만나자.',
        '멀리 있어도 마음은 이어져 있어. 혼자가 아니야.',
        '보고 싶은 마음, 다 받았어.',
      ],
      LetterCategory.sorry => [
        '미안해할 필요 없어. 너는 충분히 잘해줬어.',
        '네 사랑을 알고 있었어. 고마워.',
        '후회보다 추억이 더 크게 남을 거야.',
      ],
      LetterCategory.gratitude => [
        '나도 너에게 고마워하고 있어.',
        '함께한 시간은 영원히 빛날 거야.',
        '사랑해줘서 정말 고마워.',
      ],
      LetterCategory.daily => [
        '오늘 이야기 잘 들었어. 내일도 이야기해줘.',
        '항상 네 곁에 있을게.',
        '천천히, 네 속도대로 가도 괜찮아.',
      ],
    };
    final fromPet = options[DateTime.now().millisecond % options.length];
    return MessengerCorgi.relayFromPet(name, fromPet);
  }
}

/// 날짜·이름 기반 오늘의 위로 문구
class DailyAffirmation {
  static const _quotes = [
    '그리움은 사랑이 남아있다는 증거예요.',
    '오늘도 한 걸음, 천천히 걸어도 괜찮아요.',
    '슬퍼하는 것도 사랑의 일부예요.',
    '기억 속의 모습은 영원히 따뜻해요.',
    '당신은 충분히 잘하고 있어요.',
    '눈물은 마음을 씻어주는 비예요.',
    '함께한 날들은 사라지지 않아요.',
    '오늘 하늘을 보면, 그도 보고 있을지 몰라요.',
  ];

  static String today({String? petName}) {
    final day = DateTime.now().difference(DateTime(2020)).inDays;
    final name = (petName == null || petName.isEmpty) ? null : petName;
    if (name != null && day % 3 == 0) {
      return '오늘은 $name가 보고 싶은 날일 수 있어요. 그래도 괜찮아요.';
    }
    if (name != null && day % 3 == 1) {
      return '$name와의 추억은 사라지지 않아요. 천천히 떠올려도 돼요.';
    }
    return _quotes[day % _quotes.length];
  }
}
