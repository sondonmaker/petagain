import 'dart:io';

import 'package:flutter/material.dart';

import '../models/memory.dart';
import '../services/pet_controller.dart';
import '../sheets/memory_add_sheet.dart';
import '../sheets/memory_detail_sheet.dart';
import '../widgets/page_chrome.dart';

class MemoriesScreen extends StatefulWidget {
  const MemoriesScreen({super.key, required this.controller});

  final PetController controller;

  @override
  State<MemoriesScreen> createState() => _MemoriesScreenState();
}

class _MemoriesScreenState extends State<MemoriesScreen> {
  MemoryTheme? _themeFilter;

  String _formatDate(DateTime? dt) {
    if (dt == null) return '';
    return '${dt.year}.${dt.month.toString().padLeft(2, '0')}.'
        '${dt.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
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
          final filtered = _themeFilter == null
              ? memories
              : memories.where((m) => m.theme == _themeFilter).toList();

          return CustomScrollView(
            slivers: [
              // Sticky-ish header via pinned isn't needed; keep filters near top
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
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          SoftFilterChip(
                            label: '전체',
                            selected: _themeFilter == null,
                            onSelected: (_) =>
                                setState(() => _themeFilter = null),
                          ),
                          ...MemoryTheme.values.map(
                            (t) => SoftFilterChip(
                              label: t.label,
                              selected: _themeFilter == t,
                              onSelected: (_) => setState(
                                () => _themeFilter =
                                    _themeFilter == t ? null : t,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (controller.favoriteWalkSpot != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          '🌳 ${controller.favoriteWalkSpot}',
                          style: AppTextStyles.caption,
                        ),
                      ],
                      if (controller.memorialStory != null &&
                          controller.memorialStory!.trim().isNotEmpty) ...[
                        const SizedBox(height: 16),
                        SoftCard(
                          color: Colors.white.withValues(alpha: 0.92),
                          child: Text(
                            controller.memorialStory!,
                            style: AppTextStyles.bodyItalic,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (filtered.isEmpty)
                SliverToBoxAdapter(
                  child: EmptyStateHint(
                    emoji: '📷',
                    message: _themeFilter == null
                        ? '소중한 추억을 남겨보세요. 천천히요.'
                        : '이 테마의 추억이 아직 없어요',
                    action: FilledButton.icon(
                      onPressed: () => showMemoryAddSheet(context, controller),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.leaf,
                        minimumSize: const Size(44, 44),
                      ),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('추억 추가'),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) {
                        final m = filtered[i];
                        return _TimelineMemoryCard(
                          title: m.title,
                          dateLabel: _formatDate(m.memoryDate),
                          content: m.content,
                          photoPath: m.photoPath,
                          senses: m.senses,
                          theme: m.theme,
                          isLast: i == filtered.length - 1,
                          onTap: () => showMemoryDetailSheet(
                            context,
                            controller,
                            m,
                          ),
                        );
                      },
                      childCount: filtered.length,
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
    required this.theme,
    this.photoPath,
    this.senses = const [],
  });

  final String title;
  final String dateLabel;
  final String content;
  final String? photoPath;
  final List<MemorySense> senses;
  final MemoryTheme theme;
  final bool isLast;
  final VoidCallback onTap;

  Color get _markerColor => switch (theme) {
        MemoryTheme.memorial => const Color(0xFF7E57C2),
        MemoryTheme.lastDay => const Color(0xFF5C6BC0),
        MemoryTheme.firstMeeting => AppColors.amber,
        MemoryTheme.general => AppColors.leaf,
      };

  Color get _lineColor => switch (theme) {
        MemoryTheme.memorial => const Color(0xFFD1C4E9),
        MemoryTheme.lastDay => const Color(0xFFC5CAE9),
        MemoryTheme.firstMeeting => const Color(0xFFFFE0B2),
        MemoryTheme.general => const Color(0xFFC8E6C9),
      };

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (!isLast)
          Positioned(
            left: 7,
            top: 18,
            bottom: 0,
            child: Container(width: 2.5, color: _lineColor),
          ),
        Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: _markerColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: _markerColor.withValues(alpha: 0.35),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SoftCard(
                  onTap: onTap,
                  padding: const EdgeInsets.all(14),
                  borderColor: theme == MemoryTheme.memorial
                      ? const Color(0xFFD1C4E9)
                      : AppColors.line,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(title, style: AppTextStyles.cardTitle),
                          ),
                          if (theme != MemoryTheme.general)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: _markerColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                theme.label,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: _markerColor,
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (dateLabel.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(dateLabel, style: AppTextStyles.caption),
                      ],
                      if (senses.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          children: senses
                              .map(
                                (s) => Text(
                                  '${s.emoji} ${s.label}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.inkSoft,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                      if (content.trim().isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          content,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.body,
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
