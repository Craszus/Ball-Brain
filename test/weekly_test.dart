import 'package:ball_brain/l10n/l10n.dart';
import 'package:ball_brain/services/feedback.dart';
import 'package:ball_brain/services/weekly.dart';
import 'package:ball_brain/ui/event_tile.dart';
import 'package:ball_brain/ui/theme.dart';
import 'package:ball_brain/weekly/weekly_screen.dart';
import 'package:ball_brain/weekly/weekly_strip.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _q = [
  WeeklyQuestion(
      idx: 0,
      promptNb: 'Første?',
      promptEn: 'First?',
      optionsNb: ['a', 'b', 'c', 'd'],
      optionsEn: ['a', 'b', 'c', 'd']),
  WeeklyQuestion(
      idx: 1,
      promptNb: 'Andre?',
      promptEn: 'Second?',
      optionsNb: ['e', 'f', 'g', 'h'],
      optionsEn: ['e', 'f', 'g', 'h']),
];

class FakeWeekly extends WeeklyApi {
  FakeWeekly(this.current);
  WeeklyStatus current;
  final answers = <int?>[];

  @override
  Future<WeeklyStatus?> status() async => current;

  @override
  Future<WeeklyRound?> start() async => const WeeklyRound(questions: _q);

  @override
  Future<WeeklyResult?> answer(int idx, int? choice) async {
    answers.add(choice);
    return WeeklyResult(correct: choice == 1, right: 1);
  }

  @override
  Future<List<WeeklyRow>?> board(String scope) async => const [
        WeeklyRow(rank: 1, userId: '', username: 'Kari', correct: 2, ms: 12000, isMe: false)
      ];
}

const _open = WeeklyStatus(enabled: true, open: true, total: 2);

class _Silent extends FeedbackService {
  _Silent(super.ref);
  @override
  Future<void> play(Effect effect) async {}
}

Widget app(Widget home) => ProviderScope(
    overrides: [feedbackProvider.overrideWith(_Silent.new)],
    child: MaterialApp(theme: buildTheme(), home: Scaffold(body: home)));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('avslått eller uten åpen quiz vises ingenting', (tester) async {
    for (final s in const [
      WeeklyStatus(),
      WeeklyStatus(enabled: true),
      WeeklyStatus(enabled: false, open: true, total: 10),
    ]) {
      await tester.pumpWidget(app(WeeklyStrip(key: UniqueKey(), api: FakeWeekly(s))));
      await tester.pumpAndSettle();
      expect(find.text('Ukas quiz'), findsNothing);
    }
  });

  testWidgets('åpen quiz vises, og ferdig viser resultatet', (tester) async {
    await tester.pumpWidget(app(WeeklyStrip(api: FakeWeekly(_open))));
    await tester.pumpAndSettle();
    expect(find.text('Ukas quiz'), findsOneWidget);
    expect(find.text('Spill'), findsNothing); // uspilt: bare gullgløden
    await tester.pumpWidget(app(WeeklyStrip(
        key: UniqueKey(),
        api: FakeWeekly(const WeeklyStatus(
            enabled: true, open: true, total: 10, correct: 7, started: true, finished: true)))));
    await tester.pumpAndSettle();
    expect(find.text('7/10'), findsOneWidget);
  });

  testWidgets('to ruter side om side, og én bred når ukas quiz er skjult', (tester) async {
    EventTile daily() => EventTile(
        icon: Icons.today, title: 'Dagens utfordring', status: '', done: false, onTap: () {});
    await tester.pumpWidget(app(WeeklyStrip(api: FakeWeekly(_open), leading: daily())));
    await tester.pumpAndSettle();
    final left = tester.getCenter(find.text('Dagens utfordring'));
    final right = tester.getCenter(find.text('Ukas quiz'));
    expect(left.dy, closeTo(right.dy, 1));
    expect(left.dx, lessThan(right.dx));
    await tester.pumpWidget(app(
        WeeklyStrip(key: UniqueKey(), api: FakeWeekly(const WeeklyStatus()), leading: daily())));
    await tester.pumpAndSettle();
    expect(tester.widget<EventTile>(find.byType(EventTile)).wide, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('en runde: svar, tiden går ut, så resultat og rangering', (tester) async {
    tester.view.physicalSize = const Size(360, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final api = FakeWeekly(_open);
    await tester.pumpWidget(app(WeeklyScreen(api: api)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Første?'), findsOneWidget);
    await tester.tap(find.text('b'));
    await tester.pump();
    await tester.tap(find.text('c')); // et trykk til teller ikke
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Andre?'), findsOneWidget);
    expect(api.answers, [1]);
    await tester.tap(find.text('e'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pump(const Duration(seconds: 1));
    expect(api.answers, [1, 0]);
    expect(find.text('1/2'), findsOneWidget);
    expect(find.text('Kari'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('svensker og dansker får norsk, andre engelsk', () {
    L10n.setData('sv', {});
    expect(_q.first.prompt, 'Første?');
    L10n.setData('de', {});
    expect(_q.first.prompt, 'First?');
    L10n.setData('nb', {});
  });
}
