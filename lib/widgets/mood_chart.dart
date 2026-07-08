import 'package:flutter/material.dart';

import '../models/check_in.dart';

class MoodChart extends StatelessWidget {
  const MoodChart({super.key, required this.weekData});

  final List<CheckIn?> weekData;

  static const _colors = [
    Color(0xFFEF5350),
    Color(0xFFFF8A65),
    Color(0xFFFFB74D),
    Color(0xFF81C784),
    Color(0xFF66BB6A),
  ];

  @override
  Widget build(BuildContext context) {
    const labels = ['월', '화', '수', '목', '금', '토', '일'];
    final today = DateTime.now().weekday;

    return SizedBox(
      height: 100,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(7, (i) {
          final checkIn = weekData[i];
          final height = checkIn == null ? 12.0 : 24.0 + checkIn.mood.index * 12.0;
          final dayIndex = (today - 7 + i) % 7;
          final label = labels[dayIndex == 0 ? 6 : dayIndex - 1];

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (checkIn != null)
                    Text(checkIn.mood.emoji, style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: 4),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: height,
                    decoration: BoxDecoration(
                      color: checkIn == null
                          ? Colors.grey.shade200
                          : _colors[checkIn.mood.index],
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(label, style: TextStyle(fontSize: 10, color: Colors.brown.shade400)),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
