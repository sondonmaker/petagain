import 'dart:io';

import 'package:flutter/material.dart';

import '../services/pet_controller.dart';
import '../sheets/memory_add_sheet.dart';
import '../sheets/memory_detail_sheet.dart';
import '../widgets/page_chrome.dart';

class MemoriesScreen extends StatelessWidget {
  const MemoriesScreen({super.key, required this.controller});

  final PetController controller;

  String _formatDate(DateTime? dt) {
    if (dt == null) return '';
    return '${dt.year}.${dt.month.toString().padLeft(2, '0')}.'
        '${dt.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return MemorialPageScaffold(
      topColor: AppColors.leafSoft,
      bottomColor: AppColors.skyBottom,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showMemoryAddSheet(context, controller),
        icon: const Icon(Icons.add_rounded),
        label: const Text('추억 추가'),
        backgroundColor: AppColors.leaf,
        foregroundColor: Colors.white,
      ),
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final memories = [...controller.memories]
            ..sort((a, b) {
              final da = a.memoryDate ?? a.createdAt;
              final db = b.memoryDate ?? b.createdAt;
              return db.compareTo(da);
            });

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PageHeader(
                        title: '추억 아카이브',
                        subtitle:
                            '${controller.petName}와 함께한 ${controller.daysLivedTogether}일의 기록',
                      ),
                      if (controller.favoriteWalkSpot != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          '🌳 ${controller.favoriteWalkSpot}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.inkSoft,
                          ),
                        ),
                      ],
                      if (controller.memorialStory != null &&
                          controller.memorialStory!.trim().isNotEmpty) ...[
                        const SizedBox(height: 16),
                        SoftCard(
                          color: Colors.white.withValues(alpha: 0.92),
                          child: Text(
                            controller.memorialStory!,
                            style: const TextStyle(
                              fontStyle: FontStyle.italic,
                              height: 1.55,
                              color: AppColors.inkSoft,
                            ),
                          ),
                        ),
                      ],
                      if (controller.photoPath != null) ...[
                        const SizedBox(height: 16),
                        _SafeFileImage(
                          path: controller.photoPath!,
                          height: 180,
                          borderRadius: 18,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (memories.isEmpty)
                const SliverToBoxAdapter(
                  child: EmptyStateHint(
                    emoji: '📷',
                    message: '소중한 추억을 남겨보세요',
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) {
                        final m = memories[i];
                        return _TimelineMemoryCard(
                          title: m.title,
                          dateLabel: _formatDate(m.memoryDate),
                          content: m.content,
                          photoPath: m.photoPath,
                          isLast: i == memories.length - 1,
                          onTap: () => showMemoryDetailSheet(
                            context,
                            controller,
                            m,
                          ),
                        );
                      },
                      childCount: memories.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _TimelineMemoryCard extends StatelessWidget {
  const _TimelineMemoryCard({
    required this.title,
    required this.dateLabel,
    required this.content,
    required this.isLast,
    required this.onTap,
    this.photoPath,
  });

  final String title;
  final String dateLabel;
  final String content;
  final String? photoPath;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (!isLast)
          Positioned(
            left: 5,
            top: 14,
            bottom: 0,
            child: Container(width: 2, color: const Color(0xFFC8E6C9)),
          ),
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                width: 12,
                child: Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.leaf,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox(width: 12, height: 12),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: SoftCard(
                  onTap: onTap,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: AppColors.ink,
                        ),
                      ),
                      if (dateLabel.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          dateLabel,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                      if (content.trim().isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          content,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            height: 1.45,
                            color: AppColors.inkSoft,
                          ),
                        ),
                      ],
                      if (photoPath != null) ...[
                        const SizedBox(height: 10),
                        _SafeFileImage(
                          path: photoPath!,
                          height: 88,
                          borderRadius: 12,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SafeFileImage extends StatelessWidget {
  const _SafeFileImage({
    required this.path,
    required this.height,
    this.borderRadius = 12,
  });

  final String path;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final file = File(path);
    if (!file.existsSync()) return _placeholder();

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.file(
        file,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _placeholder(),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.leafSoft,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: const Center(
        child: Icon(Icons.photo_outlined, color: Color(0xFFA5D6A7), size: 32),
      ),
    );
  }
}
