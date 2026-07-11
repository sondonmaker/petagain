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

class _MainShellState extends State<MainShell> {
  int _index = 0;
  bool _dialogScheduled = false;
  bool _dialogVisible = false;

  @override
  void initState() {
    super.initState();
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

  @override
  void dispose() {
    widget.controller.removeListener(_scheduleDialogs);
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
      body: IndexedStack(index: _index, children: tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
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
