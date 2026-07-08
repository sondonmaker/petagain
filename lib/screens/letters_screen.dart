import 'package:flutter/material.dart';

import '../models/letter_category.dart';
import '../services/pet_controller.dart';
import '../sheets/letter_compose_sheet.dart';
import '../sheets/letter_detail_sheet.dart';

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
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFEDE7F6), Color(0xFFFFF8E1)],
          ),
        ),
        child: SafeArea(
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
                          const Text(
                            '무지개다리 편지',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF5D4037),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${widget.controller.petName}에게 마음을 전해요',
                            style: TextStyle(color: Colors.brown.shade500),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            children: [
                              FilterChip(
                                label: const Text('전체'),
                                selected: _filter == null,
                                onSelected: (_) => setState(() => _filter = null),
                              ),
                              ...LetterCategory.values.map((cat) => FilterChip(
                                    label: Text('${cat.emoji} ${cat.label}'),
                                    selected: _filter == cat,
                                    onSelected: (_) =>
                                        setState(() => _filter = _filter == cat ? null : cat),
                                  )),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 44,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: LetterCategory.values.map((cat) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ActionChip(
                                    avatar: Text(cat.emoji),
                                    label: Text('${cat.label} 쓰기'),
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
                    SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('✉️', style: TextStyle(fontSize: 48)),
                            const SizedBox(height: 12),
                            Text(
                              _filter == null ? '첫 편지를 써보세요' : '이 카테고리의 편지가 없어요',
                              style: TextStyle(color: Colors.brown.shade600),
                            ),
                            const SizedBox(height: 16),
                            FilledButton.icon(
                              onPressed: () => showLetterComposeSheet(
                                context,
                                widget.controller,
                                initialCategory: _filter,
                              ),
                              icon: const Icon(Icons.edit),
                              label: const Text('편지 쓰기'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.all(16),
                      sliver: SliverList.separated(
                        itemCount: letters.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final letter = letters[i];
                          return InkWell(
                            onTap: () => showLetterDetailSheet(
                              context,
                              widget.controller,
                              letter,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            child: _LetterCard(
                              category: letter.category,
                              content: letter.content,
                              date: _formatDate(letter.createdAt),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showLetterComposeSheet(
          context,
          widget.controller,
          initialCategory: _filter,
        ),
        icon: const Icon(Icons.edit),
        label: const Text('편지 쓰기'),
        backgroundColor: const Color(0xFFFF8A65),
      ),
    );
  }
}

class _LetterCard extends StatelessWidget {
  const _LetterCard({
    required this.category,
    required this.content,
    required this.date,
  });

  final LetterCategory category;
  final String content;
  final String date;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFE0B2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(category.emoji),
              const SizedBox(width: 6),
              Text(category.label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              const Spacer(),
              Text(date, style: TextStyle(fontSize: 11, color: Colors.brown.shade400)),
              Icon(Icons.chevron_right, size: 18, color: Colors.brown.shade300),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            content,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(height: 1.5, color: Colors.brown.shade800),
          ),
        ],
      ),
    );
  }
}
