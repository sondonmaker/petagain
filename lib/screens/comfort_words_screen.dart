import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/comfort_wisdom_library.dart';
import '../models/comfort_wisdom.dart';
import '../services/pet_controller.dart';

class ComfortWordsScreen extends StatefulWidget {
  const ComfortWordsScreen({super.key, required this.controller});

  final PetController controller;

  @override
  State<ComfortWordsScreen> createState() => _ComfortWordsScreenState();
}

class _ComfortWordsScreenState extends State<ComfortWordsScreen> {
  ComfortWisdomCategory? _filter;

  @override
  Widget build(BuildContext context) {
    final items = ComfortWisdomLibrary.byCategory(_filter);
    final daily = ComfortWisdomLibrary.pickDaily();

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
            listenable: widget.controller,
            builder: (context, _) {
              final petName = widget.controller.petName;
              return CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '위로의 말 모음집',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF5D4037),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '전문가들이 전해주는 따뜻한 말',
                            style: TextStyle(color: Colors.brown.shade500),
                          ),
                          if (daily != null) ...[
                            const SizedBox(height: 16),
                            _DailyWisdomCard(
                              wisdom: daily,
                              petName: petName,
                              onTap: () => _openDetail(context, daily, petName),
                            ),
                          ],
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              FilterChip(
                                label: const Text('전체'),
                                selected: _filter == null,
                                onSelected: (_) => setState(() => _filter = null),
                              ),
                              ...ComfortWisdomCategory.values.map(
                                (cat) => FilterChip(
                                  label: Text('${cat.emoji} ${cat.label}'),
                                  selected: _filter == cat,
                                  onSelected: (_) => setState(
                                    () => _filter = _filter == cat ? null : cat,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (items.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: Text('해당 주제의 말이 없어요')),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final wisdom = items[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _WisdomCard(
                                wisdom: wisdom,
                                onTap: () => _openDetail(context, wisdom, petName),
                              ),
                            );
                          },
                          childCount: items.length,
                        ),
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

  void _openDetail(BuildContext context, ComfortWisdom wisdom, String petName) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _WisdomDetailSheet(
        wisdom: wisdom,
        petName: petName,
      ),
    );
  }
}

class _DailyWisdomCard extends StatelessWidget {
  const _DailyWisdomCard({
    required this.wisdom,
    required this.petName,
    required this.onTap,
  });

  final ComfortWisdom wisdom;
  final String petName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFC8E6C9),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(wisdom.category.emoji, style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: 8),
                  const Text(
                    '오늘의 위로',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF33691E),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                wisdom.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF5D4037),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                wisdom.body.split('\n').first,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  height: 1.45,
                  color: Colors.brown.shade700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WisdomCard extends StatelessWidget {
  const _WisdomCard({required this.wisdom, required this.onTap});

  final ComfortWisdom wisdom;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(wisdom.category.emoji, style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      wisdom.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF5D4037),
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right, color: Colors.brown.shade300),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                wisdom.body,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  height: 1.45,
                  fontSize: 13,
                  color: Colors.brown.shade600,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E5F5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  wisdom.attribution,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.purple.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WisdomDetailSheet extends StatelessWidget {
  const _WisdomDetailSheet({
    required this.wisdom,
    required this.petName,
  });

  final ComfortWisdom wisdom;
  final String petName;

  String get _personalizedBody {
    final name = petName.isEmpty ? '우리 아이' : petName;
    return wisdom.body.replaceAll('아이', name);
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFFFFFBF5),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Text(wisdom.category.emoji, style: const TextStyle(fontSize: 28)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          wisdom.category.label,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.brown.shade500,
                          ),
                        ),
                        Text(
                          wisdom.title,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF5D4037),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                _personalizedBody,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.65,
                  color: Colors.brown.shade800,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '— ${wisdom.attribution}',
                style: TextStyle(
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                  color: Colors.brown.shade500,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: _personalizedBody));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('위로의 말이 복사됐어요')),
                        );
                      },
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: const Text('복사'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.pop(context),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF81C784),
                      ),
                      child: const Text('마음에 담기'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
