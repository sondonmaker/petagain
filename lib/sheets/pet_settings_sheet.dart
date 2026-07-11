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
            const SizedBox(height: 12),
            Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: EdgeInsets.zero,
                title: Text(
                  '고급 · 전달자 게이지',
                  style: TextStyle(fontSize: 13, color: Colors.brown.shade600),
                ),
                subtitle: const Text(
                  '기본은 숨겨져 있어요. 죄책감이 들 수 있어 권장하지 않아요.',
                  style: TextStyle(fontSize: 11),
                ),
                children: [
                  ListenableBuilder(
                    listenable: controller,
                    builder: (context, _) {
                      return SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          '전달·연결 게이지 보기',
                          style: TextStyle(fontSize: 14),
                        ),
                        subtitle: const Text(
                          '켜도 돌봄 의무가 아니에요',
                          style: TextStyle(fontSize: 11),
                        ),
                        value: controller.showMessengerGauges,
                        activeThumbColor: const Color(0xFF66BB6A),
                        onChanged: controller.setShowMessengerGauges,
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '읽기 편의',
              style: TextStyle(fontSize: 13, color: Colors.brown.shade600),
            ),
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                return Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('큰 글씨', style: TextStyle(fontSize: 14)),
                      value: controller.largeTextMode,
                      activeThumbColor: const Color(0xFF66BB6A),
                      onChanged: controller.setLargeTextMode,
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('고대비', style: TextStyle(fontSize: 14)),
                      subtitle: const Text(
                        '글자와 버튼 대비를 높여요',
                        style: TextStyle(fontSize: 11),
                      ),
                      value: controller.highContrastMode,
                      activeThumbColor: const Color(0xFF66BB6A),
                      onChanged: controller.setHighContrastMode,
                    ),
                  ],
                );
              },
            ),
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.favorite_border, color: Color(0xFFE57373)),
              title: const Text('마음이 너무 힘들 때'),
              subtitle: const Text('위기 상담 · 1577-0199'),
              onTap: () => showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  title: const Text('혼자 견디지 않아도 돼요'),
                  content: const Text(
                    '지금 너무 힘들다면 전문가의 도움을 받아도 괜찮아요.\n\n'
                    '· 자살예방상담전화 109\n'
                    '· 정신건강위기상담 1577-0199\n\n'
                    'Pet Again은 의료·응급 서비스가 아니에요. '
                    '위급하면 즉시 주변 도움이나 응급 기관에 연락해 주세요.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('닫기'),
                    ),
                    FilledButton(
                      onPressed: () {
                        launchUrl(Uri.parse('tel:15770199'));
                      },
                      child: const Text('전화 걸기'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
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
