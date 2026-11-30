import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../services/levels.dart';
import '../services/player_card.dart';
import '../services/profile.dart';
import '../ui/avatar_view.dart';
import '../ui/level_card.dart' show LevelShield;
import '../ui/theme.dart';
import '../ui/trophy_badge.dart';
import 'duel_api.dart';
import 'duel_screen.dart' show duelError;
import 'friends_api.dart';
import '../ui/snack.dart';

/// Vinduet som kommer når man trykker på et navn: spillerkortet (avatar, nivå, troféer),
/// utfordring og venn.
Future<void> showPlayerSheet(
  BuildContext context, {
  required String userId,
  required String name,
  FriendsApi friends = const FriendsApi(),
  PlayerCardsApi cards = const PlayerCardsApi(),
  Future<void> Function(String userId)? challenge,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.card,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _PlayerSheet(
      userId: userId,
      name: name,
      friends: friends,
      cards: cards,
      challenge: challenge ?? (id) async => await DuelApi.createChallenge(id),
      messenger: messenger,
    ),
  );
}

class _PlayerSheet extends StatefulWidget {
  const _PlayerSheet(
      {required this.userId,
      required this.name,
      required this.friends,
      required this.cards,
      required this.challenge,
      required this.messenger});

  final String userId;
  final String name;
  final FriendsApi friends;
  final PlayerCardsApi cards;
  final Future<void> Function(String) challenge;
  final ScaffoldMessengerState messenger;

  @override
  State<_PlayerSheet> createState() => _PlayerSheetState();
}

class _PlayerSheetState extends State<_PlayerSheet> {
  List<Friend>? _list; // null = vennelisten kan ikke hentes
  PlayerCard? _card;
  bool _loading = true;
  bool _busy = false;
  String? _message;

  Friend? get _friend => _list?.where((f) => f.id == widget.userId).firstOrNull;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = widget.friends.list();
    final card = await widget.cards.get(widget.userId);
    final friends = await list;
    if (mounted) {
      setState(() {
        _card = card;
        _list = friends;
        _loading = false;
      });
    }
  }

  Future<void> _challenge() async {
    setState(() => _busy = true);
    try {
      await widget.challenge(widget.userId);
      if (!mounted) return;
      Navigator.pop(context);
      widget.messenger.showSnackBar(
          appSnack('Utfordring sendt til ${widget.name}.'));
    } on DuelError catch (e) {
      // i selve vinduet, så meldingen ikke havner bak det
      if (mounted) {
        setState(() {
          _busy = false;
          _message = duelError(e.key);
        });
      }
    }
  }

  Future<void> _toggleFriend() async {
    setState(() => _busy = true);
    final friend = _friend != null;
    final ok = friend
        ? await widget.friends.remove(widget.userId)
        : await widget.friends.add(widget.userId);
    await _load();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message = ok ? null : duelError('offline');
    });
  }

  Widget _stat(String value, String label) => Expanded(
        child: Column(children: [
          Text(value,
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.gold)),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ]),
      );

  List<Widget> _about(PlayerCard c) {
    final xp = c.xp;
    final level = xp == null ? null : levelFor(xp);
    final earned = c.earned;
    return [
      if (c.country.isNotEmpty)
        Text(countryName(c.country),
            textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary)),
      const SizedBox(height: 12),
      if (level != null)
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          LevelShield(level: level.level, width: 52),
          const SizedBox(width: 12),
          Flexible(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(level.title,
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
              Text('$xp XP', style: const TextStyle(color: AppColors.textSecondary)),
            ]),
          ),
        ])
      else
        const Text('Avatar og nivå vises når spilleren har oppdatert appen.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
      const SizedBox(height: 12),
      Row(children: [
        _stat('${c.points}', 'Poeng i rangeringen'),
        _stat('${c.wins}/${c.duels}', '1v1 vunnet'),
        if (xp != null) _stat('${earned.length}', 'Troféer'),
      ]),
      if (earned.isNotEmpty) ...[
        const SizedBox(height: 12),
        Wrap(alignment: WrapAlignment.center, spacing: 6, runSpacing: 6, children: [
          for (final t in earned.take(10))
            Tooltip(
                message: t.title.tr,
                triggerMode: TooltipTriggerMode.tap,
                child: TrophyBadge(tier: t.tier, asset: t.asset, size: 46)),
        ]),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final f = _friend;
    final c = _card;
    final me = c?.isMe ?? false;
    // uten spillerkort (eldre server) vises valgene som før, og serveren sier nei om det ikke går
    final canChallenge = !me && (c?.canChallenge ?? true);
    final canFriend = !me && _list != null && (f != null || (c?.canAdd ?? true));
    final avatar = c?.avatar;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (avatar != null) ...[
              Center(child: AvatarView(avatar, size: 112)),
              const SizedBox(height: 8),
            ],
            Text(widget.name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
            if (c != null) ..._about(c),
            if (f != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(children: [
                  const Text('Dere to',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  Text('Seier ${f.wins} · Uavgjort ${f.draws} · Tap ${f.losses}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                ]),
              ),
            const SizedBox(height: 14),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else ...[
              if (canChallenge) ...[
                FilledButton.icon(
                  onPressed: _busy ? null : _challenge,
                  icon: const Icon(Icons.sports_mma),
                  label: const Text('Utfordre til 1v1'),
                ),
                const SizedBox(height: 4),
                const Text('Dere får de samme ti spørsmålene, og har 48 timer på å spille.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ] else if (!me)
                Text(
                    c!.accepts
                        ? 'Dere må dele en klubb eller være venner for å utfordre hverandre.'
                        : 'Tar ikke imot utfordringer',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              if (canFriend) ...[
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _toggleFriend,
                  icon: Icon(f == null ? Icons.person_add_alt_1 : Icons.person_remove_alt_1),
                  label: Text(f == null ? 'Legg til som venn' : 'Fjern fra venner'),
                ),
              ],
            ],
            if (_message != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(_message!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFFFF6B6B), fontWeight: FontWeight.w700)),
              ),
          ],
        ),
      ),
    );
  }
}
