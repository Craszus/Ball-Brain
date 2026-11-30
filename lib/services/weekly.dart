import '../l10n/l10n.dart';
import 'cloud.dart';

/// Det forsiden trenger å vite om ukas quiz (supabase/weekly.sql).
class WeeklyStatus {
  const WeeklyStatus(
      {this.enabled = false,
      this.open = false,
      this.total = 0,
      this.answered = 0,
      this.correct = 0,
      this.started = false,
      this.finished = false,
      this.closesMs});

  /// Av på serveren: hele funksjonen skjules.
  final bool enabled;
  final bool open;
  final int total;
  final int answered;
  final int correct;
  final bool started;
  final bool finished;
  final int? closesMs;

  bool get visible => enabled && open && total > 0;

  factory WeeklyStatus.fromJson(Map<String, dynamic> j) => WeeklyStatus(
        enabled: j['enabled'] == true,
        open: j['open'] == true,
        total: (j['total'] as num?)?.toInt() ?? 0,
        answered: (j['answered'] as num?)?.toInt() ?? 0,
        correct: (j['correct'] as num?)?.toInt() ?? 0,
        started: j['started'] == true,
        finished: j['finished'] == true,
        closesMs: (j['closes_ms'] as num?)?.toInt(),
      );
}

/// Ett spørsmål uten fasit. Spørsmålene finnes på norsk og engelsk.
class WeeklyQuestion {
  const WeeklyQuestion(
      {required this.idx,
      required this.promptNb,
      required this.promptEn,
      required this.optionsNb,
      required this.optionsEn});

  final int idx;
  final String promptNb;
  final String promptEn;
  final List<String> optionsNb;
  final List<String> optionsEn;

  // svensker og dansker leser norsk bedre enn mange leser engelsk
  static bool get _norwegian => const ['nb', 'sv', 'da'].contains(L10n.lang);
  String get prompt => _norwegian ? promptNb : promptEn;
  List<String> get options => _norwegian ? optionsNb : optionsEn;

  factory WeeklyQuestion.fromJson(Map<String, dynamic> j) => WeeklyQuestion(
        idx: (j['idx'] as num).toInt(),
        promptNb: j['prompt'] as String,
        promptEn: j['prompt_en'] as String,
        optionsNb: [for (final o in j['options'] as List) '$o'],
        optionsEn: [for (final o in j['options_en'] as List) '$o'],
      );
}

class WeeklyRound {
  const WeeklyRound(
      {required this.questions, this.answered = 0, this.correct = 0, this.finished = false});

  final List<WeeklyQuestion> questions;
  final int answered;
  final int correct;
  final bool finished;

  factory WeeklyRound.fromJson(Map<String, dynamic> j) => WeeklyRound(
        questions: [
          for (final q in j['questions'] as List)
            WeeklyQuestion.fromJson(Map<String, dynamic>.from(q as Map))
        ],
        answered: (j['answered'] as num?)?.toInt() ?? 0,
        correct: (j['correct'] as num?)?.toInt() ?? 0,
        finished: j['finished'] == true,
      );
}

class WeeklyResult {
  const WeeklyResult({required this.correct, required this.right});
  final bool correct;
  final int right;
}

class WeeklyRow {
  const WeeklyRow(
      {required this.rank,
      required this.userId,
      required this.username,
      required this.correct,
      required this.ms,
      required this.isMe});

  final int rank;
  final String userId;
  final String username;
  final int correct;
  final int ms;
  final bool isMe;

  /// Samlet tid som «m:ss».
  String get time {
    final s = (ms / 1000).round();
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }
}

/// Kall mot ukas quiz. Alt er «best effort»: null ved feil eller før serveren har funksjonen.
class WeeklyApi {
  const WeeklyApi();

  Future<Object?> _rpc(String fn, [Map<String, dynamic>? params]) async {
    final c = Cloud.client;
    if (c == null) return null;
    try {
      await Cloud.ensureSignedIn();
      return await c.rpc(fn, params: params).timeout(const Duration(seconds: 8));
    } catch (_) {
      return null;
    }
  }

  Future<WeeklyStatus?> status() async {
    final r = await _rpc('weekly_status');
    return r is Map ? WeeklyStatus.fromJson(Map<String, dynamic>.from(r)) : null;
  }

  Future<WeeklyRound?> start() async {
    final r = await _rpc('weekly_start');
    return r is Map ? WeeklyRound.fromJson(Map<String, dynamic>.from(r)) : null;
  }

  /// [choice] er plassen i svaralternativene, eller null når tiden gikk ut.
  Future<WeeklyResult?> answer(int idx, int? choice) async {
    final r = await _rpc('weekly_answer', {'p_idx': idx, 'p_choice': choice});
    return r is Map
        ? WeeklyResult(correct: r['correct'] == true, right: (r['right'] as num).toInt())
        : null;
  }

  Future<List<WeeklyRow>?> board(String scope) async {
    final r = await _rpc('weekly_board', {'p_scope': scope});
    if (r is! List) return null;
    final me = Cloud.client?.auth.currentUser?.id;
    return [
      for (final j in r)
        WeeklyRow(
            rank: ((j as Map)['rank'] as num).toInt(),
            userId: (j['user_id'] as String?) ?? '',
            username: (j['username'] as String?) ?? '?',
            correct: (j['correct'] as num).toInt(),
            ms: (j['ms'] as num).toInt(),
            isMe: j['user_id'] == me)
    ];
  }
}
