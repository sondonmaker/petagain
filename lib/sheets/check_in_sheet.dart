import 'package:flutter/material.dart';

import '../models/check_in.dart';
import '../services/pet_controller.dart';

Future<void> showCheckInSheet(BuildContext context, PetController controller) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) => _CheckInSheet(controller: controller),
  );
}

class _CheckInSheet extends StatefulWidget {
  const _CheckInSheet({required this.controller});
  final PetController controller;

  @override
  State<_CheckInSheet> createState() => _CheckInSheetState();
}

class _CheckInSheetState extends State<_CheckInSheet> {
  CheckInMood? _mood;
  final _noteController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_mood == null || _saving) return;
    setState(() => _saving = true);
    await widget.controller.addCheckIn(mood: _mood!, note: _noteController.text);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8E1),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '오늘의 마음',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              '지금 기분을 솔직하게 남겨보세요',
              style: TextStyle(color: Colors.brown.shade500, fontSize: 13),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: CheckInMood.values.map((mood) {
                return ChoiceChip(
                  label: Text('${mood.emoji} ${mood.label}'),
                  selected: _mood == mood,
                  onSelected: (_) => setState(() => _mood = mood),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _noteController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: '오늘 있었던 일 (선택)',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _mood == null || _saving ? null : _save,
                child: Text(_saving ? '저장 중…' : '체크인 완료'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
