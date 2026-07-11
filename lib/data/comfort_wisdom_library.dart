import '../models/comfort_wisdom.dart';

/// 반려동물·펫로스 전문가들이 전해주는 위로의 말 모음
class ComfortWisdomLibrary {
  ComfortWisdomLibrary._();

  static const List<ComfortWisdom> all = [
    ComfortWisdom(
      id: 'departure_worry',
      category: ComfortWisdomCategory.departure,
      title: '떠나는 순간, 가족을 걱정해요',
      body: '많은 반려동물 행동 전문가와 수의사들이 전합니다. '
          '강아지는 떠나는 순간 죽음 자체를 두려워하기보다, '
          '곁을 지켜주던 엄마·아빠가 괜찮을지 걱정한다고 해요.\n\n'
          '아이에게 “괜찮아, 고마워, 사랑해”라고 말해주는 것만으로도 '
          '마지막 순간을 편안하게 만들어 줄 수 있어요.',
      expertRole: '반려동물 행동 전문가',
    ),
    ComfortWisdom(
      id: 'departure_voice',
      category: ComfortWisdomCategory.departure,
      title: '목소리와 손길을 기억해요',
      body: '수의사들은 종종 이렇게 말합니다. '
          '아이는 마지막에도 당신의 목소리, 체온, 손길을 느끼며 떠난다고요.\n\n'
          '지금까지 해온 것처럼 곁에 있어 주는 것, '
          '그것이 아이에게는 가장 큰 위로가 됩니다.',
      expertRole: '수의사',
    ),
    ComfortWisdom(
      id: 'grief_natural',
      category: ComfortWisdomCategory.grief,
      title: '슬픔은 사랑의 크기만큼 와요',
      body: '애도 전문 상담사들은 말합니다. '
          '슬퍼하는 것은 약함이 아니라, 깊이 사랑했다는 자연스러운 반응이라고요.\n\n'
          '울고 싶을 때 울어도 괜찮아요. '
          '눈물은 마음을 조금씩 씻어 주는 비와 같아요.',
      expertRole: '애도 전문 상담사',
    ),
    ComfortWisdom(
      id: 'grief_timeline',
      category: ComfortWisdomCategory.grief,
      title: '슬픔에는 정해진 답이 없어요',
      body: '펫로스 상담사들은 “언제쯤 괜찮아지나요?”라는 질문에 '
          '“괜찮아지기보다, 함께 살아가게 된다”고 답하곤 해요.\n\n'
          '어제보다 덜 아프지 않아도 괜찮아요. '
          '천천히, 당신만의 속도로 가면 됩니다.',
      expertRole: '펫로스 상담사',
    ),
    ComfortWisdom(
      id: 'guilt_enough',
      category: ComfortWisdomCategory.guilt,
      title: '충분히 잘해주셨어요',
      body: '“더 해줄 걸”이라는 마음은 사랑이 깊었기 때문에 생깁니다. '
          '펫로스 상담사들은 이 죄책감을 ‘사랑의 그림자’라고 부르기도 해요.\n\n'
          '병원을 데려간 것, 밥을 챙긴 것, 산책을 나간 것, '
          '마지막까지 곁에 있은 것—그 모든 순간이 아이에게는 소중했어요.',
      expertRole: '펫로스 상담사',
    ),
    ComfortWisdom(
      id: 'guilt_decision',
      category: ComfortWisdomCategory.guilt,
      title: '이별의 결정도 사랑이에요',
      body: '무엇보다 아이의 고통을 덜어주려는 마음에서 내린 결정은 '
          '이기심이 아니라 가장 깊은 돌봄이에요.\n\n'
          '수의사들도 말합니다. '
          '때로는 보내주는 것이 남기는 것보다 더 큰 사랑일 수 있다고요.',
      expertRole: '수의사',
    ),
    ComfortWisdom(
      id: 'bond_world',
      category: ComfortWisdomCategory.bond,
      title: '당신이 세상 전부였어요',
      body: '반려동물 행동학자들은 강아지의 사회적 유대를 설명할 때 '
          '보호자를 ‘안전의 중심’이라고 말해요.\n\n'
          '아이에게 당신은 집이었고, 세상이었고, 가장 따뜻한 곳이었어요. '
          '그 기억은 아이 마음속에도 오래 남아 있어요.',
      expertRole: '반려동물 행동학자',
    ),
    ComfortWisdom(
      id: 'bond_hide_pain',
      category: ComfortWisdomCategory.bond,
      title: '아픈 걸 숨기던 마음',
      body: '많은 강아지는 아플 때도 보호자를 걱정해 움직임을 줄이거나 '
          '괜찮은 척한다고 해요. 전문가들은 이를 ‘사랑의 방어’라고 부릅니다.\n\n'
          '“괜찮아 보였는데…”라는 후회 대신, '
          '그동안 곁을 지켜준 당신의 시간을 기억해 주세요.',
      expertRole: '반려동물 행동 전문가',
    ),
    ComfortWisdom(
      id: 'rainbow_wait',
      category: ComfortWisdomCategory.rainbow,
      title: '무지개다리 너머에서도',
      body: '무지개다리는 한날한시의 위로일 뿐, 종교를 대신하지 않아요. '
          '그저 “어딘가에서 다시 만날 수 있을지도”라는 희망을 품게 해 주죠.\n\n'
          '아이는 당신을 기다리고, 그리워하고, '
          '함께했던 날들을 기억하고 있을 거예요.',
      expertRole: '펫로스 상담사',
    ),
    ComfortWisdom(
      id: 'rainbow_dream',
      category: ComfortWisdomCategory.rainbow,
      title: '꿈에서 만나도 괜찮아요',
      body: '이별 후 꿈속에서 아이를 만나는 것은 흔한 일이에요. '
          '상담사들은 이를 ‘아직 이어지는 연결’로 이해하곤 합니다.\n\n'
          '무섭거나 이상한 일이 아니에요. '
          '마음이 아이와 대화하고 싶어 하는 자연스러운 신호예요.',
      expertRole: '애도 전문 상담사',
    ),
    ComfortWisdom(
      id: 'healing_memory',
      category: ComfortWisdomCategory.healing,
      title: '기억은 사라지지 않아요',
      body: '치유는 잊는 것이 아니라, 기억과 함께 살아가는 법을 배우는 거예요. '
          '사진 한 장, 냄새 하나, 습관 하나가 언제든 아이를 불러올 수 있어요.\n\n'
          '그리움은 사랑이 아직 살아 있다는 증거입니다.',
      expertRole: '펫로스 상담사',
    ),
    ComfortWisdom(
      id: 'healing_siblings',
      category: ComfortWisdomCategory.healing,
      title: '남은 가족도 슬퍼해요',
      body: '집에 남은 반려동물도 슬픔을 느낄 수 있어요. '
          '식욕 변화, 울음, 당신 곁을 더 찾는 행동이 나타날 수 있습니다.\n\n'
          '서로에게 조금 더 다정해지는 것, '
          '그것도 함께 치유하는 방법이에요.',
      expertRole: '수의사',
    ),
    ComfortWisdom(
      id: 'healing_ritual',
      category: ComfortWisdomCategory.healing,
      title: '작은 의식이 마음을 붙잡아요',
      body: '전문가들은 편지 쓰기, 촛불 켜기, 산책길 걷기처럼 '
          '작은 의식이 상실의 혼란 속에서 마음을 정리하게 해 준다고 말해요.\n\n'
          '완벽할 필요 없어요. '
          '오늘 할 수 있는 작은 한 가지면 충분합니다.',
      expertRole: '펫로스 상담사',
    ),
    ComfortWisdom(
      id: 'healing_children',
      category: ComfortWisdomCategory.healing,
      title: '아이에게도 솔직해도 돼요',
      body: '가족 상담사들은 “죽음”을 숨기기보다, '
          '사랑했던 이야기를 나누는 것이 아이에게도 도움이 된다고 해요.\n\n'
          '슬퍼하는 모습을 보여 주는 것도 괜찮아요. '
          '감정을 배우는 소중한 시간이 될 수 있어요.',
      expertRole: '가족 상담사',
    ),
  ];

  static List<ComfortWisdom> byCategory(ComfortWisdomCategory? category) {
    if (category == null) return all;
    return all.where((w) => w.category == category).toList();
  }

  static List<ComfortWisdom> byPhase(ComfortPhase? phase) {
    if (phase == null) return all;
    final cats = phase.categories.toSet();
    return all.where((w) => cats.contains(w.category)).toList();
  }

  static ComfortWisdom? pickDaily({DateTime? date}) {
    if (all.isEmpty) return null;
    final day = (date ?? DateTime.now()).difference(DateTime(2020)).inDays;
    return all[day % all.length];
  }
}
