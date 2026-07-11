import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/corgi_animation_config.dart';
import '../models/messenger_corgi.dart';
import '../services/pet_controller.dart';
import 'floating_hearts.dart';
import 'speech_bubble.dart';
import 'sprite_sheet_animation.dart';

/// 잔디밭 위 전달 코기(꼬별) 무대 — 이동, 그림자, 말풍선, 하트 반응
class PetStage extends StatefulWidget {
  const PetStage({
    super.key,
    required this.controller,
    this.scale = 5.0,
  });

  final PetController controller;
  final double scale;

  @override
  State<PetStage> createState() => _PetStageState();
}

class _PetStageState extends State<PetStage> with SingleTickerProviderStateMixin {
  static const double _baseBottom = 20;
  static const double _shadowBottom = 12;
  static const double _edgeMargin = 10;

  final math.Random _random = math.Random();

  late final AnimationController _segmentController;
  Offset _wanderOffset = Offset.zero;
  Offset _segmentBegin = Offset.zero;
  Offset _segmentEnd = Offset.zero;
  bool _wanderLoopActive = false;
  bool _facingRight = true;

  @override
  void initState() {
    super.initState();
    _facingRight = widget.controller.facingRight;
    _segmentController = AnimationController(vsync: this)
      ..addListener(_onSegmentTick)
      ..addStatusListener(_onSegmentStatus);
    widget.controller.addListener(_onControllerChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onControllerChanged());
  }

  void _onControllerChanged() {
    final wandering =
        CorgiAnimationConfig.forState(widget.controller.currentDogState).wandering;
    if (wandering) {
      _startWanderLoop();
    } else {
      _stopWanderLoop(returnToCenter: true);
    }
  }

  void _startWanderLoop() {
    if (_wanderLoopActive) return;
    _wanderLoopActive = true;
    _scheduleNextWaypoint();
  }

  void _stopWanderLoop({required bool returnToCenter}) {
    _wanderLoopActive = false;
    if (returnToCenter) {
      _moveTo(Offset.zero);
    }
  }

  void _scheduleNextWaypoint() {
    if (!_wanderLoopActive || !mounted) return;

    final delayMs = 120 + _random.nextInt(380);
    Future.delayed(Duration(milliseconds: delayMs), () {
      if (!_wanderLoopActive || !mounted) return;
      if (!CorgiAnimationConfig.forState(widget.controller.currentDogState).wandering) {
        return;
      }
      _moveTo(_randomWanderTarget());
    });
  }

  Offset _randomWanderTarget() {
    // 잔디밭 전체 — 좌우·위쪽(멀리)까지 고르게 배회
    final angle = _random.nextDouble() * math.pi * 2;
    final radius = 0.55 + _random.nextDouble() * 0.45;
    final x = (math.cos(angle) * radius).clamp(-1.0, 1.0);
    final y = (math.sin(angle) * radius * 0.95 + 0.42).clamp(-0.12, 1.0);
    return Offset(x, y);
  }

  void _moveTo(Offset target) {
    _segmentBegin = _wanderOffset;
    _segmentEnd = target;
    _updateFacing(_segmentEnd.dx - _segmentBegin.dx);

    final distance = (_segmentEnd - _segmentBegin).distance;
    final durationMs = (700 + distance * 2600).round().clamp(700, 3200);
    _segmentController
      ..duration = Duration(milliseconds: durationMs)
      ..forward(from: 0);
  }

  void _updateFacing(double deltaX) {
    if (deltaX.abs() < 0.02) return;
    _facingRight = deltaX > 0;
  }

  void _onSegmentTick() {
    final t = Curves.easeInOut.transform(_segmentController.value);
    setState(() {
      _wanderOffset = Offset.lerp(_segmentBegin, _segmentEnd, t)!;
    });
  }

