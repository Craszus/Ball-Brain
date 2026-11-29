import 'package:ball_brain/l10n/l10n.dart';
import 'package:ball_brain/profile_screen.dart';
import 'package:ball_brain/services/stats.dart';
import 'package:ball_brain/ui/theme.dart';
import 'package:ball_brain/ui/trophy_celebration.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Trophy trophy(String id) => trophies.firstWhere((t) => t.id == id);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  Future<ProviderContainer> open(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(360, 640); // liten telefon
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: MaterialApp(theme: buildTheme(), home: home)));
    await tester.pump();
    return container;
  }

  test('1v1 og nye runder legger pokaler i køen, og den tømmes bare én gang', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final stats = c.read(statsProvider.notifier);
    await stats.recordPvp(won: true);
    final queue = c.read(trophyQueueProvider.notifier);
    expect(queue.take().map((t) => t.id), containsAll(['pvp_first', 'pvp_win']));
    expect(queue.take(), isEmpty);
    await stats.record('rules_quiz', 5);
    expect(c.read(trophyQueueProvider).map((t) => t.id), contains('first_game'));
  });

  testWidgets('hver pokal får sitt eget kort etter resultatet', (tester) async {
    final c = await open(tester,
        Scaffold(body: ResultPanel(score: 5, note: 'test', onAgain: () {})));
    c.read(trophyQueueProvider.notifier).add([trophy('first_game'), trophy('pvp_win')]);
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('NY POKAL!'), findsOneWidget);
    expect(find.text('Første kamp'), findsOneWidget);
    expect(find.text('BRONSEPOKAL'), findsOneWidget);
    expect(find.text('1 av 2'), findsOneWidget);
    expect(find.text('Første seier'), findsNothing);

    await tester.ensureVisible(find.text('Neste pokal'));
    await tester.tap(find.text('Neste pokal'));
    await settle(tester);
    expect(find.text('Første seier'), findsOneWidget);
    expect(find.text('SØLVPOKAL'), findsOneWidget);

    await tester.ensureVisible(find.text('Fortsett'));
    await tester.tap(find.text('Fortsett'));
    await settle(tester);
    expect(find.text('NY POKAL!'), findsNothing);
    expect(c.read(trophyQueueProvider), isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('ingen feiring midt i en kamp, den kommer når kampen er ferdig', (tester) async {
    var playing = true;
    late StateSetter set;
    final c = await open(tester, StatefulBuilder(builder: (_, s) {
      set = s;
      return TrophyWatcher(enabled: !playing, child: const Scaffold(body: Text('kamp')));
    }));
    c.read(trophyQueueProvider.notifier).add([trophy('first_game')]);
    await settle(tester);
    expect(find.text('NY POKAL!'), findsNothing);
    set(() => playing = false);
    await settle(tester);
    expect(find.text('NY POKAL!'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('mange pokaler kan hoppes over', (tester) async {
    final c = await open(tester, const TrophyWatcher(child: Scaffold(body: Text('hjem'))));
    c
        .read(trophyQueueProvider.notifier)
        .add([trophy('first_game'), trophy('pvp_first'), trophy('pvp_win')]);
    await settle(tester);
    await tester.ensureVisible(find.text('Hopp over alle'));
    await tester.tap(find.text('Hopp over alle'));
    await settle(tester);
    expect(find.text('NY POKAL!'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
