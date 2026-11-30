import 'dart:async';

import 'package:flutter/material.dart' hide Text;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../duel/player_sheet.dart';
import '../l10n/l10n.dart';
import '../services/feedback.dart';
import '../services/scoring.dart';
import '../services/stats.dart';
import '../services/weekly.dart';
import '../ui/answer_button.dart';
import '../ui/football.dart';
import '../ui/gold_button.dart';
import '../ui/theme.dart';
import '../ui/trophy_celebration.dart';
import '../ui/snack.dart';

const weeklySeconds = 20;

enum _Phase { loading, intro, play, done, closed }

/// Ukas quiz: ett forsøk, 20 sekunder pr. spørsmål, serveren retter. Etterpå vises rangeringen.
class WeeklyScreen extends ConsumerStatefulWidget {
  const WeeklyScreen({super.key, this.api = const WeeklyApi()});

  final WeeklyApi api;

  @override
  ConsumerState<WeeklyScreen> createState() => _WeeklyScreenState();
}

class _WeeklyScreenState extends ConsumerState<WeeklyScreen> {
  _Phase _phase = _Phase.loading;
  WeeklyStatus _status = const WeeklyStatus();
  WeeklyRound? _round;
  int _index = 0;
  int _correct = 0;
  int? _picked;
  WeeklyResult? _result;
  bool _busy = false;
  bool _offline = false;
  Timer? _timer;
  DateTime _shown = DateTime.now();
  int _left = weeklySeconds;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _phase = _Phase.loading);
    final s = await widget.api.status();
    if (!mounted) return;
    setState(() {
      _offline = s == null;
      _status = s ?? const WeeklyStatus();
      _correct = _status.correct;
      _phase = s == null || !s.visible
          ? _Phase.closed
          : s.finished
              ? _Phase.done
              : _Phase.intro;
    });
  }

  Future<void> _start() async {
    setState(() => _busy = true);
    final round = await widget.api.start();
    if (!mounted) return;
    setState(() => _busy = false);
    if (round == null) {
      _snack('Krever internett. Sjekk nettet og prøv igjen.');
      return;
    }
    _round = round;
    _correct = round.correct;
    if (round.finished || round.answered >= round.questions.length) {
      setState(() => _phase = _Phase.done);
    } else {
      _show(round.answered);
    }
  }

  void _snack(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(appSnack(text));

  void _show(int i) {
    setState(() {
      _phase = _Phase.play;
      _index = i;
      _picked = null;
      _result = null;
      _busy = false;
      _left = weeklySeconds;
      _shown = DateTime.now();
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      final left = weeklySeconds - DateTime.now().difference(_shown).inSeconds;
      if (left <= 0) {
        _answer(null);
      } else if (left != _left) {
        setState(() => _left = left);
      }
    });
  }

  Future<void> _answer(int? choice) async {
    if (_busy) return;
    _timer?.cancel();
    setState(() {
      _busy = true;
      _picked = choice;
    });
    final r = await widget.api.answer(_index, choice);
    if (!mounted) return;
    if (r == null) {
      // svaret kom kanskje fram likevel: spør serveren hvor vi er
      _snack('Krever internett. Sjekk nettet og prøv igjen.');
      setState(() {
        _busy = false;
        _phase = _Phase.intro;
      });
      return;
    }
    ref.read(feedbackProvider).play(r.correct ? Effect.correct : Effect.wrong);
    setState(() {
      _result = r;
      if (r.correct) _correct++;
    });
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    final total = _round!.questions.length;
    if (_index + 1 < total) {
      _show(_index + 1);
    } else {
      final points =
          _correct * Scoring.correctPoints + (total - _correct) * Scoring.wrongPoints;
      ref.read(statsProvider.notifier).record('weekly', points);
      setState(() {
        _status = WeeklyStatus(
            enabled: true,
            open: true,
            total: total,
            answered: total,
            correct: _correct,
            started: true,
            finished: true,
            closesMs: _status.closesMs);
        _phase = _Phase.done;
      });
    }
  }

  @override
  Widget build(BuildContext context) => PitchScaffold(
        title: 'Ukas quiz',
        body: TrophyWatcher(
          enabled: _phase != _Phase.play,
          child: switch (_phase) {
            _Phase.loading => const Center(child: CircularProgressIndicator()),
            _Phase.intro => _intro(),
            _Phase.play => _play(),
            _Phase.done => _WeeklyDone(
                correct: _correct, total: _status.total, api: widget.api),
            _Phase.closed => _closed(),
          },
        ),
      );

  Widget _closed() => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(
                _offline
                    ? 'Krever internett. Sjekk nettet og prøv igjen.'
                    : 'Ingen ukesquiz er åpen akkurat nå.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: _load, child: const Text('Prøv igjen')),
          ]),
        ),
      );

  Widget _intro() {
    final resume = _status.started;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Icon(Icons.newspaper, size: 72, color: AppColors.gold),
        const SizedBox(height: 12),
        const Text('Spørsmål fra fotballuka som var.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        const Text(
            'Du får ett forsøk, og 20 sekunder per spørsmål. Går du ut underveis, går tiden videre.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 16, height: 1.4)),
        const SizedBox(height: 24),
        if (_busy)
          const Center(child: CircularProgressIndicator())
        else
          GoldButton(label: resume ? 'Fortsett' : 'Start', onPressed: _start),
      ],
    );
  }

  Widget _play() {
    final q = _round!.questions[_index];
    final short = shortScreen(context);
    final r = _result;
    return ListView(
      padding: EdgeInsets.all(short ? 12 : 20),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: _left / weeklySeconds,
            minHeight: 10,
            backgroundColor: Colors.black38,
            color: _left <= 5 ? Colors.redAccent : AppColors.gold,
          ),
        ),
        const SizedBox(height: 8),
        Text('SPØRSMÅL ${_index + 1} AV ${_round!.questions.length}',
            style: const TextStyle(
                fontSize: 12,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w800,
                color: AppColors.textSecondary)),
        SizedBox(height: short ? 8 : 14),
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: AppColors.gold.withValues(alpha: 0.6)),
          ),
          child: Padding(
            padding: EdgeInsets.all(short ? 12 : 20),
            child: Text(q.prompt,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: short ? 18 : 21, fontWeight: FontWeight.w900, height: 1.25)),
          ),
        ),
        SizedBox(height: short ? 6 : 12),
        for (var i = 0; i < q.options.length; i++)
          AnswerButton(
            letter: String.fromCharCode(65 + i),
            label: q.options[i],
            mark: r == null
                ? null
                : i == r.right
                    ? AnswerMark.correct
                    : i == _picked
                        ? AnswerMark.wrong
                        : null,
            onTap: () => _answer(i),
          ),
      ],
    );
  }
}

