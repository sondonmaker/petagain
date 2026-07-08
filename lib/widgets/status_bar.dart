import 'dart:io';

import 'package:flutter/material.dart';

import '../models/messenger_corgi.dart';
import '../models/pet_mood.dart';
import '../services/pet_controller.dart';

class StatusBar extends StatelessWidget {
  const StatusBar({super.key, required this.controller});

  final PetController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final mood = controller.mood;
        return Container(
          margin: const EdgeInsets.fromLTRB(16, 12, 4, 0),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFFFE0B2), width: 1.5),
          ),
          child: Row(
            children: [
              if (controller.photoPath != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(controller.photoPath!),
                    width: 52,
                    height: 52,
                    fit: BoxFit.cover,
                  ),
                )
              else
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE0B2).withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(child: Text('🌈', style: TextStyle(fontSize: 24))),
                ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      controller.petName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF5D4037),
                      ),
                    ),
                    Text(
                      '함께 ${controller.daysLivedTogether}일 · 떠난 지 ${controller.daysSincePassing}일',
                      style: TextStyle(fontSize: 11, color: Colors.brown.shade400),
                    ),
                    Text(
                      '${MessengerCorgi.name} · ${MessengerCorgi.roleTitle}',
                      style: TextStyle(fontSize: 10, color: Colors.brown.shade300),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _MiniGauge(
                          icon: '📦',
                          label: '전달',
                          value: controller.hungerScore,
                          color: const Color(0xFFFF8A65),
                        ),
                        const SizedBox(width: 8),
                        _MiniGauge(
                          icon: '🤝',
                          label: '연결',
                          value: controller.affectionScore,
                          color: const Color(0xFFFFB74D),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: mood.color.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text('${mood.emoji} ${mood.label}',
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
                        ),
                      ],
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
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(icon, style: const TextStyle(fontSize: 12)),
        const SizedBox(width: 2),
        Text(
          label,
          style: TextStyle(fontSize: 9, color: Colors.brown.shade400),
        ),
        const SizedBox(width: 4),
        SizedBox(
          width: 40,
          child: LinearProgressIndicator(
            value: value / 100,
            minHeight: 6,
            backgroundColor: color.withValues(alpha: 0.2),
            color: color,
          ),
        ),
      ],
    );
  }
}
