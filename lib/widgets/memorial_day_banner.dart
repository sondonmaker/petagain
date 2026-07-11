import 'package:flutter/material.dart';

import '../services/pet_controller.dart';
import 'page_chrome.dart';

class MemorialDayBanner extends StatelessWidget {
  const MemorialDayBanner({
    super.key,
    required this.controller,
    required this.onWriteLetter,
  });

  final PetController controller;
  final VoidCallback onWriteLetter;

  @override
  Widget build(BuildContext context) {
    if (!controller.isMemorialDay && !controller.isBirthday) {
      return const SizedBox.shrink();
    }

    final isMemorial = controller.isMemorialDay;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isMemorial
              ? const [Color(0xFF5C6BC0), Color(0xFF9FA8DA)]
              : const [Color(0xFFFFB74D), Color(0xFFFFE082)],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: (isMemorial ? const Color(0xFF5C6BC0) : AppColors.amber)
                .withValues(alpha: 0.28),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
              isMemorial ? '🕯️' : '🎂',
              style: const TextStyle(fontSize: 20),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isMemorial
                      ? '오늘은 ${controller.petName}의 기일이에요'
                      : '오늘은 ${controller.petName}의 생일이에요',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isMemorial ? '마음을 편지로 남겨보세요' : '추억을 떠올려보세요',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onWriteLetter,
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.white.withValues(alpha: 0.18),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(isMemorial ? '편지 쓰기' : '추억 보기'),
          ),
        ],
      ),
    );
  }
}
