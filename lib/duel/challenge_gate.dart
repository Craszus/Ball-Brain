import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../club/club_api.dart';
import '../services/push.dart';
import '../services/cloud.dart';
import 'challenge_alerts.dart';
import 'duel_api.dart';
import 'duel_prefs.dart';
import 'duel_screen.dart';
import 'duel_sync.dart';
import '../services/visibility.dart';
import '../services/profile.dart';
import '../ui/snack.dart';
import 'challenge_card.dart';

/// «Du er utfordret»-vinduet: [names] er de som venter på svar fra deg.
Future<String?> showChallengeDialog(BuildContext context, List<String> names,
    {String? opponentId, Avatar? me}) {
  return showDialog<String>(
    context: context,
    builder: (ctx) => ChallengeCard(
      title: 'Du er utfordret!',
      message: '${names.take(3).join(', ')} har utfordret deg til 1v1.',
      opponent: names.isEmpty ? '?' : names.first,
      opponentId: opponentId,
      me: me,
      actionLabel: 'Spill nå',
      onAction: () => Navigator.pop(ctx, 'play'),
      secondary: [
        ('Senere', () => Navigator.pop(ctx, 'later')),
        ('Avslå', () => Navigator.pop(ctx, 'decline')),
      ],
    ),
  );
}

/// «Motstanderen er klar»-vinduet: den andre sitter i ventesalen.
Future<bool> showReadyDialog(BuildContext context, String name,
    {String? opponentId, Avatar? me}) async {
  final join = await showDialog<bool>(
    context: context,
    builder: (ctx) => ChallengeCard(
      title: '$name er klar!',
      art: kickoffArt,
      message: 'Vil du starte duellen sammen nå?',
      opponent: name,
      opponentId: opponentId,
      me: me,
      actionLabel: 'Bli med nå',
      onAction: () => Navigator.pop(ctx, true),
      secondary: [('Senere', () => Navigator.pop(ctx, false))],
    ),
  );
  return join == true;
}

/// Legges rundt hovedmenyen: sjekker ved oppstart om noen har utfordret deg (dialog), og gir
/// beskjed når det skjer noe mens appen er åpen (ny utfordring, eller resultatet er klart).
class ChallengeGate extends ConsumerStatefulWidget {
  const ChallengeGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ChallengeGate> createState() => _ChallengeGateState();
}

class _ChallengeGateState extends ConsumerState<ChallengeGate> with WidgetsBindingObserver {
  static bool _shownThisStart = false;

