/// 위로의 말 카테고리
enum ComfortWisdomCategory {
  departure,
  grief,
  guilt,
  bond,
  rainbow,
  healing,
}

extension ComfortWisdomCategoryX on ComfortWisdomCategory {
  String get label => switch (this) {
        ComfortWisdomCategory.departure => '떠날 때',
        ComfortWisdomCategory.grief => '슬픔',
        ComfortWisdomCategory.guilt => '죄책감',
        ComfortWisdomCategory.bond => '사랑과 유대',
        ComfortWisdomCategory.rainbow => '무지개다리',
        ComfortWisdomCategory.healing => '치유',
      };

  String get emoji => switch (this) {
        ComfortWisdomCategory.departure => '🕯️',
        ComfortWisdomCategory.grief => '💧',
        ComfortWisdomCategory.guilt => '🤍',
        ComfortWisdomCategory.bond => '💛',
        ComfortWisdomCategory.rainbow => '🌈',
        ComfortWisdomCategory.healing => '🌿',
      };
}

/// 전문가·상담사가 전해주는 위로의 말
class ComfortWisdom {
  const ComfortWisdom({
    required this.id,
    required this.category,
    required this.title,
    required this.body,
    required this.expertRole,
    this.expertName,
  });

  final String id;
  final ComfortWisdomCategory category;
  final String title;
  final String body;
  final String expertRole;
  final String? expertName;

  String get attribution =>
      expertName != null ? '$expertRole · $expertName' : expertRole;
}
