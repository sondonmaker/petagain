import 'dart:io';

import 'package:flutter/material.dart';

import '../models/memory.dart';
import '../services/pet_controller.dart';
import '../sheets/memory_detail_sheet.dart';
import 'page_chrome.dart';

/// 홈 상단 — 최근 추억 / 대표 사진 미리보기
class RecentMemoryPreview extends StatelessWidget {
  const RecentMemoryPreview({super.key, required this.controller});

  final PetController controller;

  @override
  Widget build(BuildContext context) {
    final memories = controller.memories;
    final latest = memories.isEmpty ? null : memories.first;
    final photo = latest?.photoPath ?? controller.photoPath;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Material(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: latest == null
              ? null
              : () => showMemoryDetailSheet(context, controller, latest),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 56,
                    height: 56,
                    child: photo != null && File(photo).existsSync()
                        ? Image.file(File(photo), fit: BoxFit.cover)
                        : Container(
                            color: AppColors.leafSoft,
                            alignment: Alignment.center,
                            child: const Text('📷', style: TextStyle(fontSize: 22)),
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        latest == null
                            ? '${controller.petName}의 추억'
                            : '${controller.petName}의 최근 추억',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        latest?.title ?? '아직 추억이 없어요. 천천히 남겨도 괜찮아요.',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      if (latest != null && latest.senses.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          latest.senses.map((s) => s.emoji).join(' '),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
