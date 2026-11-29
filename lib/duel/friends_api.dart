import '../services/cloud.dart';

/// En venn med stillingen mellom oss.
class Friend {
  const Friend(
      {required this.id,
      required this.name,
      this.accepts = true,
      this.canChallenge = true,
      this.wins = 0,
      this.draws = 0,
      this.losses = 0});

  final String id;
  final String name;

  /// Vennen har utfordringer slått på.
  final bool accepts;
  final bool canChallenge;
  final int wins;
  final int draws;
  final int losses;

  factory Friend.fromJson(Map<String, dynamic> j) {
    int n(String k) => (j[k] as num?)?.toInt() ?? 0;
    return Friend(
        id: j['id'] as String,
        name: (j['name'] as String?) ?? '?',
        accepts: j['accepts'] != false,
        canChallenge: j['can_challenge'] != false,
        wins: n('wins'),
        draws: n('draws'),
        losses: n('losses'));
  }
}

/// Vennelisten på serveren (supabase/friends.sql).
class FriendsApi {
  const FriendsApi();

  /// Vennene mine, eller null uten nett (eller før serveren har fått vennelisten).
  Future<List<Friend>?> list() async {
    final c = Cloud.client;
    if (c == null) return null;
    try {
      await Cloud.ensureSignedIn();
      final r = await c.rpc('my_friends').timeout(const Duration(seconds: 8)) as List;
      return [for (final j in r) Friend.fromJson(Map<String, dynamic>.from(j as Map))];
    } catch (_) {
      return null;
    }
  }

  Future<bool> add(String userId) => _call('friend_add', userId);
  Future<bool> remove(String userId) => _call('friend_remove', userId);

  Future<bool> _call(String fn, String userId) async {
    final c = Cloud.client;
    if (c == null) return false;
    try {
      await c.rpc(fn, params: {'p_user': userId}).timeout(const Duration(seconds: 8));
      return true;
    } catch (_) {
      return false;
    }
  }
}
