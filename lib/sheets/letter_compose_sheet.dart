import 'package:flutter/material.dart';

import '../models/letter_category.dart';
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

  Future<void> _send() async {
    final text = _textController.text.trim();
    if (text.isEmpty || _sending) return;

    setState(() => _sending = true);
    await widget.controller.deliverLetter(text, category: _category);
    if (!mounted) return;
    Navigator.of(context).pop();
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
              _category.description,
              style: TextStyle(fontSize: 13, color: Colors.brown.shade400),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              children: LetterCategory.values.map((cat) {
                return ChoiceChip(
                  label: Text('${cat.emoji} ${cat.label}'),
                  selected: _category == cat,
                  onSelected: (_) => setState(() => _category = cat),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _category.prompts.map((prompt) {
                return ActionChip(
                  label: Text(prompt, style: const TextStyle(fontSize: 11)),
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
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _textController.text.trim().isEmpty || _sending ? null : _send,
                icon: _sending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.send_rounded),
                label: Text(_sending ? '전달 중…' : '무지개다리로 보내기'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF5C6BC0),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
