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
  bool _isReggrief = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_mood == null || _saving) return;
    setState(() => _saving = true);
    await widget.controller.addCheckIn(
      mood: _mood!,
      note: _noteController.text,
      isReggrief: _isReggrief,
    );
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
              '남기고 싶을 때만 적어보세요. 안 해도 괜찮아요.',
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
            const SizedBox(height: 8),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _isReggrief,
              onChanged: (v) => setState(() => _isReggrief = v ?? false),
              title: const Text(
                '재애도예요 (다시 많이 울었어요)',
                style: TextStyle(fontSize: 13),
              ),
              subtitle: const Text(
                '돌아온 슬픔도 정상이에요',
                style: TextStyle(fontSize: 11),
              ),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            TextField(
              controller: _noteController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: '예: 산책하다가 생각났어요 (선택)',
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
                style: FilledButton.styleFrom(minimumSize: const Size(44, 48)),
                child: Text(_saving ? '저장 중…' : '마음 남기기'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
