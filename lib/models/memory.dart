/// 추억에 붙이는 감각 태그 (v2 개인화)
enum MemorySense {
  scent,
  sound,
  touch,
  sight,
}

extension MemorySenseX on MemorySense {
  String get label => switch (this) {
        MemorySense.scent => '냄새',
        MemorySense.sound => '소리',
        MemorySense.touch => '촉감',
        MemorySense.sight => '모습',
      };

  String get emoji => switch (this) {
        MemorySense.scent => '👃',
        MemorySense.sound => '👂',
        MemorySense.touch => '🤚',
        MemorySense.sight => '👀',
      };
}

/// 추억 필터용 테마
enum MemoryTheme {
  general,
  firstMeeting,
  lastDay,
  memorial,
}

extension MemoryThemeX on MemoryTheme {
  String get label => switch (this) {
        MemoryTheme.general => '일상',
        MemoryTheme.firstMeeting => '첫 만남',
        MemoryTheme.lastDay => '마지막 날',
        MemoryTheme.memorial => '기일·기념',
      };
}

class Memory {
  const Memory({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    this.memoryDate,
    this.photoPath,
    this.senses = const [],
    this.theme = MemoryTheme.general,
  });

  final String id;
  final String title;
  final String content;
  final DateTime createdAt;
  final DateTime? memoryDate;
  final String? photoPath;
  final List<MemorySense> senses;
  final MemoryTheme theme;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'createdAt': createdAt.toIso8601String(),
        'memoryDate': memoryDate?.toIso8601String(),
        'photoPath': photoPath,
        'senses': senses.map((s) => s.name).toList(),
        'theme': theme.name,
      };

  factory Memory.fromJson(Map<String, dynamic> json) => Memory(
        id: json['id'] as String,
        title: json['title'] as String,
        content: json['content'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        memoryDate: json['memoryDate'] != null
            ? DateTime.parse(json['memoryDate'] as String)
            : null,
        photoPath: json['photoPath'] as String?,
        senses: (json['senses'] as List<dynamic>? ?? [])
            .map((e) => MemorySense.values.asNameMap()[e as String])
            .whereType<MemorySense>()
            .toList(),
        theme: MemoryTheme.values.asNameMap()[json['theme'] as String?] ??
            MemoryTheme.general,
      );
}
