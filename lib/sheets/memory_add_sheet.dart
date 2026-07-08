import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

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

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final file = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 800);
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
                  onPressed: _saving || _titleController.text.trim().isEmpty ? null : _save,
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
