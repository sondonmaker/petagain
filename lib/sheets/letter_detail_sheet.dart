import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/letter.dart';
import '../models/letter_category.dart';
import '../services/pet_controller.dart';

Future<void> showLetterDetailSheet(
  BuildContext context,
  PetController controller,
  Letter letter,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _LetterDetailSheet(controller: controller, letter: letter),
  );
}

class _LetterDetailSheet extends StatelessWidget {
  const _LetterDetailSheet({required this.controller, required this.letter});

  final PetController controller;
  final Letter letter;

  String _formatDate(DateTime dt) =>
      '${dt.year}년 ${dt.month}월 ${dt.day}일 ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('${letter.category.emoji} ${letter.category.label}',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.copy, size: 20),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: letter.content));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('편지가 복사됐어요')),
                  );
                },
              ),
            ],
          ),
          Text(_formatDate(letter.createdAt),
              style: TextStyle(fontSize: 11, color: Colors.brown.shade400)),
          const SizedBox(height: 16),
          Text(letter.content, style: const TextStyle(fontSize: 15, height: 1.6)),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    await controller.deleteLetter(letter.id);
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: const Text('삭제'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('닫기'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
