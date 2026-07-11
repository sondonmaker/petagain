import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/comfort_wisdom_library.dart';
import '../models/comfort_wisdom.dart';
import '../services/pet_controller.dart';
import '../widgets/page_chrome.dart';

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

    return MemorialPageScaffold(
      topColor: const Color(0xFFEAF3EA),
      bottomColor: AppColors.skyBottom,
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
                      const PageHeader(
                        title: '위로의 말 모음집',
                        subtitle: '전문가들이 전해주는 따뜻한 말',
                      ),
                      if (daily != null) ...[
                        const SizedBox(height: 18),
                        SoftCard(
                          color: AppColors.leafSoft,
                          borderColor: const Color(0xFFA5D6A7),
                          onTap: () => _openDetail(context, daily, petName),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    daily.category.emoji,
                                    style: const TextStyle(fontSize: 18),
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    '오늘의 위로',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.leafDeep,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                daily.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                daily.body.split('\n').first,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  height: 1.45,
                                  color: AppColors.inkSoft,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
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
                          ...ComfortWisdomCategory.values.map(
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
                    ],
                  ),
                ),
              ),
              if (items.isEmpty)
                const SliverToBoxAdapter(
                  child: EmptyStateHint(
                    emoji: '🌿',
                    message: '해당 주제의 말이 없어요',
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final wisdom = items[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: SoftCard(
                            onTap: () => _openDetail(context, wisdom, petName),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      wisdom.category.emoji,
                                      style: const TextStyle(fontSize: 18),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        wisdom.title,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.ink,
                                        ),
                                      ),
                                    ),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      color: AppColors.muted,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  wisdom.body,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    height: 1.45,
                                    fontSize: 13,
                                    color: AppColors.inkSoft,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.creamDeep,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    wisdom.attribution,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.inkSoft,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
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
            color: AppColors.cream,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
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
                    color: Colors.brown.shade200,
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
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                        Text(
                          wisdom.title,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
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
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.65,
                  color: AppColors.inkSoft,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '— ${wisdom.attribution}',
                style: const TextStyle(
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                  color: AppColors.muted,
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
                        backgroundColor: AppColors.leaf,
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
