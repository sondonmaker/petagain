import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../services/pet_controller.dart';
import '../dialogs/memorial_dialogs.dart';
import '../sheets/check_in_sheet.dart';
import '../sheets/letter_compose_sheet.dart';
import '../sheets/pet_settings_sheet.dart';
import '../widgets/daily_affirmation_card.dart';
import '../widgets/interaction_buttons.dart';
import '../widgets/memorial_day_banner.dart';
import '../widgets/pet_stage.dart';
import '../widgets/status_bar.dart';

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

    _lastComfortReplyShown = reply;
    _controller.clearComfortReply();
    _comfortDialogVisible = true;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        _comfortDialogVisible = false;
        return;
      }
      await showComfortReplyDialog(
        context,
        petName: _controller.petName,
        reply: reply,
      );
      _comfortDialogVisible = false;
    });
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
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          _GrassBackground(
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
                        onPressed: () => showPetSettingsSheet(context, _controller),
                        icon: const Icon(Icons.settings_rounded, size: 20),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ),
                  ],
                ),
                const DailyAffirmationCard(),
                MemorialDayBanner(
                  controller: _controller,
                  onWriteLetter: () => showLetterComposeSheet(context, _controller),
                ),
                if (!_controller.hasCheckedInToday)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Material(
                      color: const Color(0xFFE8EAF6),
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        onTap: () => showCheckInSheet(context, _controller),
                        borderRadius: BorderRadius.circular(14),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          child: Row(
                            children: [
                              const Text('💭'),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '오늘 마음은 어떤가요? 체크인 해보세요',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.indigo.shade800,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Icon(Icons.chevron_right, color: Colors.indigo.shade400),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      PetStage(controller: _controller),
                      if (kDebugMode)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: AnimationStatusChip(controller: _controller),
                        ),
                    ],
                  ),
                ),
                InteractionButtons(
                  controller: _controller,
                  onLetterTap: () => showLetterComposeSheet(context, _controller),
                ),
              ],
            ),
          ),
        ],
      ),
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
        ? const [Color(0xFF3949AB), Color(0xFF7986CB)]
        : isEvening
            ? const [Color(0xFF5C6BC0), Color(0xFFFF8A65)]
            : isMorning
                ? const [Color(0xFFFFF9C4), Color(0xFF81D4FA)]
                : const [Color(0xFF87CEEB), Color(0xFFB3E5FC)];

    final skyRect = Rect.fromLTWH(0, 0, size.width, size.height * 0.55);
    canvas.drawRect(
      skyRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: skyColors,
        ).createShader(skyRect),
    );

    final grassTop = size.height * 0.55;
    final grassRect = Rect.fromLTWH(0, grassTop, size.width, size.height * 0.45);
    canvas.drawRect(
      grassRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isEvening
              ? const [Color(0xFF558B2F), Color(0xFF33691E)]
              : const [Color(0xFF7CB342), Color(0xFF558B2F)],
        ).createShader(grassRect),
    );
  }

  @override
  bool shouldRepaint(covariant _GrassPainter oldDelegate) =>
      oldDelegate.isEvening != isEvening ||
      oldDelegate.isMorning != isMorning ||
      oldDelegate.isMemorial != isMemorial;
}
