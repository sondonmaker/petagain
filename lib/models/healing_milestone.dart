/// 치유 여정 마일스톤
class HealingMilestone {
  const HealingMilestone({
    required this.id,
    required this.title,
    required this.description,
    required this.dayThreshold,
    required this.icon,
  });

  final String id;
  final String title;
  final String description;
  final int dayThreshold;
  final String icon;

  static const List<HealingMilestone> all = [
    HealingMilestone(
      id: 'first_letter',
      title: '첫 편지',
      description: '무지개다리 너머에게 첫 마음을 전했어요',
      dayThreshold: 0,
      icon: '✉️',
    ),
    HealingMilestone(
      id: 'week_1',
      title: '첫 일주일',
      description: '힘든 첫 일주일을 견뎌냈어요',
      dayThreshold: 7,
      icon: '🌱',
    ),
    HealingMilestone(
      id: 'month_1',
      title: '한 달',
      description: '추억을 품으며 한 달을 지냈어요',
      dayThreshold: 30,
      icon: '🌿',
    ),
    HealingMilestone(
      id: 'day_49',
      title: '49일',
      description: '마음의 정리를 위한 시간이에요',
      dayThreshold: 49,
      icon: '🕯️',
    ),
    HealingMilestone(
      id: 'day_100',
      title: '100일',
      description: '사랑은 기억 속에 영원히 남아요',
      dayThreshold: 100,
      icon: '💛',
    ),
    HealingMilestone(
      id: 'year_1',
      title: '첫 번째 기일',
      description: '첫 번째 기일을 함께 맞이했어요',
      dayThreshold: 365,
      icon: '🌈',
    ),
  ];

  bool isReached(int daysSincePassing) => daysSincePassing >= dayThreshold;
}
