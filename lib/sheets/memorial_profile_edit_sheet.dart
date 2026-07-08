import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/pet_controller.dart';

Future<void> showMemorialProfileEditSheet(
  BuildContext context,
  PetController controller,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _MemorialProfileEditSheet(controller: controller),
  );
}

class _MemorialProfileEditSheet extends StatefulWidget {
  const _MemorialProfileEditSheet({required this.controller});
  final PetController controller;

  @override
  State<_MemorialProfileEditSheet> createState() => _MemorialProfileEditSheetState();
}

class _MemorialProfileEditSheetState extends State<_MemorialProfileEditSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _storyController;
  late final TextEditingController _snackController;
  late final TextEditingController _walkController;
  final _picker = ImagePicker();
  DateTime? _birthDate;
  DateTime? _passedDate;
  String? _photoPath;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final c = widget.controller;
    _nameController = TextEditingController(text: c.petName);
    _storyController = TextEditingController(text: c.memorialStory ?? '');
    _snackController = TextEditingController(text: c.favoriteSnack ?? '');
    _walkController = TextEditingController(text: c.favoriteWalkSpot ?? '');
    _birthDate = c.birthDate;
    _passedDate = c.passedDate;
    _photoPath = c.photoPath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _storyController.dispose();
    _snackController.dispose();
    _walkController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final file = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 800);
    if (file != null) setState(() => _photoPath = file.path);
  }

  Future<void> _save() async {
    if (_saving || _birthDate == null || _passedDate == null) return;
    setState(() => _saving = true);
    await widget.controller.updateMemorialProfile(
      petName: _nameController.text,
      birthDate: _birthDate,
      passedDate: _passedDate,
      memorialStory: _storyController.text.trim().isEmpty ? null : _storyController.text,
      photoPath: _photoPath,
      favoriteSnack: _snackController.text.trim().isEmpty ? null : _snackController.text,
      favoriteWalkSpot: _walkController.text.trim().isEmpty ? null : _walkController.text,
    );
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8E1),
          borderRadius: BorderRadius.circular(24),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('추모 프로필 수정', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 14),
              TextField(controller: _nameController, decoration: const InputDecoration(labelText: '이름')),
              const SizedBox(height: 8),
              TextField(
                controller: _snackController,
                decoration: const InputDecoration(labelText: '좋아하던 간식'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _walkController,
                decoration: const InputDecoration(labelText: '좋아하던 산책 코스'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _storyController,
                maxLines: 2,
                decoration: const InputDecoration(labelText: '대표 추억 한 줄'),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: _pickPhoto,
                child: Container(
                  height: 80,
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
                      : const Center(child: Text('사진 변경')),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? '저장 중…' : '저장'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
