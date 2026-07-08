import 'package:flutter/material.dart';

import '../models/check_in.dart';
import '../models/healing_milestone.dart';
import '../services/pet_controller.dart';
import '../sheets/check_in_sheet.dart';
import '../widgets/mood_chart.dart';

class JourneyScreen extends StatelessWidget {
  const JourneyScreen({super.key, required this.controller});

  final PetController controller;

  static String _fmt(DateTime dt) =>
      '${dt.month}/${dt.day} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFF3E0), Color(0xFFE3F2FD)],
          ),
        ),
        child: SafeArea(
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final reached = controller.reachedMilestones;
              final upcoming = controller.upcomingMilestones;
              final checkIns = controller.checkIns;

              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text(
                    '치유 여정',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF5D4037),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '떠난 지 ${controller.daysSincePassing}일째',
                    style: TextStyle(color: Colors.brown.shade500),
                  ),
                  if (controller.isMemorialDay || controller.isBirthday) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE0B2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        controller.isMemorialDay
                            ? '오늘은 ${controller.petName}의 기일이에요 🕯️'
                            : '오늘은 ${controller.petName}의 생일이에요 🎂',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  _SectionCard(
                    title: '오늘의 마음',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          controller.hasCheckedInToday
                              ? '오늘 체크인을 완료했어요'
                              : '오늘 기분은 어떤가요?',
                          style: TextStyle(color: Colors.brown.shade600),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.tonal(
                          onPressed: controller.hasCheckedInToday
                              ? null
                              : () => showCheckInSheet(context, controller),
                          child: Text(
                            controller.hasCheckedInToday ? '완료됨' : '감정 체크인',
                          ),
                        ),
                        if (checkIns.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Text(
                            '최근: ${checkIns.first.mood.emoji} ${checkIns.first.mood.label}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          if (checkIns.first.note.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                checkIns.first.note,
                                style: TextStyle(color: Colors.brown.shade600),
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _SectionCard(
                    title: '최근 7일 감정',
                    child: MoodChart(weekData: controller.checkInsLast7Days),
                  ),
                  const SizedBox(height: 16),
                  _SectionCard(
                    title: '체크인 기록',
                    child: checkIns.isEmpty
                        ? Text('아직 체크인이 없어요', style: TextStyle(color: Colors.brown.shade500))
                        : Column(
                            children: checkIns.take(10).map((c) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(c.mood.emoji, style: const TextStyle(fontSize: 18)),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${c.mood.label} · ${_fmt(c.createdAt)}',
                                            style: const TextStyle(fontWeight: FontWeight.w600),
                                          ),
                                          if (c.note.isNotEmpty)
                                            Text(
                                              c.note,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.brown.shade600,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                  ),
                  const SizedBox(height: 16),
                  _SectionCard(
                    title: '지나온 여정 (${reached.length})',
                    child: reached.isEmpty
                        ? Text('여정이 시작되면 여기에 표시돼요', style: TextStyle(color: Colors.brown.shade500))
                        : Column(
                            children: reached.reversed.map((m) => _MilestoneTile(milestone: m, done: true)).toList(),
                          ),
                  ),
                  const SizedBox(height: 16),
                  _SectionCard(
                    title: '앞으로의 여정',
                    child: upcoming.isEmpty
                        ? const Text('모든 여정을 함께했어요 🌈')
                        : Column(
                            children: upcoming.map((m) => _MilestoneTile(milestone: m, done: false)).toList(),
                          ),
                  ),
                  const SizedBox(height: 16),
                  _SectionCard(
                    title: '기록 요약',
                    child: Column(
                      children: [
                        _StatRow('편지', '${controller.letters.length}통'),
                        _StatRow('추억', '${controller.memories.length}개'),
                        _StatRow('체크인', '${controller.checkIns.length}회'),
                        _StatRow('함께한 날', '${controller.daysLivedTogether}일'),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFE0B2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _MilestoneTile extends StatelessWidget {
  const _MilestoneTile({required this.milestone, required this.done});
  final HealingMilestone milestone;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Text(milestone.icon, style: TextStyle(fontSize: 22, color: done ? null : Colors.grey)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  milestone.title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: done ? Colors.brown.shade800 : Colors.grey,
                  ),
                ),
                Text(
                  milestone.description,
                  style: TextStyle(fontSize: 12, color: Colors.brown.shade500),
                ),
              ],
            ),
          ),
          Icon(
            done ? Icons.check_circle : Icons.radio_button_unchecked,
            color: done ? const Color(0xFF81C784) : Colors.grey.shade300,
            size: 20,
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label, style: TextStyle(color: Colors.brown.shade600)),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
