import 'dart:async';

import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../groups_view.dart' show GroupsView;
import '../l10n/l10n.dart';
import '../ui/answer_button.dart' show shortScreen;
import '../party/quiz_night_screen.dart';
import '../party/quiz_night_api.dart';
import '../services/feedback.dart';
import '../services/profile.dart';
import '../ui/football.dart';
import '../ui/gold_button.dart';
import '../ui/icon_tile.dart';
import '../ui/theme.dart';
import '../ui/trophy_celebration.dart';
import 'duel_api.dart';
import 'duel_history.dart';
import 'duel_menu.dart';
import 'friends_api.dart';
import 'player_sheet.dart';
import 'challenge_alerts.dart';
import 'duel_sync.dart';
import '../services/visibility.dart';
import '../ui/snack.dart';

const _secondsPerQuestion = 15;

enum _Phase { menu, joining, lobby, countdown, play, waitOpp, done }

String duelError(String key) => switch (key) {
      'not_found' => 'Fant ingen kamp med den koden.',
      'own_duel' => 'Du kan ikke bli med i din egen kamp.',
      'daily_limit' => 'Du har spilt maks antall oppgjør i dag.',
      'no_profile' => 'Lagre profilen din først.',
      'cancelled' => 'Kampen ble avbrutt.',
      'self' => 'Du kan ikke utfordre deg selv.',
      'not_shared' => 'Dere må være i samme klubb for å utfordre.',
      'not_accepting' => 'Spilleren tar ikke imot utfordringer.',
      'too_many' => 'Du har allerede fem åpne utfordringer.',
      'already' => 'Du har allerede en åpen utfordring til denne spilleren.',
      'already_played' => 'Du har allerede spilt denne utfordringen.',
      'opp_started' => 'Motstanderen har allerede startet. Spill din runde når du vil.',
      'not_active' => 'Kampen ble avbrutt.',
      _ => 'Krever internett. Sjekk nettet og prøv igjen.',
    };

/// 1v1: to spillere får de samme ti spørsmålene. Serveren styrer tid, poeng og vinner.
class DuelScreen extends ConsumerStatefulWidget {
  const DuelScreen(
      {super.key, this.initialTab = 0, this.friendsApi = const FriendsApi(), this.join});

  /// En utfordring der den andre venter: bli med med en gang skjermen åpnes.
  final DuelListItem? join;

  final FriendsApi friendsApi;

  /// 0 = 1v1, 1 = klubber, 2 = quizkveld.
  final int initialTab;

  @override
  ConsumerState<DuelScreen> createState() => _DuelScreenState();
}

class _DuelScreenState extends ConsumerState<DuelScreen> {
  _Phase _phase = _Phase.menu;
  late int _tab = widget.initialTab; // 0 = 1v1, 1 = klubber, 2 = quizkveld
  DuelSummary? _d;
  List<DuelQuestion> _qs = const [];
  int _qi = 0;
  String? _picked; // valgt tekst ('' = tiden gikk ut)
  DuelAnswerResult? _result;
  int _myScore = 0;
  DateTime _qStart = DateTime.now();
  int _remainingMs = _secondsPerQuestion * 1000;
  bool _answering = false;
  List<DuelListItem> _items = const [];
  Timer? _listTimer;
  List<Friend>? _friends;
  int _listTicks = 0;

  Timer? _ticker;
  Timer? _poll;
  void Function()? _unwatch;
  bool _refreshing = false;

