import 'package:flutter/material.dart';

import '../services/pet_controller.dart';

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
          colors: isMemorial
              ? [const Color(0xFF5C6BC0), const Color(0xFF7986CB)]
              : [const Color(0xFFFFB74D), const Color(0xFFFFCC80)],
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Text(isMemorial ? '🕯️' : '🎂', style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 10),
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
                Text(
                  isMemorial ? '마음을 편지로 남겨보세요' : '추억을 떠올려보세요',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 11),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onWriteLetter,
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            child: Text(isMemorial ? '편지 쓰기' : '추억 보기'),
          ),
        ],
      ),
    );
  }
}
