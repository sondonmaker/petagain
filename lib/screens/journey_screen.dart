import 'package:flutter/material.dart';

import '../models/check_in.dart';
import '../models/healing_milestone.dart';
import '../services/pet_controller.dart';
import '../sheets/check_in_sheet.dart';
import '../widgets/mood_chart.dart';
import '../widgets/page_chrome.dart';

class JourneyScreen extends StatelessWidget {
  const JourneyScreen({super.key, required this.controller});

  final PetController controller;

  static String _fmt(DateTime dt) =>
      '${dt.month}/${dt.day} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return MemorialPageScaffold(
      topColor: const Color(0xFFFFF0E0),
      bottomColor: const Color(0xFFEAF4F0),
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final reached = controller.reachedMilestones;
          final upcoming = controller.upcomingMilestones;
          final checkIns = controller.checkIns;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: [
              PageHeader(
                title: '치유 여정',
                subtitle: '떠난 지 ${controller.daysSincePassing}일째',
              ),
              if (controller.isMemorialDay || controller.isBirthday) ...[
                const SizedBox(height: 14),
                SoftCard(
                  color: controller.isMemorialDay
                      ? const Color(0xFFE8EAF6)
                      : const Color(0xFFFFF3E0),
                  borderColor: controller.isMemorialDay
                      ? const Color(0xFFC5CAE9)
                      : AppColors.line,
                  child: Text(
                    controller.isMemorialDay
                        ? '오늘은 ${controller.petName}의 기일이에요 🕯️'
                        : '오늘은 ${controller.petName}의 생일이에요 🎂',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              SoftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionLabel('오늘의 마음'),
                    const SizedBox(height: 10),
                    Text(
                      controller.hasCheckedInToday
                          ? '오늘 체크인을 완료했어요'
                          : '오늘 기분은 어떤가요?',
                      style: const TextStyle(color: AppColors.inkSoft),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.tonal(
                      onPressed: controller.hasCheckedInToday
                          ? null
                          : () => showCheckInSheet(context, controller),
                      style: FilledButton.styleFrom(
                        foregroundColor: AppColors.leafDeep,
                      ),
                      child: Text(
                        controller.hasCheckedInToday ? '완료됨' : '감정 체크인',
                      ),
                    ),
                    if (checkIns.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(
                        '최근: ${checkIns.first.mood.emoji} ${checkIns.first.mood.label}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      if (checkIns.first.note.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            checkIns.first.note,
                            style: const TextStyle(color: AppColors.inkSoft),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SoftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionLabel('최근 7일 감정'),
                    const SizedBox(height: 12),
                    MoodChart(weekData: controller.checkInsLast7Days),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SoftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionLabel('체크인 기록'),
                    const SizedBox(height: 10),
                    if (checkIns.isEmpty)
                      const Text(
                        '아직 체크인이 없어요',
                        style: TextStyle(color: AppColors.muted),
                      )
                    else
                      ...checkIns.take(10).map((c) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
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
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                    if (c.note.isNotEmpty)
                                      Text(
                                        c.note,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.inkSoft,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SoftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionLabel('지나온 여정 (${reached.length})'),
                    const SizedBox(height: 10),
                    if (reached.isEmpty)
                      const Text(
                        '여정이 시작되면 여기에 표시돼요',
                        style: TextStyle(color: AppColors.muted),
                      )
                    else
                      ...reached.reversed.map(
                        (m) => _MilestoneTile(milestone: m, done: true),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SoftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionLabel('앞으로의 여정'),
                    const SizedBox(height: 10),
                    if (upcoming.isEmpty)
                      const Text('모든 여정을 함께했어요 🌈')
                    else
                      ...upcoming.map(
                        (m) => _MilestoneTile(milestone: m, done: false),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SoftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionLabel('기록 요약'),
                    const SizedBox(height: 8),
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
          Text(
            milestone.icon,
            style: TextStyle(fontSize: 22, color: done ? null : Colors.grey),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  milestone.title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: done ? AppColors.ink : Colors.grey,
                  ),
                ),
                Text(
                  milestone.description,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
          Icon(
            done ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
            color: done ? AppColors.leaf : Colors.grey.shade300,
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
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Text(label, style: const TextStyle(color: AppColors.inkSoft)),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
