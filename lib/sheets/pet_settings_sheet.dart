import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/corgi_animation_config.dart';
import '../models/messenger_corgi.dart';
import '../services/pet_controller.dart';
import 'memorial_profile_edit_sheet.dart';

Future<void> showPetSettingsSheet(
  BuildContext context,
  PetController controller,
) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => _PetSettingsSheet(controller: controller),
  );
}

class _PetSettingsSheet extends StatelessWidget {
  const _PetSettingsSheet({required this.controller});

  final PetController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFFFCC80), width: 2),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '설정',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF5D4037)),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.edit),
              title: const Text('추모 프로필 수정'),
              subtitle: Text('${controller.petName} · 함께 ${controller.daysLivedTogether}일'),
              onTap: () {
                Navigator.pop(context);
                showMemorialProfileEditSheet(context, controller);
              },
            ),
            const Divider(),
            Text(
              '${MessengerCorgi.name} 모습',
              style: TextStyle(fontSize: 13, color: Colors.brown.shade600),
            ),
            const SizedBox(height: 8),
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                return SegmentedButton<CorgiVariant>(
                  segments: const [
                    ButtonSegment(value: CorgiVariant.withTail, label: Text('꼬리 O')),
                    ButtonSegment(value: CorgiVariant.noTail, label: Text('꼬리 X')),
                  ],
                  selected: {controller.corgiVariant},
                  onSelectionChanged: (s) => controller.setCorgiVariant(s.first),
                );
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.link),
              title: const Text('에셋 크레딧'),
              subtitle: const Text('Pixelcave — Animated Welsh Corgi'),
              onTap: () => launchUrl(
                Uri.parse('https://pixelcave.itch.io/animated-corgi-sprite'),
                mode: LaunchMode.externalApplication,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
