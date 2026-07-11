import 'package:flutter/material.dart';

import 'dev/dev_config.dart';
import 'screens/main_shell.dart';
import 'screens/memorial_onboarding_screen.dart';
import 'services/corgi_image_cache.dart';
import 'services/pet_controller.dart';

void main() {
  runApp(const PetAgainApp());
}

class PetAgainApp extends StatelessWidget {
  const PetAgainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pet Again',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF8A65),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFFF8F0),
        snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: const Color(0xFFFFFBF7),
          indicatorColor: const Color(0xFFE8F5E9),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? const Color(0xFF43A047) : const Color(0xFF8D6E63),
            );
          }),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return IconThemeData(
              color: selected ? const Color(0xFF43A047) : const Color(0xFF8D6E63),
            );
          }),
        ),
      ),
      home: const AppRoot(),
    );
  }
}

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  late final PetController _controller;
  bool _ready = false;
  bool _showOnboarding = true;

  @override
  void initState() {
    super.initState();
    _controller = PetController();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await _controller.initializeFromStorage();
    if (DevConfig.shouldAutoSeed && !_controller.isOnboarded) {
      await _controller.seedSampleData();
    }
    if (!mounted) return;
    setState(() {
      _showOnboarding = !_controller.isOnboarded;
      _ready = true;
    });
    // 첫 화면 표시 후 백그라운드에서 스프라이트 선로딩
    CorgiImageCache.preloadAll();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('🌈', style: TextStyle(fontSize: 48)),
              SizedBox(height: 12),
              CircularProgressIndicator(color: Color(0xFFFF8A65)),
            ],
          ),
        ),
      );
    }

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        Widget child = _showOnboarding
            ? MemorialOnboardingScreen(
                controller: _controller,
                onComplete: () => setState(() => _showOnboarding = false),
              )
            : MainShell(controller: _controller);

        final mq = MediaQuery.of(context);
        final baseScale = mq.textScaler.scale(1);
        child = MediaQuery(
          data: mq.copyWith(
            textScaler: TextScaler.linear(
              baseScale * (_controller.largeTextMode ? 1.22 : 1.0),
            ),
          ),
          child: child,
        );

        if (_controller.highContrastMode) {
          child = Theme(
            data: Theme.of(context).copyWith(
              textTheme: Theme.of(context).textTheme.apply(
                    bodyColor: const Color(0xFF3E2723),
                    displayColor: const Color(0xFF3E2723),
                  ),
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF5D4037),
                brightness: Brightness.light,
                primary: const Color(0xFF4E342E),
                onSurface: const Color(0xFF3E2723),
              ),
            ),
            child: child,
          );
        }

        return child;
      },
    );
  }
}
