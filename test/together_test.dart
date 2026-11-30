import 'package:ball_brain/duel/challenge_gate.dart';
import 'package:ball_brain/duel/duel_api.dart';
import 'package:ball_brain/duel/duel_menu.dart';
import 'package:ball_brain/duel/duel_screen.dart';
import 'package:ball_brain/l10n/l10n.dart';
import 'package:ball_brain/ui/theme.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:flutter_test/flutter_test.dart';

DuelListItem duel(String name,
        {bool incoming = true, bool canTogether = true, bool oppReady = false}) =>
    DuelListItem.fromJson({
      'id': name,
      'mode': 'challenge',
      'status': 'active',
      'incoming': incoming,
      'opponent': name,
      'can_together': canTogether,
      'opp_ready': oppReady,
      'expires_ms': DateTime.now().millisecondsSinceEpoch + 3600000 * 20,
    });

Future<List<String>> pumpMenu(WidgetTester tester, List<DuelListItem> items) async {
  tester.view.physicalSize = const Size(360, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final log = <String>[];
  await tester.pumpWidget(MaterialApp(
    theme: buildTheme(),
    home: Scaffold(
      body: DuelMenu(
        items: items,
        friends: const [],
        clubInvites: 0,
        onPlay: (i) => log.add('alene ${i.opponent}'),
        onTogether: (i) => log.add('sammen ${i.opponent}'),
        onDecline: (_) {},
        onRemove: (_) {},
        onQuickMatch: () {},
        onInvite: () {},
        onCode: () {},
        onPlayer: (_, _) {},
        onChallengeFriend: (_) {},
        onHistory: () {},
        onClubs: () {},
      ),
    ),
  ));
  expect(tester.takeException(), isNull);
  return log;
}

void main() {
  test('uten de nye feltene (eldre server) tilbys ikke felles start', () {
    final i = DuelListItem.fromJson({'id': 'x', 'status': 'active', 'incoming': true});
    expect(i.canTogether, isFalse);
    expect(i.oppReady, isFalse);
  });

  testWidgets('mottakeren kan godta og spille sammen, eller spille alene', (tester) async {
    final log = await pumpMenu(tester, [duel('Kari')]);
    await tester.tap(find.text('Godta og spill sammen'));
    await tester.tap(find.text('Spill alene nå'));
    expect(log, ['sammen Kari', 'alene Kari']);
  });

  testWidgets('utfordreren ser øverst at den andre er klar, og blir med', (tester) async {
    final log =
        await pumpMenu(tester, [duel('Per'), duel('Eva', incoming: false, oppReady: true)]);
    expect(find.text('Klar til avspark!'), findsOneWidget);
    expect(find.text('Eva er klar nå!'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Eva er klar nå!')).dy,
        lessThan(tester.getTopLeft(find.text('Per utfordrer deg')).dy));
    await tester.tap(find.text('Bli med nå'));
    expect(log, ['sammen Eva']);
  });

  testWidgets('utfordreren velger mellom sammen og alene', (tester) async {
    final log = await pumpMenu(tester, [duel('Ola', incoming: false)]);
    await tester.tap(find.text('Spill'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Spill sammen'));
    await tester.pumpAndSettle();
    expect(log, ['sammen Ola']);
  });

  testWidgets('har den andre alt spilt, spiller man rett og slett', (tester) async {
    final log = await pumpMenu(tester, [duel('Ola', canTogether: false)]);
    expect(find.text('Godta og spill sammen'), findsNothing);
    await tester.tap(find.text('Spill nå'));
    expect(log, ['alene Ola']);
  });

  testWidgets('varselet om at motstanderen er klar', (tester) async {
    bool? joined;
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(),
      home: Builder(
        builder: (ctx) => Scaffold(
          body: TextButton(
            onPressed: () async => joined = await showReadyDialog(ctx, 'Kari'),
            child: const Text('åpne'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('åpne'));
    await tester.pumpAndSettle();
    expect(find.text('Kari er klar!'), findsOneWidget);
    await tester.tap(find.text('Bli med nå'));
    await tester.pumpAndSettle();
    expect(joined, isTrue);
  });

  test('feilmeldingen når den andre har startet', () {
    expect(duelError('opp_started'), isNot(duelError('offline')));
  });
}
