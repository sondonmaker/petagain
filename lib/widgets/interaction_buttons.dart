import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/corgi_animation_config.dart';
import '../services/pet_controller.dart';

class _PetAction {
  const _PetAction({
    required this.emoji,
    required this.label,
    required this.color,
    required this.onTap,
    this.enabled = true,
    this.haptic = HapticFeedback.lightImpact,
  });

  final String emoji;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool enabled;
  final void Function() haptic;
}

class InteractionButtons extends StatelessWidget {
  const InteractionButtons({
    super.key,
    required this.controller,
    required this.onLetterTap,
  });

  final PetController controller;
  final VoidCallback onLetterTap;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final actions = _buildActions();
        return Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 20),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: const Color(0xFFFFE0B2), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 14,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                for (var i = 0; i < actions.length; i++) ...[
                  if (i > 0) const SizedBox(width: 4),
                  _ActionButton(
                    emoji: actions[i].emoji,
                    label: actions[i].label,
                    color: actions[i].color,
                    enabled: actions[i].enabled,
                    onPressed: () {
                      actions[i].haptic();
                      actions[i].onTap();
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  List<_PetAction> _buildActions() {
    return [
      _PetAction(
        emoji: '🍖',
        label: '간식 전달',
        color: const Color(0xFFFF8A65),
        enabled: controller.canFeed,
        onTap: controller.feed,
      ),
      _PetAction(
        emoji: '👋',
        label: '마음 전하기',
        color: const Color(0xFF81C784),
        haptic: HapticFeedback.mediumImpact,
        onTap: controller.pet,
      ),
      _PetAction(
        emoji: '🎾',
        label: '기쁨 전달',
        color: const Color(0xFFFFB74D),
        enabled: controller.canPlay,
        haptic: HapticFeedback.heavyImpact,
        onTap: () => controller.play(),
      ),
      _PetAction(
        emoji: '✉️',
        label: '편지 전달',
        color: const Color(0xFF64B5F6),
        haptic: HapticFeedback.selectionClick,
        onTap: onLetterTap,
      ),
      _PetAction(
        emoji: '🦮',
        label: '산책 전달',
        color: const Color(0xFF4DB6AC),
        onTap: controller.takeWalk,
      ),
      _PetAction(
        emoji: '👃',
        label: '킁킁',
        color: const Color(0xFFA1887F),
        onTap: controller.sniffAround,
      ),
      _PetAction(
        emoji: '🪑',
        label: '앉아',
        color: const Color(0xFF9575CD),
        onTap: controller.sitDown,
      ),
      _PetAction(
        emoji: '🌿',
        label: '탐색',
        color: const Color(0xFF689F38),
        onTap: controller.explore,
      ),
    ];
  }
}

class _ActionButton extends StatefulWidget {
  const _ActionButton({
    required this.emoji,
    required this.label,
    required this.color,
    required this.onPressed,
    this.enabled = true,
  });

  final String emoji;
  final String label;
  final Color color;
  final VoidCallback onPressed;
  final bool enabled;

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.enabled ? widget.color : Colors.grey;

    return GestureDetector(
      onTapDown: widget.enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: widget.enabled
          ? (_) {
              setState(() => _pressed = false);
              widget.onPressed();
            }
          : null,
      onTapCancel: widget.enabled ? () => setState(() => _pressed = false) : null,
      child: AnimatedScale(
        scale: _pressed ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Opacity(
          opacity: widget.enabled ? 1.0 : 0.45,
          child: SizedBox(
            width: 62,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        color.withValues(alpha: 0.22),
                        color.withValues(alpha: 0.08),
                      ],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(color: color.withValues(alpha: 0.35)),
                  ),
                  child: Center(
                    child: Text(widget.emoji, style: const TextStyle(fontSize: 20)),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.brown.shade600,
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

/// 현재 재생 중인 애니메이션 라벨 (디버그/정보용)
class AnimationStatusChip extends StatelessWidget {
  const AnimationStatusChip({super.key, required this.controller});

  final PetController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final config =
            CorgiAnimationConfig.forState(controller.currentDogState);
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            config.description,
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
        );
      },
    );
  }
}
