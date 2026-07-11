import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/corgi_animation_config.dart';
import '../models/home_background.dart';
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
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF5D4037),
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.edit),
              title: const Text('추모 프로필 수정'),
              subtitle: Text(
                '${controller.petName} · 함께 ${controller.daysLivedTogether}일',
              ),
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
                    ButtonSegment(
                      value: CorgiVariant.withTail,
                      label: Text('꼬리 O'),
                    ),
                    ButtonSegment(
                      value: CorgiVariant.noTail,
                      label: Text('꼬리 X'),
                    ),
                  ],
                  selected: {controller.corgiVariant},
                  onSelectionChanged: (s) => controller.setCorgiVariant(s.first),
                );
              },
            ),
            const SizedBox(height: 20),
            Text(
              '홈 배경',
              style: TextStyle(fontSize: 13, color: Colors.brown.shade600),
            ),
            const SizedBox(height: 10),
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                final selected = controller.homeBackgroundId;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: HomeBackground.all.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.85,
                  ),
                  itemBuilder: (context, index) {
                    final bg = HomeBackground.all[index];
                    final isSelected = bg.id == selected;
                    return _BackgroundOption(
                      background: bg,
                      selected: isSelected,
                      onTap: () => controller.setHomeBackground(bg.id),
                    );
                  },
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

class _BackgroundOption extends StatelessWidget {
  const _BackgroundOption({
    required this.background,
    required this.selected,
    required this.onTap,
  });

  final HomeBackground background;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? const Color(0xFF66BB6A) : const Color(0xFFFFE0B2),
              width: selected ? 2.5 : 1.2,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: const Color(0xFF66BB6A).withValues(alpha: 0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: background.isPainted
                      ? Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0xFF81D4FA),
                                Color(0xFF9CCC65),
                                Color(0xFF558B2F),
                              ],
                            ),
                          ),
                        )
                      : Image.asset(
                          background.assetPath!,
                          fit: BoxFit.cover,
                        ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 4),
                  color: Colors.white.withValues(alpha: 0.92),
                  child: Text(
                    background.label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: const Color(0xFF5D4037),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
