import 'dart:io';

import 'package:flutter/material.dart';

import '../services/pet_controller.dart';
import '../sheets/memory_add_sheet.dart';
import '../sheets/memory_detail_sheet.dart';

class MemoriesScreen extends StatelessWidget {
  const MemoriesScreen({super.key, required this.controller});

  final PetController controller;

  String _formatDate(DateTime? dt) {
    if (dt == null) return '';
    return '${dt.year}.${dt.month}.${dt.day}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE8F5E9), Color(0xFFFFF8E1)],
          ),
        ),
        child: SafeArea(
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
                    padding: const EdgeInsets.all(20),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '추억 아카이브',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF5D4037),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${controller.petName}와 함께한 ${controller.daysLivedTogether}일의 기록',
                            style: TextStyle(color: Colors.brown.shade500),
                          ),
                          if (controller.favoriteWalkSpot != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              '🌳 ${controller.favoriteWalkSpot}',
                              style: TextStyle(fontSize: 12, color: Colors.brown.shade600),
                            ),
                          ],
                          if (controller.memorialStory != null) ...[
                            const SizedBox(height: 16),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                controller.memorialStory!,
                                style: TextStyle(
                                  fontStyle: FontStyle.italic,
                                  height: 1.5,
                                  color: Colors.brown.shade700,
                                ),
                              ),
                            ),
                          ],
                          if (controller.photoPath != null) ...[
                            const SizedBox(height: 16),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.file(
                                File(controller.photoPath!),
                                height: 180,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (memories.isEmpty)
                    SliverFillRemaining(
                      child: Center(
                        child: Text(
                          '소중한 추억을 남겨보세요',
                          style: TextStyle(color: Colors.brown.shade600),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, i) {
                          final m = memories[i];
                          final isLast = i == memories.length - 1;
                          return IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SizedBox(
                                  width: 28,
                                  child: Column(
                                    children: [
                                      Container(
                                        width: 12,
                                        height: 12,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFF81C784),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      if (!isLast)
                                        Expanded(
                                          child: Container(
                                            width: 2,
                                            color: const Color(0xFFC8E6C9),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: InkWell(
                                      onTap: () => showMemoryDetailSheet(
                                        context,
                                        controller,
                                        m,
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                      child: Container(
                                        padding: const EdgeInsets.all(14),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              m.title,
                                              style: const TextStyle(fontWeight: FontWeight.bold),
                                            ),
                                            if (m.memoryDate != null)
                                              Text(
                                                _formatDate(m.memoryDate),
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.brown.shade400,
                                                ),
                                              ),
                                            const SizedBox(height: 6),
                                            Text(
                                              m.content,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            if (m.photoPath != null) ...[
                                              const SizedBox(height: 8),
                                              ClipRRect(
                                                borderRadius: BorderRadius.circular(8),
                                                child: Image.file(
                                                  File(m.photoPath!),
                                                  height: 80,
                                                  width: double.infinity,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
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
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showMemoryAddSheet(context, controller),
        icon: const Icon(Icons.add),
        label: const Text('추억 추가'),
        backgroundColor: const Color(0xFF81C784),
      ),
    );
  }
}
