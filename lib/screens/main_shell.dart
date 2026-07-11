import 'package:flutter/material.dart';

import '../dialogs/memorial_dialogs.dart';
import '../services/pet_controller.dart';
import 'comfort_words_screen.dart';
import 'home_screen.dart';
import 'journey_screen.dart';
import 'letters_screen.dart';
import 'memories_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.controller});

  final PetController controller;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with SingleTickerProviderStateMixin {
  int _index = 0;
  bool _dialogScheduled = false;
  bool _dialogVisible = false;
  late final AnimationController _envelopeController;

  @override
  void initState() {
    super.initState();
    _envelopeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    widget.controller.addListener(_scheduleDialogs);
    WidgetsBinding.instance.addPostFrameCallback((_) => _showPendingDialogs());
  }

  void _scheduleDialogs() {
    if (_dialogScheduled || _dialogVisible) return;
    if (!widget.controller.showMemorialDayDialog &&
        widget.controller.newlyUnlockedMilestone == null) {
      return;
    }
    _dialogScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _dialogScheduled = false;
      await _showPendingDialogs();
    });
  }

  Future<void> _showPendingDialogs() async {
    if (!mounted || _dialogVisible) return;
    final c = widget.controller;

    if (c.showMemorialDayDialog) {
      c.clearMemorialDayDialog();
      _dialogVisible = true;
      await showMemorialDayDialog(context, c);
      _dialogVisible = false;
      if (!mounted) return;
    }

    final milestone = c.newlyUnlockedMilestone;
    if (milestone != null) {
      c.clearNewlyUnlockedMilestone();
      _dialogVisible = true;
      await showMilestoneCelebrationDialog(context, c, milestone);
      _dialogVisible = false;
    }
  }

  void _onTabSelected(int i) {
    if (i == _index) return;
    setState(() => _index = i);
    // 홈으로 돌아올 때 가벼운 봉투 모션
    if (i == 0) {
      _envelopeController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_scheduleDialogs);
    _envelopeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      HomeScreen(controller: widget.controller),
      LettersScreen(controller: widget.controller),
      MemoriesScreen(controller: widget.controller),
      ComfortWordsScreen(controller: widget.controller),
      JourneyScreen(controller: widget.controller),
    ];

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          for (var i = 0; i < tabs.length; i++)
            IgnorePointer(
              ignoring: i != _index,
              child: AnimatedOpacity(
                opacity: i == _index ? 1 : 0,
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                child: TickerMode(
                  enabled: i == _index,
                  child: tabs[i],
                ),
              ),
            ),
          if (_index == 0)
            Positioned(
              right: 28,
              top: MediaQuery.paddingOf(context).top + 72,
              child: IgnorePointer(
                child: FadeTransition(
                  opacity: Tween<double>(begin: 0.85, end: 0).animate(
                    CurvedAnimation(
                      parent: _envelopeController,
                      curve: Curves.easeOut,
                    ),
                  ),
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.15),
                      end: const Offset(0, -0.6),
                    ).animate(
                      CurvedAnimation(
                        parent: _envelopeController,
                        curve: Curves.easeOutCubic,
                      ),
                    ),
                    child: const Text('✉️', style: TextStyle(fontSize: 28)),
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _onTabSelected,
        backgroundColor: const Color(0xFFFFFBF7),
        indicatorColor: const Color(0xFFE8F5E9),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.pets_rounded), label: '홈'),
          NavigationDestination(icon: Icon(Icons.mail_outline_rounded), label: '편지'),
          NavigationDestination(icon: Icon(Icons.photo_album_outlined), label: '추억'),
          NavigationDestination(icon: Icon(Icons.auto_stories_outlined), label: '위로'),
          NavigationDestination(icon: Icon(Icons.favorite_outline_rounded), label: '기록'),
        ],
      ),
    );
  }
}
