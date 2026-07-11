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
                title: '마음 기록',
                subtitle: '떠난 지 ${controller.daysSincePassing}일 · 흐름만 남겨요',
              ),
              const SizedBox(height: 10),
              SoftCard(
                color: const Color(0xFFF1F8E9),
                borderColor: const Color(0xFFC8E6C9),
                child: const Text(
                  '오늘은 체크인 안 해도 괜찮아요. 쉬어가는 날도 사랑의 일부예요.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: AppColors.inkSoft,
                  ),
                ),
              ),
              if (controller.isMemorialDay || controller.isBirthday) ...[
                const SizedBox(height: 12),
                SoftCard(
                  color: controller.isMemorialDay
                      ? const Color(0xFFE8EAF6)
                      : const Color(0xFFFFF3E0),
                  borderColor: controller.isMemorialDay
                      ? const Color(0xFFC5CAE9)
                      : AppColors.line,
                  child: Text(
                    controller.isMemorialDay
                        ? '오늘은 ${controller.petName}의 기일이에요. 다시 무거워져도 괜찮아요.'
                        : '오늘은 ${controller.petName}의 생일이에요. 그리움이 커져도 정상이에요.',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                      height: 1.4,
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
                          ? '오늘 마음을 남겨두었어요'
                          : '남기고 싶은 마음이 있으면 적어보세요',
                      style: const TextStyle(color: AppColors.inkSoft),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.tonal(
                      onPressed: controller.hasCheckedInToday
                          ? null
                          : () => showCheckInSheet(context, controller),
                      style: FilledButton.styleFrom(
                        foregroundColor: AppColors.leafDeep,
                        minimumSize: const Size(44, 44),
                      ),
                      child: Text(
                        controller.hasCheckedInToday ? '오늘 기록함' : '마음 남기기',
                      ),
                    ),
                    if (checkIns.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(
                        '${checkIns.first.mood.emoji} ${checkIns.first.mood.label}'
                        '${checkIns.first.note.isEmpty ? '' : ' — ${checkIns.first.note}'}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                          height: 1.35,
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
                    const SectionLabel('최근 7일 마음 흐름'),
                    const SizedBox(height: 4),
                    const Text(
                      '점수가 아니라, 그날그날의 결만 보여 줘요',
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                    const SizedBox(height: 12),
                    MoodChart(weekData: controller.checkInsLast7Days),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SoftCard(
                color: const Color(0xFFF3E5F5),
                borderColor: const Color(0xFFE1BEE7),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionLabel('재애도도 괜찮아요'),
                    SizedBox(height: 8),
                    Text(
                      '기일·계절·우연한 순간에 다시 울어도 실패가 아니에요. '
                      '돌아온 슬픔은 사랑이 아직 살아 있다는 신호예요.',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: AppColors.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SoftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionLabel('마음 기록'),
                    const SizedBox(height: 10),
                    if (checkIns.isEmpty)
                      const Text(
                        '아직 기록이 없어요. 없어도 괜찮아요.',
                        style: TextStyle(color: AppColors.muted),
                      )
                    else
                      ...checkIns.take(10).map((c) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(c.mood.emoji, style: const TextStyle(fontSize: 18)),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '${c.mood.label} · ${_fmt(c.createdAt)}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.ink,
                                            ),
                                          ),
                                        ),
                                        if (c.isReggrief)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF3E5F5),
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            child: const Text(
                                              '재애도',
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFF7B1FA2),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    if (c.note.isNotEmpty)
                                      Text(
                                        c.note,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.inkSoft,
                                          height: 1.35,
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
                    SectionLabel('함께 지나온 날 (${reached.length})'),
                    const SizedBox(height: 10),
                    if (reached.isEmpty)
                      const Text(
                        '기록이 쌓이면 여기에 남겨져요',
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
                    const SectionLabel('앞으로 만날 수 있는 순간'),
                    const SizedBox(height: 4),
                    const Text(
                      '목표처럼 채우지 않아도 돼요',
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                    const SizedBox(height: 10),
                    if (upcoming.isEmpty)
                      const Text('지금까지의 순간들을 함께 기억하고 있어요 🌈')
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
                    const SectionLabel('남겨둔 것들'),
                    const SizedBox(height: 8),
                    _StatRow('편지', '${controller.letters.length}통'),
                    _StatRow('추억', '${controller.memories.length}개'),
                    _StatRow('마음 기록', '${controller.checkIns.length}번'),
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
            done ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            color: done ? AppColors.coral : Colors.grey.shade300,
            size: 18,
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
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
