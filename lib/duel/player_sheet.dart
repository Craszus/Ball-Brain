import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../services/levels.dart';
import '../services/player_card.dart';
import '../services/profile.dart';
import '../services/stats.dart' show Trophy;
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
  bool _allTrophies = false;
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

  static const _shownTrophies = 3;

  static const _muted = TextStyle(fontSize: 13, color: AppColors.textSecondary);

  /// Felles ramme for delene i kortet.
  Widget _box(Widget child, {EdgeInsets padding = const EdgeInsets.all(12)}) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.25)),
        ),
        child: child,
      );

  Widget _stat(String value, String label, {Color color = AppColors.gold}) => Expanded(
        child: Column(children: [
          Text(value,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: color)),
          // én linje, så tallene i de tre rutene står på samme høyde
          FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1, style: _muted)),
        ]),
      );

  /// Avatar til venstre, navn og land i midten, nivåskjoldet til høyre.
  Widget _header(PlayerCard? c) {
    final avatar = c?.avatar;
    final xp = c?.xp;
    final level = xp == null ? null : levelFor(xp);
    return Row(children: [
      if (avatar != null) ...[
        AvatarView(avatar, size: 88),
        const SizedBox(width: 12),
      ],
      Expanded(
        child: Column(
          crossAxisAlignment:
              avatar == null ? CrossAxisAlignment.center : CrossAxisAlignment.start,
          children: [
            Text(widget.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
            if (c != null && c.country.isNotEmpty) Text(countryName(c.country), style: _muted),
            if (level != null) ...[
              const SizedBox(height: 4),
              Text(level.title,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.goldLight)),
              Text('$xp XP', style: _muted),
            ],
          ],
        ),
      ),
      if (level != null) ...[
        const SizedBox(width: 8),
        LevelShield(level: level.level, width: 52),
      ],
    ]);
  }

  /// Tre pokaler (de gjeveste først), og pil ned for resten.
  Widget _trophies(List<Trophy> earned) {
    final more = earned.length > _shownTrophies;
    final shown = _allTrophies ? earned : earned.take(_shownTrophies);
    return _box(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      Column(children: [
        Wrap(alignment: WrapAlignment.center, spacing: 10, runSpacing: 10, children: [
          for (final t in shown)
            Tooltip(
                message: t.title.tr,
                triggerMode: TooltipTriggerMode.tap,
                child: TrophyBadge(tier: t.tier, asset: t.asset, size: 58)),
        ]),
        if (more)
          TextButton.icon(
            onPressed: () => setState(() => _allTrophies = !_allTrophies),
            icon: Icon(_allTrophies ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down),
            label: Text(_allTrophies ? 'Vis færre' : 'Vis alle ${earned.length} troféer'),
          )
        else
          const SizedBox(height: 8),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final f = _friend;
    final c = _card;
    final me = c?.isMe ?? false;
    // uten spillerkort (eldre server) vises valgene som før, og serveren sier nei om det ikke går
    final canChallenge = !me && (c?.canChallenge ?? true);
    final canFriend = !me && _list != null && (f != null || (c?.canAdd ?? true));
    final earned = c?.earned ?? const <Trophy>[];
    const gap = SizedBox(height: 10);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _header(c),
            if (c != null) ...[
              if (c.xp == null) ...[
                gap,
                const Text('Avatar og nivå vises når spilleren har oppdatert appen.',
                    textAlign: TextAlign.center, style: _muted),
              ],
              const SizedBox(height: 14),
              _box(Row(children: [
                _stat('${c.points}', 'Poeng'),
                _stat('${c.wins}/${c.duels}', '1v1 vunnet'),
                if (c.xp != null) _stat('${earned.length}', 'Troféer'),
              ])),
            ],
            if (f != null) ...[
              gap,
              _box(Column(children: [
                const Text('Dere to', style: _muted),
                const SizedBox(height: 4),
                Row(children: [
                  _stat('${f.wins}', 'Seier', color: const Color(0xFF6FD98F)),
                  _stat('${f.draws}', 'Uavgjort', color: Colors.white),
                  _stat('${f.losses}', 'Tap', color: const Color(0xFFFF8A80)),
                ]),
              ])),
            ],
            if (earned.isNotEmpty) ...[gap, _trophies(earned)],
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
                const SizedBox(height: 6),
                const Text('Dere får de samme ti spørsmålene, og har 48 timer på å spille.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ] else if (!me)
                Text(
                    c!.accepts
                        ? 'Dere må dele en klubb eller være venner for å utfordre hverandre.'
                        : 'Tar ikke imot utfordringer',
                    textAlign: TextAlign.center,
                    style: _muted),
              if (canFriend)
                // mindre framtredende enn utfordringen, særlig «Fjern»
                TextButton.icon(
                  onPressed: _busy ? null : _toggleFriend,
                  style: TextButton.styleFrom(
                      foregroundColor: f == null ? AppColors.gold : AppColors.textSecondary),
                  icon: Icon(f == null ? Icons.person_add_alt_1 : Icons.person_remove_alt_1),
                  label: Text(f == null ? 'Legg til som venn' : 'Fjern fra venner'),
                ),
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
