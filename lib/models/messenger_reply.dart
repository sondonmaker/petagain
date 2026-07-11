import 'letter_category.dart';

/// 꼬별이 며칠 뒤 가져오는 답장 (지연 전달)
class MessengerReply {
  const MessengerReply({
    required this.id,
    required this.letterId,
    required this.message,
    required this.category,
    required this.scheduledAt,
    required this.deliverAt,
    this.deliveredAt,
    this.readAt,
  });

  final String id;
  final String letterId;
  final String message;
  final LetterCategory category;
  final DateTime scheduledAt;
  final DateTime deliverAt;
  final DateTime? deliveredAt;
  final DateTime? readAt;

  bool get isDelivered => deliveredAt != null;
  bool get isUnread => isDelivered && readAt == null;

  bool isDue([DateTime? now]) {
    final n = now ?? DateTime.now();
    return !isDelivered && !n.isBefore(deliverAt);
  }

  MessengerReply copyWith({
    DateTime? deliveredAt,
    DateTime? readAt,
  }) {
    return MessengerReply(
      id: id,
      letterId: letterId,
      message: message,
      category: category,
      scheduledAt: scheduledAt,
      deliverAt: deliverAt,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      readAt: readAt ?? this.readAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'letterId': letterId,
        'message': message,
        'category': category.name,
        'scheduledAt': scheduledAt.toIso8601String(),
        'deliverAt': deliverAt.toIso8601String(),
        'deliveredAt': deliveredAt?.toIso8601String(),
        'readAt': readAt?.toIso8601String(),
      };

  factory MessengerReply.fromJson(Map<String, dynamic> json) => MessengerReply(
        id: json['id'] as String,
        letterId: json['letterId'] as String? ?? '',
        message: json['message'] as String? ?? '',
        category: LetterCategory.values.asNameMap()[json['category'] as String?] ??
            LetterCategory.daily,
        scheduledAt: DateTime.parse(json['scheduledAt'] as String),
        deliverAt: DateTime.parse(json['deliverAt'] as String),
        deliveredAt: json['deliveredAt'] != null
            ? DateTime.parse(json['deliveredAt'] as String)
            : null,
        readAt: json['readAt'] != null
            ? DateTime.parse(json['readAt'] as String)
            : null,
      );
}
