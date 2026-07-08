import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/corgi_animation_config.dart';
import '../services/pet_controller.dart';
import 'floating_hearts.dart';
import 'speech_bubble.dart';
import 'sprite_sheet_animation.dart';

/// 잔디밭 위 코기 무대 — 이동, 그림자, 말풍선, 하트 반응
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
  static const double _horizontalReach = 0.42;
  static const double _verticalReach = 0.32;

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

    final delayMs = 180 + _random.nextInt(520);
    Future.delayed(Duration(milliseconds: delayMs), () {
      if (!_wanderLoopActive || !mounted) return;
      if (!CorgiAnimationConfig.forState(widget.controller.currentDogState).wandering) {
        return;
      }
      _moveTo(_randomWanderTarget());
    });
  }

  Offset _randomWanderTarget() {
    final angle = _random.nextDouble() * math.pi * 2;
    final radius = 0.35 + _random.nextDouble() * 0.65;
    return Offset(
      math.cos(angle) * radius,
      ((math.sin(angle) + 1) * 0.5) * radius * 0.9,
    );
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
        final flipX = wandering ? !_facingRight : !widget.controller.facingRight;

        return LayoutBuilder(
          builder: (context, constraints) {
            final centerX = constraints.maxWidth * 0.5;
            final maxDx = constraints.maxWidth * _horizontalReach;
            final maxDy = constraints.maxHeight * _verticalReach;
            final petHalfW = (CorgiAnimationConfig.frameWidth * widget.scale) / 2;
            final dx = _wanderOffset.dx * maxDx;
            final dy = _wanderOffset.dy * maxDy;
            final petLeft = centerX + dx - petHalfW;
            final petBottom = 36 + dy;
            final shadowBottom = 28 + dy;

            return SizedBox(
              width: constraints.maxWidth,
              height: constraints.maxHeight,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    bottom: shadowBottom,
                    left: centerX + dx - 50,
                    child: _PetShadow(isMoving: wandering),
                  ),
                  Positioned(
                    bottom: petBottom,
                    left: petLeft,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FloatingHearts(trigger: widget.controller.reactionToken),
                        if (widget.controller.speechMessage != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: SpeechBubble(
                              message: widget.controller.speechMessage!,
                            ),
                          ),
                        GestureDetector(
                          onTap: widget.controller.onTapPet,
                          behavior: HitTestBehavior.translucent,
                          child: CorgiSprite(
                            key: ValueKey(
                              '${widget.controller.corgiVariant.name}_${widget.controller.currentDogState.name}',
                            ),
                            config: config,
                            variant: widget.controller.corgiVariant,
                            scale: widget.scale,
                            flipX: flipX,
                            onComplete: widget.controller.onAnimationComplete,
                          ),
                        ),
                      ],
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
