import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/player_card.dart';
import '../services/profile.dart';
import '../services/stats.dart';

/// Holder spillerkortet på serveren oppdatert: sender det en liten stund etter at avatar,
/// XP eller troféer er endret, og bare når noe faktisk er nytt.
class CardSync extends ConsumerStatefulWidget {
  const CardSync({super.key, required this.child, this.api = const PlayerCardsApi()});

  final Widget child;
  final PlayerCardsApi api;

  static const delay = Duration(seconds: 3);

  @override
  ConsumerState<CardSync> createState() => _CardSyncState();
}

class _CardSyncState extends ConsumerState<CardSync> {
  Timer? _timer;
  String? _sent;
  String? _pending;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _send() async {
    final json = _pending;
    if (json == null || !mounted) return;
    final ok = await widget.api.push(Map<String, Object?>.from(jsonDecode(json) as Map));
    if (ok) _sent = json;
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final stats = ref.watch(statsProvider);
    if (profile.saved) {
      final json = jsonEncode(buildCard(profile, stats));
      if (json != _sent && json != _pending) {
        _pending = json;
        _timer?.cancel();
        _timer = Timer(CardSync.delay, _send);
      }
    }
    return widget.child;
  }
}
