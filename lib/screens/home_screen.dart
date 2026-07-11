import 'dart:ui';

import 'package:flutter/material.dart';

import '../models/home_background.dart';
import '../services/pet_controller.dart';
import '../dialogs/memorial_dialogs.dart';
import '../sheets/check_in_sheet.dart';
import '../sheets/letter_compose_sheet.dart';
import '../sheets/pet_settings_sheet.dart';
import '../widgets/daily_affirmation_card.dart';
import '../widgets/interaction_buttons.dart';
import '../widgets/memorial_day_banner.dart';
import '../widgets/messenger_inbox_card.dart';
import '../widgets/pet_stage.dart';
import '../widgets/recent_memory_preview.dart';
import '../widgets/status_bar.dart';
import '../models/messenger_reply.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.controller});

  final PetController controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  PetController get _controller => widget.controller;
  bool _comfortDialogVisible = false;
  String? _lastComfortReplyShown;

  @override
  void initState() {
    super.initState();
    _controller.start();
    _controller.addListener(_onActionMessage);
    _controller.addListener(_onComfortReply);
  }

  void _onComfortReply() {
    final reply = _controller.lastComfortReply;
    if (reply == null ||
        !mounted ||
        _comfortDialogVisible ||
        reply == _lastComfortReplyShown) {
      return;
    }

    // 홈 카드에서 직접 열도록 — 자동 팝업은 unread가 있을 때만 한 번
    final unread = _controller.unreadMessengerReplies;
    if (unread.isEmpty) return;

    _lastComfortReplyShown = reply;
    _comfortDialogVisible = true;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        _comfortDialogVisible = false;
        return;
      }
      await _openMessengerReply(unread.first);
      _comfortDialogVisible = false;
    });
  }

  Future<void> _openMessengerReply(MessengerReply reply) async {
    await showComfortReplyDialog(
      context,
      petName: _controller.petName,
      reply: reply.message,
    );
    await _controller.markMessengerReplyRead(reply.id);
  }

  void _onActionMessage() {
    final message = _controller.lastActionMessage;
    if (message == null || !mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: const Color(0xFF5D4037),
      ),
    );
    _controller.clearActionMessage();
  }

  @override
  void dispose() {
    _controller.removeListener(_onActionMessage);
    _controller.removeListener(_onComfortReply);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              _HomeBackgroundLayer(
                background: _controller.homeBackground,
                hour: DateTime.now().hour,
                isMemorial: _controller.isMemorialDay,
              ),
              SafeArea(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: StatusBar(controller: _controller)),
                        Padding(
                          padding: const EdgeInsets.only(right: 12, top: 8),
                          child: IconButton.filledTonal(
                            onPressed: () =>
                                showPetSettingsSheet(context, _controller),
                            icon: const Icon(Icons.settings_rounded, size: 20),
                            style: IconButton.styleFrom(
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ),
                      ],
                    ),
                    DailyAffirmationCard(petName: _controller.petName),
                    MessengerInboxCard(
                      controller: _controller,
                      onOpen: _openMessengerReply,
                    ),
                    RecentMemoryPreview(controller: _controller),
                    MemorialDayBanner(
                      controller: _controller,
                      onWriteLetter: () =>
                          showLetterComposeSheet(context, _controller),
                    ),
                    if (!_controller.hasCheckedInToday)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        child: Material(
                          color: Colors.white.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            onTap: () => showCheckInSheet(context, _controller),
                            borderRadius: BorderRadius.circular(16),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE8EAF6),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    alignment: Alignment.center,
                                    child: const Text(
                                      '💭',
                                      style: TextStyle(fontSize: 16),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      '오늘 마음은 어떤가요? 체크인 해보세요',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.brown.shade800,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    color: Colors.brown.shade300,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    Expanded(
                      child: PetStage(controller: _controller),
                    ),
                    InteractionButtons(
                      controller: _controller,
                      onLetterTap: () =>
                          showLetterComposeSheet(context, _controller),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HomeBackgroundLayer extends StatelessWidget {
  const _HomeBackgroundLayer({
    required this.background,
    required this.hour,
    required this.isMemorial,
  });

  final HomeBackground background;
  final int hour;
  final bool isMemorial;

  @override
  Widget build(BuildContext context) {
    if (background.isPainted) {
      return _GrassBackground(hour: hour, isMemorial: isMemorial);
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 1.2, sigmaY: 1.2),
          child: Image.asset(
            background.assetPath!,
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
        ),
        // Soften photo so pixel corgi reads clearly
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: 0.12),
                Colors.transparent,
                const Color(0xFF7CB342).withValues(alpha: 0.35),
                const Color(0xFF558B2F).withValues(alpha: 0.55),
              ],
              stops: const [0.0, 0.45, 0.72, 1.0],
            ),
          ),
        ),
      ],
    );
  }
}

