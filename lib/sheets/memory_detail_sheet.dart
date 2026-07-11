import 'dart:io';

import 'package:flutter/material.dart';

import '../models/memory.dart';
import '../services/pet_controller.dart';

Future<void> showMemoryDetailSheet(
  BuildContext context,
  PetController controller,
  Memory memory,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _MemoryDetailSheet(controller: controller, memory: memory),
  );
}

class _MemoryDetailSheet extends StatelessWidget {
  const _MemoryDetailSheet({required this.controller, required this.memory});

  final PetController controller;
  final Memory memory;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(memory.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            if (memory.memoryDate != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${memory.memoryDate!.year}.${memory.memoryDate!.month}.${memory.memoryDate!.day}',
                  style: TextStyle(color: Colors.brown.shade400, fontSize: 12),
                ),
              ),
            const SizedBox(height: 12),
            Text(memory.content, style: const TextStyle(height: 1.6, fontSize: 15)),
            if (memory.photoPath != null) ...[
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(memory.photoPath!),
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 120,
                    width: double.infinity,
                    color: const Color(0xFFE8F5E9),
                    child: const Icon(Icons.broken_image_outlined),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      await controller.deleteMemory(memory.id);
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
      ),
    );
  }
}
