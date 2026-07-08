import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petagain/models/corgi_animation_config.dart';
import 'package:petagain/models/dog_state.dart';
import 'package:petagain/widgets/sprite_sheet_animation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('CorgiSprite loads strip asset without error placeholder', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: const Color(0xFF81C784),
          body: Center(
            child: CorgiSprite(
              config: CorgiAnimationConfig.forState(DogState.idle),
              variant: CorgiVariant.withTail,
              scale: 4,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(CustomPaint), findsWidgets);
    expect(find.byIcon(Icons.pets), findsNothing);
  });

  testWidgets('SpriteSheetAnimation advances frames over time', (tester) async {
    final key = GlobalKey<SpriteSheetAnimationState>();

    await tester.pumpWidget(
      MaterialApp(
        home: SpriteSheetAnimation(
          key: key,
          imagePath: CorgiAnimationConfig.forState(DogState.idle)
              .imagePath(CorgiVariant.withTail),
          frames: 5,
          frameWidth: 32,
          frameHeight: 28,
          duration: const Duration(milliseconds: 500),
          loop: true,
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    final frame0 = key.currentState!.currentFrame;

    await tester.pump(const Duration(milliseconds: 200));
    final frame1 = key.currentState!.currentFrame;

    expect(frame0, isNot(equals(frame1)));
  });
}
