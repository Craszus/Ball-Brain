import 'package:ball_brain/home_screen.dart';
import 'package:ball_brain/models/question.dart';
import 'package:ball_brain/quiz/quiz_controller.dart';
import 'package:ball_brain/services/feedback.dart';
import 'package:ball_brain/services/test_mode.dart';
import 'package:ball_brain/ui/football.dart';
import 'package:ball_brain/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Silent extends FeedbackService {
  _Silent(super.ref);
  @override
  Future<void> play(Effect effect) async {}
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final allowed in [true, false]) {
    testWidgets('15 trykk på ballen ${allowed ? 'slår på testmodus' : 'gjør ingenting ellers'}',
        (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        overrides: [testModeAllowedProvider.overrideWithValue(allowed)],
        child: MaterialApp(theme: buildTheme(), home: const HomeScreen()),
      ));
      // logoen har ingen høyde før bildet er lest inn
      await tester.runAsync(() => precacheImage(const AssetImage('assets/brand/logo_mark.png'),
          tester.element(find.byType(BrandMark))));
      await tester.pump(const Duration(seconds: 1));
      for (var i = 0; i < 14; i++) {
        await tester.tap(find.byType(BrandMark));
      }
      await tester.pump();
      expect(find.text('TESTMODUS: alt blir riktig'), findsNothing);
      await tester.tap(find.byType(BrandMark));
      await tester.pump();
      expect(find.text('TESTMODUS: alt blir riktig'), allowed ? findsOneWidget : findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  }

  test('i testmodus teller et feil svar som riktig', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final c = ProviderContainer(
        overrides: [feedbackProvider.overrideWith(_Silent.new)]);
    addTearDown(c.dispose);
    c.listen(quizControllerProvider, (_, _) {});
    c.read(testModeProvider.notifier).toggle();
    while (c.read(quizControllerProvider).loading) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    final Question q = c.read(quizControllerProvider).current!;
    final wrong = List.generate(q.options.length, (i) => i).firstWhere((i) => !q.isCorrect(i));
    c.read(quizControllerProvider.notifier).answer(wrong);
    final s = c.read(quizControllerProvider);
    expect(s.lastAnswerCorrect, isTrue);
    expect(q.isCorrect(s.picked!), isTrue);
    expect(s.score, greaterThan(0));
  });
}
