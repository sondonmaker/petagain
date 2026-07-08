import 'letter_category.dart';

class Letter {
  const Letter({
    required this.id,
    required this.content,
    required this.createdAt,
    this.category = LetterCategory.daily,
  });

  final String id;
  final String content;
  final DateTime createdAt;
  final LetterCategory category;

  Map<String, dynamic> toJson() => {
        'id': id,
        'content': content,
        'createdAt': createdAt.toIso8601String(),
        'category': category.name,
      };

  factory Letter.fromJson(Map<String, dynamic> json) => Letter(
        id: json['id'] as String,
        content: json['content'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        category: LetterCategory.values.asNameMap()[json['category'] as String?] ??
            LetterCategory.daily,
      );
}
