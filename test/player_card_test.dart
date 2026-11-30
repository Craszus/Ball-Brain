import 'package:ball_brain/duel/friends_api.dart';
import 'package:ball_brain/duel/player_sheet.dart';
import 'package:ball_brain/l10n/l10n.dart';
import 'package:ball_brain/services/player_card.dart';
import 'package:ball_brain/services/profile.dart';
import 'package:ball_brain/services/stats.dart';
import 'package:ball_brain/ui/avatar_view.dart';
import 'package:ball_brain/ui/card_sync.dart';
import 'package:ball_brain/ui/theme.dart';
import 'package:ball_brain/ui/trophy_badge.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeCards extends PlayerCardsApi {
  FakeCards([this.card]);
  final PlayerCard? card;
  final sent = <Map<String, Object?>>[];

  @override
  Future<PlayerCard?> get(String userId) async => card;

  @override
  Future<bool> push(Map<String, Object?> c) async {
    sent.add(c);
    return true;
  }
}

class NoFriends extends FriendsApi {
  @override
  Future<List<Friend>?> list() async => const [];
}

Map<String, dynamic> server({Object? card, bool me = false, bool challenge = false}) => {
      'name': 'Kari',
      'country': 'NO',
      'card': card,
      'me': me,
      'points': 420,
      'duels': 5,
      'wins': 3,
      'accepts': true,
      'can_challenge': challenge,
      'can_add': challenge,
    };

void main() {
  test('kortet jeg sender har avatar, XP og troféene mine', () {
    const profile = Profile(avatar: Avatar(number: 7, art: 'assets/avatars/avatar_03.png'));
    final c = buildCard(profile, const Stats(games: 1, totalPoints: 130));
    expect(c['xp'], 130);
    expect((c['avatar'] as Map)['art'], 'assets/avatars/avatar_03.png');
    expect(c['trophies'], containsAll(['first_game', 'points_100']));
  });

  test('ugyldige verdier fra andre telefoner stoppes', () {
    final c = PlayerCard.fromJson(server(card: {
      'xp': -5,
      'avatar': {'skin': 99, 'number': 1000, 'art': '../../hemmelig.png'},
      'trophies': ['first_game', 3, 'finnes_ikke'],
    }));
    expect(c.xp, 0);
    expect(c.avatar!.art, isNull);
    expect(c.avatar!.number, 99);
    expect(c.avatar!.skin, const Avatar().skin);
    expect(c.earned.map((t) => t.id), ['first_game']);
    expect(PlayerCard.fromJson(server()).avatar, isNull);
  });

  Future<void> open(WidgetTester tester, PlayerCard card) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(),
      home: Scaffold(
        body: Builder(
          builder: (ctx) => TextButton(
            onPressed: () => showPlayerSheet(ctx,
                userId: 'u', name: 'Kari', friends: NoFriends(), cards: FakeCards(card)),
            child: const Text('åpne'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('åpne'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  testWidgets('spillerkortet viser avatar, nivå og troféer; fremmede kan ikke utfordres',
      (tester) async {
    await open(
        tester,
        PlayerCard.fromJson(server(card: {
          'xp': 600,
          'avatar': {'number': 7},
          'trophies': ['first_game', 'pvp_win'],
        })));
    expect(tester.takeException(), isNull);
    expect(find.byType(AvatarView), findsOneWidget);
    expect(find.text('600 XP'), findsOneWidget);
    expect(find.text('420'), findsOneWidget);
    expect(find.text('3/5'), findsOneWidget);
    expect(find.text('Utfordre til 1v1'), findsNothing);
    expect(find.text('Legg til som venn'), findsNothing);
    expect(find.textContaining('Dere må dele en klubb'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('bare tre pokaler vises til man trykker på pilen', (tester) async {
    await open(
        tester,
        PlayerCard.fromJson(server(card: {
          'xp': 600,
          'avatar': {'number': 7},
          'trophies': ['first_game', 'pvp_win', 'points_100', 'regular_10', 'veteran_50'],
        })));
    expect(find.byType(TrophyBadge), findsNWidgets(3));
    await tester.tap(find.text('Vis alle 5 troféer'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(TrophyBadge), findsNWidgets(5));
    await tester.ensureVisible(find.text('Vis færre'));
    await tester.pump();
    await tester.tap(find.text('Vis færre'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(TrophyBadge), findsNWidgets(3));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('klubbkamerat kan utfordres, også uten opplastet avatar', (tester) async {
    await open(tester, PlayerCard.fromJson(server(challenge: true)));
    expect(find.text('Utfordre til 1v1'), findsOneWidget);
    expect(find.text('Legg til som venn'), findsOneWidget);
    expect(find.textContaining('oppdatert appen'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('kortet sendes når noe er endret, og bare én gang', (tester) async {
    SharedPreferences.setMockInitialValues({});
    ProfileController.preloaded = const Profile(saved: true);
    addTearDown(() => ProfileController.preloaded = null);
    final api = FakeCards();
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(home: CardSync(api: api, child: const SizedBox()))));
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 5));
    expect(api.sent.length, 1);
    await tester.runAsync(() => container.read(statsProvider.notifier).record('geo', 12));
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    expect(api.sent.length, 2);
    expect(api.sent.last['xp'], 12);
  });
}
