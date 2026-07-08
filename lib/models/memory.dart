class Memory {
  const Memory({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    this.memoryDate,
    this.photoPath,
  });

  final String id;
  final String title;
  final String content;
  final DateTime createdAt;
  final DateTime? memoryDate;
  final String? photoPath;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'createdAt': createdAt.toIso8601String(),
        'memoryDate': memoryDate?.toIso8601String(),
        'photoPath': photoPath,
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
      );
}
