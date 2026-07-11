import 'package:flutter/material.dart';

import '../models/messenger_corgi.dart';
import '../models/messenger_reply.dart';
import '../services/pet_controller.dart';
import 'page_chrome.dart';

/// 홈 — 꼬별이 가져온(도착한) 답장 카드
class MessengerInboxCard extends StatelessWidget {
  const MessengerInboxCard({
    super.key,
    required this.controller,
    required this.onOpen,
  });

  final PetController controller;
  final ValueChanged<MessengerReply> onOpen;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final unread = controller.unreadMessengerReplies;
        final pending = controller.pendingMessengerReplies;

        if (unread.isEmpty && pending.isEmpty) {
          return const SizedBox.shrink();
        }

        if (unread.isNotEmpty) {
          final reply = unread.first;
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Material(
              color: const Color(0xFFE8EAF6),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => onOpen(reply),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: const Text('✉️', style: TextStyle(fontSize: 18)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '오늘 ${MessengerCorgi.name}이 가져온 편지',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${controller.petName}의 마음이 도착했어요',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.inkSoft,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (unread.length > 1)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.coral,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${unread.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      else
                        const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        // 아직 오는 중
        final next = pending.first;
        final remain = next.deliverAt.difference(DateTime.now());
        final eta = remain.inDays >= 1
            ? '약 ${remain.inDays}일 뒤'
            : remain.inHours >= 1
                ? '약 ${remain.inHours}시간 뒤'
                : '곧';

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.line),
            ),
            child: Row(
              children: [
                const Text('🕊️', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${MessengerCorgi.name}이 편지를 전하는 중 · $eta 도착 예정',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.inkSoft,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
