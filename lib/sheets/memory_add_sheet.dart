import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/memory.dart';
import '../services/pet_controller.dart';

Future<void> showMemoryAddSheet(BuildContext context, PetController controller) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _MemoryAddSheet(controller: controller),
  );
}

class _MemoryAddSheet extends StatefulWidget {
  const _MemoryAddSheet({required this.controller});
  final PetController controller;

  @override
  State<_MemoryAddSheet> createState() => _MemoryAddSheetState();
}

class _MemoryAddSheetState extends State<_MemoryAddSheet> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _picker = ImagePicker();
  String? _photoPath;
  DateTime? _memoryDate;
  bool _saving = false;
  MemoryTheme _theme = MemoryTheme.general;
  final Set<MemorySense> _senses = {};

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final file =
        await _picker.pickImage(source: ImageSource.gallery, maxWidth: 800);
    if (file != null) setState(() => _photoPath = file.path);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1990),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _memoryDate = picked);
  }

  Future<void> _save() async {
    if (_titleController.text.trim().isEmpty || _saving) return;
    setState(() => _saving = true);
    await widget.controller.addMemory(
      title: _titleController.text,
      content: _contentController.text,
      memoryDate: _memoryDate,
      photoPath: _photoPath,
      senses: _senses.toList(),
      theme: _theme,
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
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '추억 남기기',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _titleController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: '제목',
                  hintText: '예: 첫 산책, 좋아하던 간식',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _contentController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: '이야기',
                  hintText: '그날의 기억을 적어주세요…',
                ),
              ),
              const SizedBox(height: 12),
              const Text('테마', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: MemoryTheme.values.map((t) {
                  return ChoiceChip(
                    label: Text(t.label),
                    selected: _theme == t,
                    onSelected: (_) => setState(() => _theme = t),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              const Text('감각', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: MemorySense.values.map((s) {
                  final selected = _senses.contains(s);
                  return FilterChip(
                    label: Text('${s.emoji} ${s.label}'),
                    selected: selected,
                    onSelected: (v) => setState(() {
                      if (v) {
                        _senses.add(s);
                      } else {
                        _senses.remove(s);
                      }
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today, size: 18),
                label: Text(
                  _memoryDate == null
                      ? '날짜 선택 (선택)'
                      : '${_memoryDate!.year}.${_memoryDate!.month}.${_memoryDate!.day}',
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: _pickPhoto,
                child: Container(
                  height: 100,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _photoPath != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(File(_photoPath!), fit: BoxFit.cover),
                        )
                      : const Center(child: Text('사진 추가 (선택)')),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving || _titleController.text.trim().isEmpty
                      ? null
                      : _save,
                  style: FilledButton.styleFrom(minimumSize: const Size(44, 48)),
                  child: Text(_saving ? '저장 중…' : '추억 저장'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
