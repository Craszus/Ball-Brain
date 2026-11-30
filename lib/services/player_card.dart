import 'cloud.dart';
import 'profile.dart';
import 'stats.dart';

/// Det appen legger på serveren om meg, så andre kan se det (supabase/player_cards.sql).
Map<String, Object?> buildCard(Profile profile, Stats stats) {
  final a = profile.avatar;
  return {
    'xp': stats.totalPoints,
    'avatar': {
      'skin': a.skin,
      'hairStyle': a.hairStyle,
      'hairColor': a.hairColor,
      'kit': a.kit,
      'pattern': a.pattern,
      'number': a.number,
      if (a.art != null) 'art': a.art,
    },
    'trophies': [for (final t in trophies) if (t.earned(stats)) t.id],
  };
}

/// En annen spillers kort. [avatar] og [xp] er null til vedkommende har en utgave av appen
/// som laster dem opp.
class PlayerCard {
  const PlayerCard({
    required this.name,
    this.country = '',
    this.avatar,
    this.xp,
    this.trophyIds = const [],
    this.points = 0,
    this.duels = 0,
    this.wins = 0,
    this.isMe = false,
    this.accepts = true,
    this.canChallenge = false,
    this.canAdd = false,
  });

  final String name;
  final String country;
  final Avatar? avatar;
  final int? xp;
  final List<String> trophyIds;

  /// Samlet poengsum i rangeringen.
  final int points;
  final int duels;
  final int wins;
  final bool isMe;
  final bool accepts;
  final bool canChallenge;
  final bool canAdd;

  /// Troféene jeg kjenner til, med gull først.
  List<Trophy> get earned => [for (final t in trophies) if (trophyIds.contains(t.id)) t]
    ..sort((a, b) => b.tier.index - a.tier.index);

  /// Kortet er skrevet av en annen telefon, så alle verdier kontrolleres før bruk.
  static Avatar? _avatar(Object? j) {
    if (j is! Map) return null;
    const d = Avatar();
    int pick(String key, int length, int fallback) {
      final v = j[key];
      return v is num && v >= 0 && v < length ? v.toInt() : fallback;
    }

    final art = j['art'];
    final number = j['number'];
    return Avatar(
      skin: pick('skin', skinTones.length, d.skin),
      hairStyle: pick('hairStyle', hairStyleNames.length, d.hairStyle),
      hairColor: pick('hairColor', hairColors.length, d.hairColor),
      kit: pick('kit', kits.length, d.kit),
      pattern: pick('pattern', patternNames.length, d.pattern),
      number: number is num ? number.toInt().clamp(1, 99) : d.number,
      art: art is String && RegExp(r'^assets/avatars/avatar_\d\d\.png$').hasMatch(art)
          ? art
          : null,
    );
  }

  factory PlayerCard.fromJson(Map<String, dynamic> j) {
    final card = j['card'] is Map ? j['card'] as Map : const {};
    int n(String k) => (j[k] as num?)?.toInt() ?? 0;
    final xp = card['xp'];
    final ids = card['trophies'];
    return PlayerCard(
      name: (j['name'] as String?) ?? '?',
      country: (j['country'] as String?) ?? '',
      avatar: _avatar(card['avatar']),
      xp: xp is num ? xp.toInt().clamp(0, 100000000) : null,
      trophyIds: ids is List ? [for (final i in ids.take(200)) if (i is String) i] : const [],
      points: n('points'),
      duels: n('duels'),
      wins: n('wins'),
      isMe: j['me'] == true,
      accepts: j['accepts'] != false,
      canChallenge: j['can_challenge'] == true,
      canAdd: j['can_add'] == true,
    );
  }
}

class PlayerCardsApi {
  const PlayerCardsApi();

  /// Spillerkortet, eller null uten nett (eller før serveren har fått kortene).
  Future<PlayerCard?> get(String userId) async {
    final c = Cloud.client;
    if (c == null) return null;
    try {
      await Cloud.ensureSignedIn();
      final r = await c
          .rpc('player_card', params: {'p_user': userId}).timeout(const Duration(seconds: 8));
      return r == null ? null : PlayerCard.fromJson(Map<String, dynamic>.from(r as Map));
    } catch (_) {
      return null;
    }
  }

  /// Lagrer mitt eget kort. Gir false hvis det ikke gikk, så det kan prøves igjen.
  Future<bool> push(Map<String, Object?> card) async {
    final c = Cloud.client;
    if (c == null) return false;
    try {
      await Cloud.ensureSignedIn();
      final id = c.auth.currentUser?.id;
      if (id == null) return false;
      final r = await c
          .from('profiles')
          .update({'card': card})
          .eq('id', id)
          .select('id')
          .timeout(const Duration(seconds: 8));
      return r.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}
