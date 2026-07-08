import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:petagain/dev/dev_config.dart';
import 'package:petagain/main.dart';
import 'package:petagain/services/pet_controller.dart';
import 'package:petagain/services/pet_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    DevConfig.autoSeedSampleData = false;
  });

  testWidgets('shows memorial onboarding for new users', (tester) async {
    await tester.pumpWidget(const PetAgainApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('함께 시작하기'), findsNothing);
    expect(find.text('다음'), findsOneWidget);
    expect(find.text('Pet Again'), findsOneWidget);
  });

  testWidgets('name step enables next button when name is entered', (tester) async {
    await tester.pumpWidget(const PetAgainApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('다음'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(TextField), findsOneWidget);
    var button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);

    await tester.enterText(find.byType(TextField), '몽이');
    await tester.pump();

    button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNotNull);
  });

  testWidgets('main data loads for onboarded memorial users', (tester) async {
    final controller = PetController(storage: PetStorage());
    await controller.completeMemorialOnboarding(
      petName: '몽이',
      birthDate: DateTime(2020, 1, 1),
      passedDate: DateTime(2024, 6, 1),
    );
    expect(controller.petName, '몽이');
    expect(controller.daysLivedTogether, greaterThan(0));
    expect(controller.letters, isEmpty);
    controller.dispose();
  });
}