  void Function()? _unwatch;
  Timer? _debounce;
  Timer? _poll; // reserve hvis sanntidsvarslingen ikke kommer fram
  final Set<String> _known = {}; // innkommende vi allerede har sagt fra om
  final Set<String> _announced = {}; // resultater/avslag vi allerede har sagt fra om
  final Set<String> _waiting = {}; // motstandere som venter, og som vi har sagt fra om
  bool _primed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _start();
    Push.start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _debounce?.cancel();
    _poll?.cancel();
    _unwatch?.call();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _primed) _check();
  }

  Future<void> _start() async {
    final c = Cloud.client;
    if (c == null) return;
    await Cloud.ensureSignedIn();
    final me = c.auth.currentUser?.id;
    if (me == null || !mounted) return;
    DuelApi.setAcceptsChallenges(await readAcceptsChallenges()); // holder serveren i synk
    _unwatch = DuelApi.watchMine(me, () {
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 500), _check);
    });
    await _check();
    if (!mounted) return;
    _poll = Timer.periodic(const Duration(seconds: 30), (_) {
      if (appVisible()) _check();
    });
  }

  Future<void> _check() async {
    List<DuelListItem> items;
    try {
      items = await DuelApi.myDuels();
    } catch (_) {
      return;
    }
    if (!mounted) return;
    await recordFinished(ref, items);
    if (!mounted) return;

    final incoming = [for (final i in items) if (i.needsMyAnswer) i];
    ref
        .read(challengeAlertsProvider.notifier)
        .setIncoming([for (final i in incoming) i.opponent]);
    _checkClubs();
    // En som venter på meg går foran alt annet
    final ready = [for (final i in items) if (i.oppReady) i];
    _waiting.retainAll([for (final i in ready) i.id]);
    final newReady = [for (final i in ready) if (!_waiting.contains(i.id)) i];
    _waiting.addAll(newReady.map((i) => i.id));
    if (newReady.isNotEmpty) {
      _known.addAll(incoming.map((i) => i.id));
      _primed = true;
      await _offer(newReady.first);
      return;
    }
    final fresh = [for (final i in incoming) if (!_known.contains(i.id)) i];
    _known.addAll(incoming.map((i) => i.id));

    final results = [
      for (final i in items)
        if ((i.isFinished || i.isDeclined) && !_announced.contains(i.id)) i
    ];
    _announced.addAll(results.map((i) => i.id));

    if (!_primed) {
      // Første sjekk etter oppstart: dialog for ventende utfordringer, ingen banner for gammelt
      _primed = true;
      if (incoming.isNotEmpty && !_shownThisStart) {
        _shownThisStart = true;
        await _ask(incoming);
      }
      return;
    }
    if (fresh.isNotEmpty && !_asking && ModalRoute.of(context)?.isCurrent == true) {
      await _ask(fresh);
    } else if (fresh.isNotEmpty) {
      final nav = Navigator.of(context);
      _challengeBanner('${fresh.first.opponent} har utfordret deg til 1v1.',
          () => nav.push(MaterialPageRoute<void>(builder: (_) => const DuelScreen())));
    } else if (results.isNotEmpty && ModalRoute.of(context)?.isCurrent != false) {
      final r = results.first;
      _banner(r.isDeclined ? '${r.opponent} avslo utfordringen.' : 'Resultatet mot ${r.opponent} er klart.');
    }
  }

  /// Klubbkamper klubben min er utfordret til og ikke har svart på.
  Future<void> _checkClubs() async {
    try {
      final games = await ClubApi.games();
      if (!mounted) return;
      ref.read(challengeAlertsProvider.notifier).setClubs(
          games.where((g) => g.status == 'invited' && g.away.mine && !g.home.mine).length);
    } catch (_) {}
  }

  bool _asking = false;

  Future<void> _offer(DuelListItem item) async {
    final nav = Navigator.of(context);
    void join() => nav.push(MaterialPageRoute<void>(builder: (_) => DuelScreen(join: item)));
    if (!_asking && ModalRoute.of(context)?.isCurrent == true) {
      _asking = true;
      final yes = await showReadyDialog(context, item.opponent,
          opponentId: item.opponentId, me: ref.read(profileProvider).avatar);
      _asking = false;
      if (yes && mounted) join();
    } else {
      _challengeBanner('${item.opponent} er klar til duell.', join);
    }
  }

  Future<void> _ask(List<DuelListItem> incoming) async {
    _asking = true;
    final choice = await showChallengeDialog(context, [for (final i in incoming) i.opponent],
        opponentId: incoming.first.opponentId, me: ref.read(profileProvider).avatar);
    _asking = false;
    if (!mounted) return;
    if (choice == 'play') {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const DuelScreen()));
    } else if (choice == 'decline') {
      for (final i in incoming) {
        await DuelApi.decline(i.id);
      }
      await _check();
    }
  }

  void _banner(String text) {
    final nav = Navigator.of(context);
    ScaffoldMessenger.of(context).showSnackBar(appSnack(text,
        onOpen: () => nav.push(MaterialPageRoute<void>(builder: (_) => const DuelScreen()))));
  }

  void _challengeBanner(String text, VoidCallback open) =>
      ScaffoldMessenger.of(context).showSnackBar(challengeSnack(text, onOpen: open));

  @override
  Widget build(BuildContext context) => widget.child;
}
