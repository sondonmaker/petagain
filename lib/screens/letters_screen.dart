import 'package:flutter/material.dart';

import '../models/letter_category.dart';
import '../services/pet_controller.dart';
import '../sheets/letter_compose_sheet.dart';
import '../sheets/letter_detail_sheet.dart';
import '../widgets/page_chrome.dart';

class LettersScreen extends StatefulWidget {
  const LettersScreen({super.key, required this.controller});

  final PetController controller;

  @override
  State<LettersScreen> createState() => _LettersScreenState();
}

class _LettersScreenState extends State<LettersScreen> {
  LetterCategory? _filter;

  String _formatDate(DateTime dt) =>
      '${dt.year}.${dt.month.toString().padLeft(2, '0')}.${dt.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return MemorialPageScaffold(
      topColor: const Color(0xFFF3EDE4),
      bottomColor: AppColors.skyBottom,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showLetterComposeSheet(
          context,
          widget.controller,
          initialCategory: _filter,
        ),
        icon: const Icon(Icons.edit_rounded),
        label: const Text('편지 쓰기'),
        backgroundColor: AppColors.coral,
        foregroundColor: Colors.white,
      ),
      child: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final letters = widget.controller.lettersByCategory(_filter);
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PageHeader(
                        title: '무지개다리 편지',
                        subtitle: '${widget.controller.petName}에게 마음을 전해요',
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          SoftFilterChip(
                            label: '전체',
                            selected: _filter == null,
                            onSelected: (_) => setState(() => _filter = null),
                          ),
                          ...LetterCategory.values.map(
                            (cat) => SoftFilterChip(
                              label: '${cat.emoji} ${cat.label}',
                              selected: _filter == cat,
                              onSelected: (_) => setState(
                                () => _filter = _filter == cat ? null : cat,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_filter != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          '이 감정으로 편지를 써보세요 · ${_filter!.label}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.inkSoft,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      SoftCard(
                        color: const Color(0xFFE8EAF6),
                        borderColor: const Color(0xFFC5CAE9),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Text(
                          '꼬별이 편지를 전하고, 며칠 뒤 답장을 가져올 수도 있어요.',
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.35,
                            color: Colors.indigo.shade800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 40,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: LetterCategory.values.map((cat) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ActionChip(
                                avatar: Text(cat.emoji, style: const TextStyle(fontSize: 14)),
                                label: Text('${cat.label} 쓰기'),
                                backgroundColor: Colors.white.withValues(alpha: 0.85),
                                side: const BorderSide(color: AppColors.line),
                                onPressed: () => showLetterComposeSheet(
                                  context,
                                  widget.controller,
                                  initialCategory: cat,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (letters.isEmpty)
                SliverToBoxAdapter(
                  child: EmptyStateHint(
                    emoji: '✉️',
                    message: _filter == null
                        ? '첫 편지를 써보세요'
                        : '이 카테고리의 편지가 없어요',
                    action: FilledButton.icon(
                      onPressed: () => showLetterComposeSheet(
                        context,
                        widget.controller,
                        initialCategory: _filter,
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.coral,
                      ),
                      icon: const Icon(Icons.edit, size: 18),
                      label: const Text('편지 쓰기'),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                  sliver: SliverList.separated(
                    itemCount: letters.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final letter = letters[i];
                      return SoftCard(
                        onTap: () => showLetterDetailSheet(
                          context,
                          widget.controller,
                          letter,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(letter.category.emoji),
                                const SizedBox(width: 6),
                                Text(
                                  letter.category.label,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                    color: AppColors.ink,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  _formatDate(letter.createdAt),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.muted,
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  size: 18,
                                  color: AppColors.muted,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              letter.content,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                height: 1.5,
                                color: AppColors.inkSoft,
                                fontSize: 14,
                              ),
                            ),
                            if (widget.controller
                                    .pendingReplyForLetter(letter.id) !=
                                null) ...[
                              const SizedBox(height: 8),
                              Text(
                                '🕊️ 꼬별이 전하는 중 · 답장 기다리는 중',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.indigo.shade400,
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