/// Resultatet og rangeringen for uka.
class _WeeklyDone extends StatefulWidget {
  const _WeeklyDone({required this.correct, required this.total, required this.api});

  final int correct;
  final int total;
  final WeeklyApi api;

  @override
  State<_WeeklyDone> createState() => _WeeklyDoneState();
}

class _WeeklyDoneState extends State<_WeeklyDone> {
  String _scope = 'world';
  late Future<List<WeeklyRow>?> _rows = widget.api.board(_scope);

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text('${widget.correct}/${widget.total}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 56, fontWeight: FontWeight.w900, color: AppColors.gold)),
          const Text('Du har spilt ukas quiz. Neste kommer neste uke.',
              textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 14),
          SegmentedButton<String>(
            showSelectedIcon: false,
            expandedInsets: EdgeInsets.zero,
            segments: const [
              ButtonSegment(value: 'world', label: Text('Verden')),
              ButtonSegment(value: 'country', label: Text('Landet mitt')),
              ButtonSegment(value: 'friends', label: Text('Klubbene mine')),
            ],
            selected: {_scope},
            onSelectionChanged: (s) => setState(() {
              _scope = s.first;
              _rows = widget.api.board(_scope);
            }),
          ),
          const SizedBox(height: 8),
          FutureBuilder<List<WeeklyRow>?>(
            future: _rows,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()));
              }
              final rows = snap.data;
              if (rows == null) {
                return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Kunne ikke hente rangeringen. Sjekk nettet.',
                        textAlign: TextAlign.center));
              }
              return Column(children: [
                for (final r in rows)
                  Card(
                    margin: const EdgeInsets.symmetric(vertical: 3),
                    color: r.isMe ? AppColors.gold.withValues(alpha: 0.18) : null,
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      onTap: r.userId.isEmpty
                          ? null
                          : () => showPlayerSheet(context, userId: r.userId, name: r.username),
                      leading: Text('${r.rank}',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                      title: Text(r.isMe ? '${r.username} (${'Deg'.tr})' : r.username,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text('Tid: ${r.time}'),
                      trailing: Text('${r.correct}/${widget.total}',
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: AppColors.gold)),
                    ),
                  ),
              ]);
            },
          ),
        ],
      );
}