  void _onSegmentStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    if (_wanderLoopActive) {
      _scheduleNextWaypoint();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _segmentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final config =
            CorgiAnimationConfig.forState(widget.controller.currentDogState);
        final wandering = config.wandering;
        // 스프라이트는 기본 왼쪽 향함 → 오른쪽 이동 시에만 좌우 반전
        final flipX = wandering ? _facingRight : !widget.controller.facingRight;

        return LayoutBuilder(
          builder: (context, constraints) {
            final dpr = MediaQuery.devicePixelRatioOf(context);
            final pixelScale = widget.scale.round();
            final petHalfW =
                (config.layoutFrameWidthFor(widget.controller.corgiVariant) *
                        pixelScale) /
                    2;
            final petH = config.frameHeight * pixelScale;
            final maxDx = (constraints.maxWidth * 0.5 - petHalfW - _edgeMargin)
                .clamp(0.0, constraints.maxWidth * 0.48);
            final rawMaxDy =
                constraints.maxHeight - _baseBottom - petH - _edgeMargin;
            final maxDy = rawMaxDy > 0 ? rawMaxDy : 0.0;
            final dx = _wanderOffset.dx * maxDx;
            final dy = _wanderOffset.dy * maxDy;
            final wanderX = snapToPixel(dx, dpr);
            final petBottom = snapToPixel(_baseBottom + dy, dpr);
            final shadowBottom = snapToPixel(_shadowBottom + dy, dpr);

            return SizedBox(
              width: constraints.maxWidth,
              height: constraints.maxHeight,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: shadowBottom,
                    child: Center(
                      child: Transform.translate(
                        offset: Offset(wanderX, 0),
                        child: _PetShadow(isMoving: wandering),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: petBottom,
                    child: Center(
                      child: Transform.translate(
                        offset: Offset(wanderX, 0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            FloatingHearts(
                              trigger: widget.controller.reactionToken,
                            ),
                            if (widget.controller.speechMessage != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: SpeechBubble(
                                  message: widget.controller.speechMessage!,
                                ),
                              ),
                            GestureDetector(
                              onTap: widget.controller.onTapPet,
                              onLongPress: () => _showMessengerInfo(context),
                              behavior: HitTestBehavior.opaque,
                              child: Semantics(
                                button: true,
                                label:
                                    '${MessengerCorgi.name}, ${MessengerCorgi.roleTitle}. 두 번 탭하면 쓰다듬고, 길게 누르면 설명을 들어요.',
                                child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      CorgiSprite(
                                        key: ValueKey(
                                          '${widget.controller.corgiVariant.name}_'
                                          '${widget.controller.currentDogState.name}_'
                                          '${config.imagePath(widget.controller.corgiVariant)}',
                                        ),
                                        config: config,
                                        variant: widget.controller.corgiVariant,
                                        scale: pixelScale.toDouble(),
                                        flipX: flipX,
                                        onComplete:
                                            widget.controller.onAnimationComplete,
                                      ),
                                      Positioned(
                                        right: -4,
                                        top: -2,
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.92),
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(
                                              color: const Color(0xFFFFE0B2),
                                            ),
                                          ),
                                          child: const Text(
                                            '✉️',
                                            style: TextStyle(fontSize: 12),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  GestureDetector(
                                    onTap: () => _showMessengerInfo(context),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.9),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: const Color(0xFFFFE0B2),
                                        ),
                                      ),
                                      child: Text(
                                        MessengerCorgi.roleTag,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.brown.shade700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showMessengerInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('${MessengerCorgi.name} · ${MessengerCorgi.roleTitle}'),
        content: Text(
          MessengerCorgi.explainRole(widget.controller.petName),
          style: const TextStyle(height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('알겠어요'),
          ),
        ],
      ),
    );
  }
}

class _PetShadow extends StatelessWidget {
  const _PetShadow({required this.isMoving});

  final bool isMoving;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: isMoving ? 90 : 80,
      height: isMoving ? 16 : 14,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: isMoving ? 0.18 : 0.22),
        borderRadius: BorderRadius.circular(50),
      ),
    );
  }
}
