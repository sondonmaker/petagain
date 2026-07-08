import 'dart:math';

import 'package:flutter/material.dart';

class FloatingHearts extends StatefulWidget {
  const FloatingHearts({
    super.key,
    required this.trigger,
  });

  final int trigger;

  @override
  State<FloatingHearts> createState() => _FloatingHeartsState();
}

class _FloatingHeartsState extends State<FloatingHearts>
    with TickerProviderStateMixin {
  final List<_HeartParticle> _particles = [];
  final _random = Random();

  @override
  void didUpdateWidget(FloatingHearts oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != oldWidget.trigger) {
      _spawnHearts();
    }
  }

  void _spawnHearts() {
    for (var i = 0; i < 5; i++) {
      final controller = AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 900 + _random.nextInt(400)),
      );
      final particle = _HeartParticle(
        controller: controller,
        dx: (_random.nextDouble() - 0.5) * 60,
        emoji: _random.nextBool() ? '💛' : '✨',
      );
      _particles.add(particle);
      controller.forward().then((_) {
        if (!mounted) return;
        setState(() {
          particle.controller.dispose();
          _particles.remove(particle);
        });
      });
    }
    setState(() {});
  }

  @override
  void dispose() {
    for (final p in _particles) {
      p.controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 100,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          for (final particle in _particles)
            AnimatedBuilder(
              animation: particle.controller,
              builder: (context, child) {
                final t = Curves.easeOut.transform(particle.controller.value);
                return Positioned(
                  bottom: 20 + t * 70,
                  left: 60 + particle.dx * t - 10,
                  child: Opacity(
                    opacity: 1 - t,
                    child: Text(
                      particle.emoji,
                      style: TextStyle(fontSize: 14 + t * 6),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _HeartParticle {
  _HeartParticle({
    required this.controller,
    required this.dx,
    required this.emoji,
  });

  final AnimationController controller;
  final double dx;
  final String emoji;
}
