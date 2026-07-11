import 'dart:io';

import 'package:flutter/material.dart';

import '../models/letter_category.dart';
import '../models/messenger_corgi.dart';
import '../models/pet_mood.dart';
import '../services/pet_controller.dart';
import 'page_chrome.dart';

class StatusBar extends StatelessWidget {
  const StatusBar({super.key, required this.controller});

  final PetController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final mood = controller.mood;
        final latestLetter =
            controller.letters.isEmpty ? null : controller.letters.first;

        return Container(
          margin: const EdgeInsets.fromLTRB(16, 12, 4, 0),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFFE0B2), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF5D4037).withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              if (controller.photoPath != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(controller.photoPath!),
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                  ),
                )
              else
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE0B2).withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Text('🌈', style: TextStyle(fontSize: 22)),
                  ),
                ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      controller.petName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF5D4037),
                      ),
                    ),
                    Text(
                      '함께 ${controller.daysLivedTogether}일 · 떠난 지 ${controller.daysSincePassing}일',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: Colors.brown.shade400),
                    ),
                    const SizedBox(height: 6),
                    if (controller.showMessengerGauges)
                      Row(
                        children: [
                          Expanded(
                            child: _MiniGauge(
                              icon: '📦',
                              label: '전달',
                              value: controller.hungerScore,
                              color: const Color(0xFFFF8A65),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _MiniGauge(
                              icon: '🤝',
                              label: '연결',
                              value: controller.affectionScore,
                              color: const Color(0xFFFFB74D),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(child: _MoodChip(mood: mood)),
                        ],
                      )
                    else
                      Text(
                        latestLetter == null
                            ? '${MessengerCorgi.name}이 마음을 전할 준비가 되어 있어요'
                            : '최근 편지 · ${latestLetter.category.label}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.inkSoft,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MoodChip extends StatelessWidget {
  const _MoodChip({required this.mood});
  final PetMood mood;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: mood.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '${mood.emoji} ${mood.label}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _MiniGauge extends StatelessWidget {
  const _MiniGauge({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });
  final String icon;
  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(icon, style: const TextStyle(fontSize: 11)),
        const SizedBox(width: 2),
        Text(
          label,
          style: TextStyle(fontSize: 9, color: Colors.brown.shade400),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: value / 100,
              minHeight: 6,
              backgroundColor: color.withValues(alpha: 0.2),
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
