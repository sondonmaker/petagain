/// 오늘의 감정 체크인
enum CheckInMood {
  veryHard,
  hard,
  okay,
  calm,
  grateful,
}

extension CheckInMoodX on CheckInMood {
  String get label {
    switch (this) {
      case CheckInMood.veryHard:
        return '많이 힘들어요';
      case CheckInMood.hard:
        return '조금 힘들어요';
      case CheckInMood.okay:
        return '그럭저럭이에요';
      case CheckInMood.calm:
        return '차분해요';
      case CheckInMood.grateful:
        return '감사해요';
    }
  }

  String get emoji {
    switch (this) {
      case CheckInMood.veryHard:
        return '😢';
      case CheckInMood.hard:
        return '🥺';
      case CheckInMood.okay:
        return '😐';
      case CheckInMood.calm:
        return '🙂';
      case CheckInMood.grateful:
        return '🌿';
    }
  }
}

class CheckIn {
  const CheckIn({
    required this.id,
    required this.mood,
    required this.note,
    required this.createdAt,
    this.isReggrief = false,
  });

  final String id;
  final CheckInMood mood;
  final String note;
  final DateTime createdAt;

  /// 재애도 — 다시 무거워진 날 (실패가 아님)
  final bool isReggrief;

  Map<String, dynamic> toJson() => {
        'id': id,
        'mood': mood.name,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
        'isReggrief': isReggrief,
      };

  factory CheckIn.fromJson(Map<String, dynamic> json) => CheckIn(
        id: json['id'] as String,
        mood: CheckInMood.values.asNameMap()[json['mood'] as String?] ??
            CheckInMood.okay,
        note: json['note'] as String? ?? '',
        createdAt: DateTime.parse(json['createdAt'] as String),
        isReggrief: json['isReggrief'] as bool? ?? false,
      );
}
