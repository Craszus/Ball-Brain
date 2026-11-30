import 'package:ball_brain/duel/duel_api.dart';
import 'package:ball_brain/duel/duel_menu.dart';
import 'package:ball_brain/duel/friends_api.dart';
import 'package:ball_brain/duel/player_sheet.dart';
import 'package:ball_brain/l10n/l10n.dart';
import 'package:ball_brain/ui/theme.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:flutter_test/flutter_test.dart';

DuelListItem duel(String id, String name, {bool incoming = true, bool myDone = false}) =>
    DuelListItem.fromJson({
      'id': id,
      'mode': 'challenge',
      'status': 'active',
      'incoming': incoming,
      'opponent': name,
      'opponent_id': 'id-$name',
      'my_score': 40,
      'their_score': 0,
      'my_done': myDone,
      'their_done': false,
      'expires_ms': DateTime.now().millisecondsSinceEpoch + 3600000 * 20,
    });

class FakeFriends extends FriendsApi {
  FakeFriends(this.friends);
  List<Friend> friends;

  @override
  Future<List<Friend>?> list() async => friends;

  @override
  Future<bool> add(String userId) async {
    friends = [...friends, Friend(id: userId, name: 'Ola')];
    return true;
  }

  @override
  Future<bool> remove(String userId) async {
    friends = [for (final f in friends) if (f.id != userId) f];
    return true;
  }
}

void main() {
  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(360, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('en utfordring kan både spilles og avslås, og knappene får plass', (tester) async {
    phone(tester);
    final played = <String>[];
    final declined = <String>[];
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(),
      home: Scaffold(
        body: DuelMenu(
          items: [
            duel('1', 'Kari'),
            duel('2', 'Per', incoming: false),
            duel('3', 'Eva', myDone: true),
          ],
          friends: const [Friend(id: 'id-Ola', name: 'Ola', wins: 2, losses: 1)],
          clubInvites: 0,
          onPlay: (i) => played.add(i.opponent),
          onTogether: (_) {},
          onDecline: (i) => declined.add(i.opponent),
          onRemove: (_) {},
          onQuickMatch: () {},
          onInvite: () {},
          onCode: () {},
          onPlayer: (_, _) {},
          onChallengeFriend: (f) => played.add(f.name),
          onHistory: () {},
          onClubs: () {},
        ),
      ),
    ));
    expect(tester.takeException(), isNull);
    expect(find.text('Kari utfordrer deg'), findsOneWidget);
    await tester.tap(find.text('Spill nå'));
    await tester.tap(find.text('Spill'));
    await tester.tap(find.text('Utfordre'));
    await tester.tap(find.text('Avslå'));
    expect(played, ['Kari', 'Per', 'Ola']);
    expect(declined, ['Kari']);
    expect(find.text('Venter på Eva'), findsOneWidget);
  });

  testWidgets('trykk på et navn: utfordre og legge til som venn', (tester) async {
    phone(tester);
    final challenged = <String>[];
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(),
      home: Scaffold(
        body: Builder(
          builder: (ctx) => TextButton(
            onPressed: () => showPlayerSheet(ctx,
                userId: 'id-Ola',
                name: 'Ola',
                friends: FakeFriends([]),
                challenge: (id) async => challenged.add(id)),
            child: const Text('åpne'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('åpne'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Legg til som venn'));
    await tester.pumpAndSettle();
    expect(find.text('Fjern fra venner'), findsOneWidget);
    await tester.tap(find.text('Utfordre til 1v1'));
    await tester.pumpAndSettle();
    expect(challenged, ['id-Ola']);
    expect(find.text('Utfordring sendt til Ola.'), findsOneWidget);
  });
}
