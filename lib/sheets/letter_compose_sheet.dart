import 'package:flutter/material.dart';

import '../models/letter_category.dart';
import '../models/messenger_corgi.dart';
import '../services/pet_controller.dart';

Future<void> showLetterComposeSheet(
  BuildContext context,
  PetController controller, {
  LetterCategory? initialCategory,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _LetterComposeSheet(
      controller: controller,
      initialCategory: initialCategory ?? LetterCategory.daily,
    ),
  );
}

class _LetterComposeSheet extends StatefulWidget {
  const _LetterComposeSheet({
    required this.controller,
    required this.initialCategory,
  });

  final PetController controller;
  final LetterCategory initialCategory;

  @override
  State<_LetterComposeSheet> createState() => _LetterComposeSheetState();
}

class _LetterComposeSheetState extends State<_LetterComposeSheet> {
  final _textController = TextEditingController();
  late LetterCategory _category;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  List<String> get _personalPrompts {
    final name = widget.controller.petName;
    final snack = widget.controller.favoriteSnack;
    final walk = widget.controller.favoriteWalkSpot;
    final story = widget.controller.memorialStory;
    final extras = <String>[];
    if (snack != null && snack.isNotEmpty) {
      extras.add('$name가 좋아하던 $snack 생각나요');
    }
    if (walk != null && walk.isNotEmpty) {
      extras.add('$walk에서 함께 걷던 날이 그리워요');
    }
    if (story != null && story.isNotEmpty) {
      extras.add(story.length > 40 ? '${story.substring(0, 40)}…' : story);
    }
    return [...extras, ..._category.prompts];
  }

  Future<void> _send() async {
    final text = _textController.text.trim();
    if (text.isEmpty || _sending) return;

    setState(() => _sending = true);
    await widget.controller.deliverLetter(text, category: _category);
    if (!mounted) return;
    Navigator.of(context).pop();
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(MessengerCorgi.deliveryInProgress(widget.controller.petName)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('✉️', style: TextStyle(fontSize: 36)),
            const SizedBox(height: 12),
            Text(
              MessengerCorgi.delayedReplyHint(),
              style: const TextStyle(height: 1.45),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('알겠어요'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final name = widget.controller.petName;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8E1),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFFFCC80), width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.brown.shade200,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '무지개다리 너머 $name에게',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF5D4037),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${MessengerCorgi.name}이 전해줄게요 · ${_category.description}',
                      style: TextStyle(fontSize: 13, color: Colors.brown.shade400),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: LetterCategory.values.map((cat) {
                        final selected = _category == cat;
                        return ChoiceChip(
                          label: Text('${cat.emoji} ${cat.label}'),
                          selected: selected,
                          selectedColor: const Color(0xFFFFCCBC),
                          labelStyle: TextStyle(
                            fontWeight:
                                selected ? FontWeight.w800 : FontWeight.w500,
                            color: const Color(0xFF5D4037),
                          ),
                          onSelected: (_) => setState(() => _category = cat),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '이 감정으로 편지를 써보세요',
                      style:
                          TextStyle(fontSize: 12, color: Colors.brown.shade500),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _personalPrompts.take(6).map((prompt) {
                        return ActionChip(
                          label:
                              Text(prompt, style: const TextStyle(fontSize: 11)),
                          onPressed: () {
                            _textController.text = prompt;
                            setState(() {});
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _textController,
                      maxLines: 5,
                      maxLength: 300,
                      decoration: InputDecoration(
                        hintText: '전하지 못한 말을 적어주세요…',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: Colors.brown.shade100),
                        ),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _textController.text.trim().isEmpty || _sending
                    ? null
                    : _send,
                icon: _sending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded),
                label: Text(
                  _sending
                      ? MessengerCorgi.deliveryInProgress(name)
                      : '${MessengerCorgi.name}에게 맡기기',
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFFF8A65),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  minimumSize: const Size(44, 48),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