class _GrassBackground extends StatelessWidget {
  const _GrassBackground({required this.hour, this.isMemorial = false});

  final int hour;
  final bool isMemorial;

  bool get _isEvening => hour >= 17 || hour < 6;
  bool get _isMorning => hour >= 6 && hour < 10;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GrassPainter(
        isEvening: _isEvening || isMemorial,
        isMorning: _isMorning && !isMemorial,
        isMemorial: isMemorial,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _GrassPainter extends CustomPainter {
  _GrassPainter({
    required this.isEvening,
    required this.isMorning,
    required this.isMemorial,
  });

  final bool isEvening;
  final bool isMorning;
  final bool isMemorial;

  @override
  void paint(Canvas canvas, Size size) {
    final skyColors = isMemorial
        ? const [Color(0xFF3F51B5), Color(0xFF9FA8DA), Color(0xFFC5CAE9)]
        : isEvening
            ? const [Color(0xFF3949AB), Color(0xFFFF8A65), Color(0xFFFFCC80)]
            : isMorning
                ? const [Color(0xFFFFF59D), Color(0xFFFFE082), Color(0xFF81D4FA)]
                : const [Color(0xFF81D4FA), Color(0xFFB3E5FC), Color(0xFFE1F5FE)];

    final horizon = size.height * 0.58;
    final skyRect = Rect.fromLTWH(0, 0, size.width, horizon);
    canvas.drawRect(
      skyRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: skyColors,
        ).createShader(skyRect),
    );

    // Soft sun / moon glow
    final glowCenter = Offset(size.width * 0.78, horizon * 0.42);
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          (isEvening || isMemorial ? const Color(0xFFFFCC80) : Colors.white)
              .withValues(alpha: 0.45),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: glowCenter, radius: size.width * 0.28));
    canvas.drawCircle(glowCenter, size.width * 0.28, glowPaint);

    // Distant soft hills
    final hillPaint = Paint()
      ..color = (isEvening || isMemorial
              ? const Color(0xFF5D4037)
              : const Color(0xFF8D6E63))
          .withValues(alpha: 0.18);
    final hill = Path()
      ..moveTo(0, horizon)
      ..quadraticBezierTo(size.width * 0.25, horizon - 28, size.width * 0.5, horizon - 8)
      ..quadraticBezierTo(size.width * 0.75, horizon + 10, size.width, horizon - 18)
      ..lineTo(size.width, horizon)
      ..close();
    canvas.drawPath(hill, hillPaint);

    final grassRect = Rect.fromLTWH(0, horizon, size.width, size.height - horizon);
    canvas.drawRect(
      grassRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isEvening || isMemorial
              ? const [Color(0xFF689F38), Color(0xFF33691E), Color(0xFF1B5E20)]
              : const [Color(0xFF9CCC65), Color(0xFF7CB342), Color(0xFF558B2F)],
        ).createShader(grassRect),
    );

    // Subtle grass blades near horizon
    final blade = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 28; i++) {
      final x = (i + 0.5) * size.width / 28;
      final h = 6.0 + (i % 4) * 3;
      canvas.drawLine(Offset(x, horizon + 4), Offset(x - 2, horizon + 4 + h), blade);
      canvas.drawLine(Offset(x, horizon + 4), Offset(x + 2, horizon + 4 + h), blade);
    }
  }

  @override
  bool shouldRepaint(covariant _GrassPainter oldDelegate) =>
      oldDelegate.isEvening != isEvening ||
      oldDelegate.isMorning != isMorning ||
      oldDelegate.isMemorial != isMemorial;
}