  /// Motstanderen når kampen er en utfordring vi starter samtidig (ellers null).
  String? _together;
  Timer? _heartbeat;
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    _loadList();
    _loadFriends();
    final join = widget.join;
    if (join != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _playTogether(join));
    }
    // Utfordringer kan komme eller bli ferdige mens menyen er åpen
    _listTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (_phase != _Phase.menu || !appVisible()) return;
      _loadList();
      if (++_listTicks % 5 == 0) _loadFriends();
    });
  }

  @override
  void dispose() {
    _listTimer?.cancel();
    final id = _d?.id;
    if (_phase == _Phase.lobby && _together != null && id != null) DuelApi.unready(id);
    _stopAll();
    super.dispose();
  }

  Future<void> _loadList() async {
    try {
      final items = await DuelApi.myDuels();
      if (!mounted) return;
      setState(() => _items = items);
      ref.read(challengeAlertsProvider.notifier).setIncoming(
          [for (final i in items) if (i.needsMyAnswer) i.opponent]);
      await recordFinished(ref, items);
    } on DuelError {
      // uten nett: ingen liste
    }
  }

  Future<void> _loadFriends() async {
    final friends = await widget.friendsApi.list();
    if (mounted) setState(() => _friends = friends);
  }

  Future<void> _player(String userId, String name) async {
    await showPlayerSheet(context, userId: userId, name: name, friends: widget.friendsApi);
    await _loadList();
    await _loadFriends();
  }

  Future<void> _challengeFriend(Friend f) async {
    try {
      await DuelApi.createChallenge(f.id);
      _snack('Utfordring sendt til ${f.name}.');
    } on DuelError catch (e) {
      _snack(duelError(e.key));
    }
    await _loadList();
  }

  /// Spill min runde nå, uten å vente på den andre.
  Future<void> _playChallenge(DuelListItem item) async {
    await _begin(() => DuelApi.startMine(item.id));
  }

  /// Ta imot og start samtidig: går i ventesalen til den andre også er der.
  Future<void> _playTogether(DuelListItem item) async {
    if (!mounted) return;
    _together = item.opponent;
    await _begin(() => DuelApi.ready(item.id));
  }

  Future<void> _beat() async {
    final d = _d;
    if (d == null || _phase != _Phase.lobby || !appVisible()) return;
    try {
      final next = await DuelApi.ready(d.id);
      if (!mounted || _phase != _Phase.lobby || next.startsMs == null) return;
      await _countdown(next);
    } on DuelError catch (e) {
      if (e.key != 'offline' && _phase == _Phase.lobby) _toMenu(e.key);
    }
  }

  /// Ventesalen: slutt å vente og spill alene.
  Future<void> _playAlone() async {
    final id = _d?.id;
    if (id == null) return;
    _stopAll();
    _together = null;
    await _begin(() => DuelApi.startMine(id));
  }

  Future<void> _removeChallenge(DuelListItem item, {bool decline = false}) async {
    // krysset på en pågående kamp er lett å treffe ved et uhell
    if (!decline && item.isActive) {
      final yes = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Avslutte utfordringen?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Avbryt')),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Avslutt')),
          ],
        ),
      );
      if (yes != true) return;
    }
    if (decline) {
      await DuelApi.decline(item.id);
    } else {
      await DuelApi.remove(item.id);
    }
    await _loadList();
  }

  void _stopAll() {
    _ticker?.cancel();
    _poll?.cancel();
    _heartbeat?.cancel();
    _unwatch?.call();
    _ticker = _poll = _heartbeat = null;
    _unwatch = null;
  }

  void _toMenu([String? errorKey]) {
    _stopAll();
    if (!mounted) return;
    setState(() {
      _phase = _Phase.menu;
      _d = null;
      _together = null;
      _qs = const [];
      _qi = 0;
      _picked = null;
      _result = null;
      _myScore = 0;
      _answering = false;
    });
    if (errorKey != null) _snack(duelError(errorKey));
    _loadList();
    _loadFriends();
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(appSnack(text));
  }

  // --- Starte og vente ----------------------------------------------------

  Future<void> _begin(Future<DuelSummary> Function() find) async {
    setState(() => _phase = _Phase.joining);
    try {
      await _enter(await find());
    } on DuelError catch (e) {
      _toMenu(e.key);
    }
  }

  Future<void> _askCode() async {
    final ctrl = TextEditingController();
    final code = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Jeg har en kode'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          maxLength: 5,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(labelText: 'Kode'.tr),
          onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Avbryt')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: const Text('Bli med')),
        ],
      ),
    );
    if (code == null || code.isEmpty || !mounted) return;
    setState(() => _phase = _Phase.joining);
    try {
      await _enter(await DuelApi.join(code));
    } on DuelError catch (e) {
      if (e.key == 'not_found') {
        await _joinNight(code);
      } else {
        _toMenu(e.key);
      }
    }
  }

  /// Koden var ikke en duell: kanskje den hører til en quizkveld.
  Future<void> _joinNight(String code) async {
    const api = QuizNightApi();
    try {
      final night = await api.join(code);
      if (!mounted) return;
      _toMenu();
      setState(() => _tab = 2);
      await Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => QuizNightScreen(initial: night, api: api)));
    } on NightError {
      _toMenu('not_found');
    }
  }

  Future<void> _enter(DuelSummary d) async {
    if (!mounted) {
      // gikk tilbake mens vi søkte: ikke la en motstander bli koblet til en tom plass
      if (d.status == 'waiting') await DuelApi.cancel(d.id);
      if (_together != null && d.startsMs == null) await DuelApi.unready(d.id);
      return;
    }
    _d = d;
    _unwatch?.call();
    _unwatch = DuelApi.watch(d.id, _refresh);
    _poll?.cancel();
    _poll = Timer.periodic(const Duration(seconds: 2), (_) {
      if (appVisible()) _refresh();
    });
    if (d.isActive && d.isChallenge && d.startsMs == null) {
      setState(() => _phase = _Phase.lobby);
      _heartbeat?.cancel();
      _heartbeat = Timer.periodic(const Duration(seconds: 4), (_) => _beat());
    } else if (d.isActive) {
      await _countdown(d);
    } else if (d.isFinished) {
      setState(() => _phase = _Phase.done);
    } else {
      setState(() => _phase = _Phase.lobby);
    }
  }

  Future<void> _countdown(DuelSummary d) async {
    // både hjerteslaget og sanntidsvarselet kan oppdage starten
    if (_starting) return;
    _starting = true;
    _heartbeat?.cancel();
    try {
      final qs = await DuelApi.questions(d.id);
      if (!mounted) return;
      setState(() {
        _d = d;
        _qs = qs;
        _myScore = d.me.score;
        _phase = _Phase.countdown;
      });
    } on DuelError catch (e) {
      _toMenu(e.key);
      return;
    } finally {
      _starting = false;
    }
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 100), (_) {
      final dd = _d;
      if (dd == null || !mounted) return;
      if (dd.msUntilStart() <= 0) {
        _ticker?.cancel();
        // Gjenopptatt kamp: fortsett på første ubesvarte spørsmål; tiden går fra forrige svar + 1 s
        final i = dd.me.answered;
        final late = -dd.msUntilStart() - (i > 0 ? 1000 : 0);
        if (i >= _qs.length) {
          setState(() => _phase = _Phase.waitOpp);
        } else {
          _showQuestion(i,
              startedAt: DateTime.now().subtract(Duration(milliseconds: late > 0 ? late : 0)));
        }
      } else {
        setState(() {});
      }
    });
  }

  /// Henter siste status (kalles av Realtime og hvert 2. sekund).
  Future<void> _refresh() async {
    final d0 = _d;
    if (d0 == null || _refreshing || !mounted) return;
    _refreshing = true;
    try {
      final d = await DuelApi.get(d0.id);
      if (!mounted) return;
      if (d.status == 'cancelled') {
        _toMenu('cancelled');
        return;
      }
      final before = _phase;
      setState(() => _d = d);
      if (before == _Phase.lobby && d.isActive && (!d.isChallenge || d.startsMs != null)) {
        await _countdown(d);
      } else if ((before == _Phase.waitOpp || before == _Phase.play) && d.isFinished) {
        _finish();
      }
    } on DuelError {
      // midlertidig nettfeil: prøver igjen ved neste runde
    } finally {
      _refreshing = false;
    }
  }

  // --- Spill ----------------------------------------------------------------

  void _showQuestion(int i, {DateTime? startedAt}) {
    if (!mounted) return;
    setState(() {
      _phase = _Phase.play;
      _qi = i;
      _picked = null;
      _result = null;
      _answering = false;
      _qStart = startedAt ?? DateTime.now();
      _remainingMs = _secondsPerQuestion * 1000;
    });
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted || _answering) return;
      final left = _secondsPerQuestion * 1000 - DateTime.now().difference(_qStart).inMilliseconds;
      if (left <= 0) {
        _answer(null);
      } else {
        setState(() => _remainingMs = left);
      }
    });
  }

  Future<void> _answer(String? text) async {
    final d = _d;
    if (d == null || _answering || _qi >= _qs.length) return;
    _answering = true;
    _ticker?.cancel();
    setState(() {
      _picked = text ?? '';
      _remainingMs = text == null ? 0 : _remainingMs;
    });
    DuelAnswerResult? r;
    final pause = Future.delayed(const Duration(milliseconds: 1000));
    for (var attempt = 0; attempt < 3 && r == null; attempt++) {
      try {
        r = await DuelApi.answer(d.id, _qi, text);
      } on DuelError catch (e) {
        if (e.key == 'offline' && attempt < 2) {
          await Future.delayed(const Duration(seconds: 1));
        } else if (e.key == 'bad_index' || e.key == 'not_active') {
          // svaret kom fram selv om kvitteringen ble borte: hent status og fortsett
          await _resume(d.id);
          return;
        } else {
          _toMenu(e.key == 'offline' ? 'offline' : 'cancelled');
          return;
        }
      }
    }
    if (r == null || !mounted) return;
    ref.read(feedbackProvider).play(r.correct ? Effect.correct : Effect.wrong);
    setState(() {
      _result = r;
      _myScore += r!.points;
    });
    await pause;
    if (!mounted) return;
    if (_qi + 1 < _qs.length) {
      _showQuestion(_qi + 1);
    } else {
      setState(() => _phase = _Phase.waitOpp);
      _refresh();
    }
  }

  /// Fortsetter der serveren sier vi er.
  Future<void> _resume(String id) async {
    try {
      final d = await DuelApi.get(id);
      if (!mounted) return;
      if (d.status == 'cancelled') {
        _toMenu('cancelled');
        return;
      }
      setState(() {
        _d = d;
        _myScore = d.me.score;
      });
      if (d.isFinished) {
        _finish();
      } else if (d.me.answered >= _qs.length) {
        setState(() => _phase = _Phase.waitOpp);
      } else {
        _showQuestion(d.me.answered);
      }
    } on DuelError catch (e) {
      _toMenu(e.key);
    }
  }

  void _finish() {
    _ticker?.cancel();
    final d = _d;
    if (d == null) return;
    if (_phase != _Phase.done) {
      recordDuelResult(ref, d.id, d.result);
      ref.read(feedbackProvider).play(d.result == 'win' ? Effect.levelUp : Effect.finish);
    }
    setState(() => _phase = _Phase.done);
  }

  // --- Avslutte ---------------------------------------------------------------

  Future<void> _confirmLeave() async {
    if (_phase == _Phase.lobby) {
      final id = _d?.id;
      if (_together != null) {
        _toMenu();
        if (id != null) await DuelApi.unready(id);
        return;
      }
      if (id != null) await DuelApi.cancel(id);
      if (mounted) Navigator.of(context).pop();
      return;
    }
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Forlate kampen?'),
        content: const Text('Du taper hvis du går ut.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Avbryt')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Forlat')),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  // --- Bygg ---------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final canLeave = _phase == _Phase.menu ||
        _phase == _Phase.done ||
        _phase == _Phase.joining ||
        (_phase == _Phase.waitOpp && (_d?.isChallenge ?? false));
    return PopScope(
      canPop: canLeave,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: PitchScaffold(
        title: 'Kamper',
        actions: _phase == _Phase.play ? [ScoreChip(_myScore)] : null,
        body: TrophyWatcher(
          // aldri midt i en kamp
          enabled: _phase == _Phase.menu || _phase == _Phase.done,
          child: switch (_phase) {
            _Phase.menu => _tabs(),
            _Phase.joining => const Center(child: CircularProgressIndicator()),
            _Phase.lobby => _lobby(),
            _Phase.countdown => _countdownView(),
            _Phase.play => _play(),
            _Phase.waitOpp => _waiting(),
            _Phase.done => _doneView(),
          },
        ),
      ),
    );
  }

  Widget _tabs() {
    final alerts = ref.watch(challengeAlertsProvider);
    final duel = 'Duell'.tr;
    final clubs = 'Klubber'.tr;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        child: SegmentedButton<int>(
          showSelectedIcon: false,
          expandedInsets: EdgeInsets.zero,
          segments: [
            ButtonSegment(
                value: 0, label: Text(alerts.duels > 0 ? '$duel (${alerts.duels})' : duel)),
            ButtonSegment(
                value: 1, label: Text(alerts.clubs > 0 ? '$clubs (${alerts.clubs})' : clubs)),
            const ButtonSegment(value: 2, label: Text('Quizkveld')),
          ],
          selected: {_tab},
          onSelectionChanged: (v) => setState(() => _tab = v.first),
        ),
      ),
      Expanded(
          child: switch (_tab) {
        0 => DuelMenu(
            items: _items,
            friends: _friends,
            clubInvites: alerts.clubs,
            onPlay: _playChallenge,
            onTogether: _playTogether,
            onDecline: (i) => _removeChallenge(i, decline: true),
            onRemove: _removeChallenge,
            onQuickMatch: () => _begin(DuelApi.find),
            onInvite: () => _begin(DuelApi.createPrivate),
            onCode: _askCode,
            onPlayer: _player,
            onChallengeFriend: _challengeFriend,
            onHistory: _openHistory,
            onClubs: () => setState(() => _tab = 1),
          ),
        1 => const GroupsView(),
        _ => const QuizNightView(),
      }),
    ]);
  }

  void _openHistory() {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => DuelHistoryScreen(
          items: _items, onRemove: _removeChallenge, reload: () => _items, onPlayer: _player),
    ));
  }

  Widget _togetherLobby(String name) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 20),
          Text('Venter på at $name blir med …',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Text('$name får beskjed. Bli på denne skjermen, så starter dere samtidig.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary, height: 1.5)),
          const SizedBox(height: 24),
          GoldButton(label: 'Spill uten å vente', onPressed: _playAlone),
          const SizedBox(height: 10),
          OutlinedButton(onPressed: _confirmLeave, child: const Text('Avbryt')),
        ]),
      ),
    );
  }

  Widget _lobby() {
    final together = _together;
    if (together != null) return _togetherLobby(together);
    final code = _d?.code;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 20),
          Text(code == null ? 'Leter etter en motstander …' : 'Venter på vennen din …',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          if (code != null) ...[
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  Text(code,
                      style: const TextStyle(
                          fontSize: 38, fontWeight: FontWeight.w900, letterSpacing: 8)),
                  const SizedBox(height: 6),
                  const Text(
                      '1. Send koden til vennen din.\n2. Vennen velger Kamper og «Jeg har en kode».\n3. Bli her. Kampen starter av seg selv.',
                      style: TextStyle(color: AppColors.textSecondary, height: 1.5)),
                  TextButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(
                          text: '${'Utfordring i Ball Brain! Kode'.tr}: $code'));
                      _snack('Kopiert');
                    },
                    icon: const Icon(Icons.copy, size: 18),
                    label: const Text('Kopier koden'),
                  ),
                ]),
              ),
            ),
          ],
          const SizedBox(height: 20),
          OutlinedButton(onPressed: _confirmLeave, child: const Text('Avbryt')),
        ]),
      ),
    );
  }

  Widget _countdownView() {
    final d = _d!;
    final secs = (d.msUntilStart() / 1000).ceil().clamp(0, 9);
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('Mot ${d.opp?.name ?? ''}',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        const Text('Kampen starter om', style: TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: 8),
        Text('$secs',
            style: const TextStyle(fontSize: 96, fontWeight: FontWeight.w900, color: AppColors.gold)),
      ]),
    );
  }

  Widget _scoreBox(String name, int score, String sub, {bool me = false}) => Expanded(
        child: Card(
          color: me ? AppColors.gold.withValues(alpha: 0.18) : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: me ? AppColors.gold : AppColors.gold.withValues(alpha: 0.3)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
            child: Column(children: [
              Text(name, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
              Text('$score',
                  style: const TextStyle(
                      fontSize: 26, fontWeight: FontWeight.w900, color: AppColors.gold)),
              Text(sub, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            ]),
          ),
        ),
      );

  Widget _play() {
    final q = _qs[_qi];
    final d = _d!;
    final opp = d.opp;
    final profile = ref.watch(profileProvider);
    final right = _result?.right;
    final left = _remainingMs / (_secondsPerQuestion * 1000);
    final short = shortScreen(context);
    return ListView(
      padding: EdgeInsets.all(short ? 10 : 16),
      children: [
        Row(children: [
          _scoreBox(profile.name.isEmpty ? 'Deg'.tr : profile.name, _myScore,
              '$_qi/${_qs.length}',
              me: true),
          const SizedBox(width: 8),
          _scoreBox(opp?.name ?? '', opp?.score ?? 0, '${opp?.answered ?? 0}/${_qs.length}'),
        ]),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: left.clamp(0.0, 1.0),
            minHeight: 10,
            backgroundColor: Colors.black38,
            color: _remainingMs < 5000 ? Colors.redAccent : AppColors.gold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${'Spørsmål'.tr.toUpperCase()} ${_qi + 1}/${_qs.length}'
          '${q.era != null ? '  ·  ${q.era!.tr.toUpperCase()}' : ''}',
          style: const TextStyle(
              fontSize: 12,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w800,
              color: AppColors.textSecondary),
        ),
        const SizedBox(height: 10),
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: AppColors.gold.withValues(alpha: 0.6)),
          ),
          child: Padding(
            padding: EdgeInsets.all(short ? 10 : 18),
            child: Text(q.prompt,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: short ? 17 : 20, fontWeight: FontWeight.w900, height: 1.25)),
          ),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < q.options.length; i++)
          _Option(
            letter: String.fromCharCode(65 + i),
            label: q.options[i],
            state: _optionState(q.options[i], right),
            onTap: _answering ? null : () => _answer(q.options[i]),
          ),
      ],
    );
  }

  _OptionState _optionState(String option, String? right) {
    if (right == null) return _picked == null ? _OptionState.idle : _OptionState.pending;
    if (option == right) return _OptionState.right;
    if (option == _picked) return _OptionState.wrong;
    return _OptionState.dim;
  }

  Widget _waiting() {
    final opp = _d?.opp;
    if ((_d?.isChallenge ?? false) && _together == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('$_myScore',
                style:
                    const TextStyle(fontSize: 64, fontWeight: FontWeight.w900, color: AppColors.gold)),
            const Text('poeng', style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 20),
            Text('Resultatet kommer når ${opp?.name ?? ''} har spilt.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 20),
            GoldButton(label: 'Tilbake til 1v1', onPressed: _toMenu),
          ]),
        ),
      );
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('$_myScore',
              style: const TextStyle(fontSize: 64, fontWeight: FontWeight.w900, color: AppColors.gold)),
          const Text('poeng', style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          const Text('Venter på motstanderen …',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text('${opp?.name ?? ''}  ${opp?.answered ?? 0}/${_qs.length}',
              style: const TextStyle(color: AppColors.textSecondary)),
        ]),
      ),
    );
  }

  Widget _doneView() {
    final d = _d;
    final result = d?.result;
    final (title, note, color) = switch (result) {
      'win' => ('SEIER!', 'Du vant duellen', AppColors.gold),
      'loss' => ('TAP', 'Du tapte denne gangen', Colors.redAccent),
      'draw' => ('UAVGJORT', 'Likt resultat', Colors.white),
      _ => ('FERDIG', 'Kampen er avsluttet', Colors.white),
    };
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(title, style: TextStyle(fontSize: 46, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 4),
          Text(note, style: const TextStyle(color: AppColors.textSecondary, fontSize: 16)),
          const SizedBox(height: 20),
          if (d != null)
            Row(children: [
              _scoreBox(d.me.name, d.me.score, '${d.me.correct} ${'riktige'.tr}', me: true),
              const SizedBox(width: 8),
              _scoreBox(d.opp?.name ?? '', d.opp?.score ?? 0, '${d.opp?.correct ?? 0} ${'riktige'.tr}'),
            ]),
          const SizedBox(height: 24),
          GoldButton(label: 'Spill igjen', onPressed: _toMenu),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tilbake'),
          ),
        ]),
      ),
    );
  }
}

