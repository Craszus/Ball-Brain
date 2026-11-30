import 'dart:math' as math;

import 'package:ball_brain/models/question.dart';
import 'package:ball_brain/quiz/image_sort_screen.dart';
import 'package:ball_brain/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('tre kort beholder riktig innbyrdes rekkefølge, fra start, midt og slutt', () {
    for (final n in [4, 5]) {
      final order = n == 4 ? [2, 0, 3, 1] : [2, 1, 3, 4, 0];
      final q = Question(
          id: 1,
          type: QuestionType.imageSort,
          prompt: 'p',
          options: [for (var i = 0; i < n; i++) 'o$i'],
          correct: order,
          key: 'k');
      final full = [for (final i in order) 'o$i'];
      for (var seed = 0; seed < 50; seed++) {
        final e = threeCards(q, math.Random(seed));
        expect(e.options.length, 3);
        final texts = [for (final i in e.correct as List) e.options[i as int]];
        final places = [for (final t in texts) full.indexOf(t)];
        expect(places, [...places]..sort(), reason: '$n $seed');
        expect(places.toSet().length, 3);
        expect(places.first, lessThan(n ~/ 3));
        expect(places.last, greaterThanOrEqualTo(2 * n ~/ 3));
        expect(e.key, 'k');
      }
    }
  });

  for (final easy in [true, false]) {
    testWidgets(easy ? 'lett runde viser tre kort' : 'vanlig runde viser fire eller fem',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(360, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
          child: MaterialApp(theme: buildTheme(), home: ImageSortScreen(easy: easy))));
      for (var i = 0; i < 20 && find.byType(ReorderableDragStartListener).evaluate().isEmpty; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump();
      }
      final cards = find.byType(ReorderableDragStartListener).evaluate().length;
      expect(cards, easy ? 3 : inInclusiveRange(4, 5));
    });
  }
}
