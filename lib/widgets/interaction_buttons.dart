import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/corgi_animation_config.dart';
import '../services/pet_controller.dart';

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
        final canFeed = controller.canFeed;
        final canPlay = controller.canPlay;
        return Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 20),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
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
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ActionButton(
                emoji: '🍖',
                label: '간식',
                color: const Color(0xFFFF8A65),
                enabled: canFeed,
                onPressed: () {
                  HapticFeedback.lightImpact();
                  controller.feed();
                },
              ),
              _ActionButton(
                emoji: '👋',
                label: '쓰다듬기',
                color: const Color(0xFF81C784),
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  controller.pet();
                },
              ),
              _ActionButton(
                emoji: '🎾',
                label: '뛰어놀기',
                color: const Color(0xFFFFB74D),
                enabled: canPlay,
                onPressed: () {
                  HapticFeedback.heavyImpact();
                  controller.play();
                },
              ),
              _ActionButton(
                emoji: '✉️',
                label: '편지',
                color: const Color(0xFF64B5F6),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  onLetterTap();
                },
              ),
            ],
          ),
        );
      },
    );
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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 50,
                  height: 50,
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
                    child: Text(widget.emoji, style: const TextStyle(fontSize: 22)),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.label,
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