enum _OptionState { idle, pending, right, wrong, dim }

class _Option extends StatelessWidget {
  const _Option(
      {required this.letter, required this.label, required this.state, required this.onTap});

  final String letter;
  final String label;
  final _OptionState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (border, fill) = switch (state) {
      _OptionState.right => (AppColors.grass, AppColors.grass.withValues(alpha: 0.35)),
      _OptionState.wrong => (Colors.redAccent, Colors.redAccent.withValues(alpha: 0.30)),
      _OptionState.pending => (AppColors.gold, AppColors.gold.withValues(alpha: 0.18)),
      _OptionState.dim => (AppColors.gold.withValues(alpha: 0.25), null),
      _OptionState.idle => (AppColors.gold, null),
    };
    final short = shortScreen(context);
    return Opacity(
      opacity: state == _OptionState.dim ? 0.55 : 1,
      child: Card(
        clipBehavior: Clip.antiAlias,
        color: fill,
        elevation: 6,
        margin: EdgeInsets.symmetric(vertical: short ? 3 : 5),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16), side: BorderSide(color: border, width: 1.5)),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(short ? 6 : 10),
            child: Row(children: [
              IconTile(
                size: short ? 34 : 40,
                radius: 12,
                child: Text(letter, style: const TextStyle(fontSize: 18)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
              ),
              SizedBox(width: short ? 40 : 52),
            ]),
          ),
        ),
      ),
    );
  }
}
