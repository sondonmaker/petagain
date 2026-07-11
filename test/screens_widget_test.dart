import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:petagain/dev/dev_config.dart';
import 'package:petagain/main.dart';
import 'package:petagain/models/letter_category.dart';
import 'package:petagain/screens/comfort_words_screen.dart';
import 'package:petagain/screens/journey_screen.dart';
import 'package:petagain/screens/letters_screen.dart';
import 'package:petagain/screens/main_shell.dart';
import 'package:petagain/screens/memories_screen.dart';

import 'helpers/fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    DevConfig.autoSeedSampleData = false;
  });

  group('App bootstrap', () {
    testWidgets('new user sees onboarding', (tester) async {
      await tester.pumpWidget(const PetAgainApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Pet Again'), findsOneWidget);
      expect(find.text('다음'), findsOneWidget);
    });

    testWidgets('onboarded user sees main shell tabs', (tester) async {
      final controller = await createOnboardedController();
      try {
        await tester.pumpWidget(
          MaterialApp(home: MainShell(controller: controller)),
        );
        await tester.pump();

        expect(find.byType(NavigationBar), findsOneWidget);
        expect(find.text('홈'), findsOneWidget);
        expect(find.text('추억'), findsOneWidget);
        expect(find.text('위로'), findsOneWidget);
        expect(find.text('기록'), findsOneWidget);
      } finally {
        controller.dispose();
      }
    });
  });

  group('Letters screen', () {
    testWidgets('shows title and category filters', (tester) async {
      final controller = await createOnboardedController();
      try {
        await tester.pumpWidget(
          MaterialApp(home: LettersScreen(controller: controller)),
        );
        await tester.pump();

        expect(find.text('무지개다리 편지'), findsOneWidget);
        expect(find.text('전체'), findsOneWidget);
        expect(find.text('🌙 그리움'), findsOneWidget);
      } finally {
        controller.dispose();
      }
    });

    testWidgets('filter chip narrows list', (tester) async {
      final controller = await createOnboardedController();
      try {
        await controller.deliverLetter('그리움 편지', category: LetterCategory.longing);
        await controller.deliverLetter('일상 편지', category: LetterCategory.daily);
        controller.clearComfortReply();

        await tester.pumpWidget(
          MaterialApp(home: LettersScreen(controller: controller)),
        );
        await tester.pump();

        expect(find.text('그리움 편지'), findsOneWidget);
        expect(find.text('일상 편지'), findsOneWidget);

        await tester.tap(find.text('🌙 그리움'));
        await tester.pump();

        expect(find.text('그리움 편지'), findsOneWidget);
        expect(find.text('일상 편지'), findsNothing);
      } finally {
        controller.dispose();
      }
    });
  });

  group('Memories screen', () {
    testWidgets('shows archive and empty state', (tester) async {
      final controller = await createOnboardedController(
        memorialStory: '추억 한 줄',
        favoriteWalkSpot: '한강',
      );
      try {
        await tester.pumpWidget(
          MaterialApp(home: MemoriesScreen(controller: controller)),
        );
        await tester.pump();

        expect(find.text('추억 아카이브'), findsOneWidget);
        expect(find.text('추억 한 줄'), findsOneWidget);
        expect(find.textContaining('한강'), findsOneWidget);
        expect(find.textContaining('소중한 추억을 남겨보세요'), findsOneWidget);
      } finally {
        controller.dispose();
      }
    });

    testWidgets('lists memories in timeline', (tester) async {
      final controller = await createOnboardedController();
      try {
        await controller.addMemory(title: '첫 산책', content: '꼬리 흔들기');

        await tester.pumpWidget(
          MaterialApp(home: MemoriesScreen(controller: controller)),
        );
        await tester.pump();

        expect(find.text('첫 산책'), findsOneWidget);
        expect(find.text('꼬리 흔들기'), findsOneWidget);
      } finally {
        controller.dispose();
      }
    });
  });

  group('Journey screen', () {
    testWidgets('shows healing sections', (tester) async {
      final controller = await createOnboardedController();
      try {
        tester.view.physicalSize = const Size(400, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(
          MaterialApp(home: JourneyScreen(controller: controller)),
        );
        await tester.pump();

        expect(find.text('마음 기록'), findsWidgets);
        expect(find.text('오늘의 마음'), findsOneWidget);
        expect(find.text('최근 7일 마음 흐름'), findsOneWidget);
        expect(find.textContaining('함께 지나온 날'), findsOneWidget);
        expect(find.textContaining('앞으로 만날 수 있는 순간'), findsOneWidget);
        expect(find.text('남겨둔 것들'), findsOneWidget);
        expect(find.textContaining('재애도도 괜찮아요'), findsOneWidget);
      } finally {
        controller.dispose();
      }
    });

    testWidgets('check-in button enabled when not checked in', (tester) async {
      final controller = await createOnboardedController();
      try {
        await tester.pumpWidget(
          MaterialApp(home: JourneyScreen(controller: controller)),
        );
        await tester.pump();

        expect(find.widgetWithText(FilledButton, '마음 남기기'), findsOneWidget);
      } finally {
        controller.dispose();
      }
    });
  });

  group('Comfort words screen', () {
    testWidgets('shows wisdom library and category filters', (tester) async {
      final controller = await createOnboardedController();
      try {
        await tester.pumpWidget(
          MaterialApp(home: ComfortWordsScreen(controller: controller)),
        );
        await tester.pump();

        expect(find.text('위로의 말 모음집'), findsOneWidget);
        expect(find.text('오늘의 위로'), findsOneWidget);
        expect(find.textContaining('떠날 때'), findsOneWidget);
        expect(find.text('떠나는 순간, 가족을 걱정해요'), findsOneWidget);
      } finally {
        controller.dispose();
      }
    });
  });

  group('Comfort reply wiring', () {
    testWidgets('controller schedules delayed reply after letter', (tester) async {
      final controller = await createOnboardedController();
      try {
        await controller.deliverLetter('테스트', category: LetterCategory.gratitude);
        expect(controller.lastComfortReply, isNull);
        expect(controller.pendingMessengerReplies, isNotEmpty);
        final pending = controller.pendingMessengerReplies.first;
        controller.processDueMessengerReplies(
          pending.deliverAt.add(const Duration(seconds: 1)),
        );
        expect(controller.lastComfortReply, isNotNull);
        expect(controller.unreadMessengerReplies, isNotEmpty);
      } finally {
        controller.dispose();
      }
    });
  });
}
