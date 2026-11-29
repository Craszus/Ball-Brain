import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../ui/theme.dart';
import 'duel_api.dart';
import 'duel_screen.dart' show duelError;
import 'friends_api.dart';

/// Vinduet som kommer når man trykker på et navn: utfordre, og legge til eller fjerne venn.
Future<void> showPlayerSheet(
  BuildContext context, {
  required String userId,
  required String name,
  FriendsApi friends = const FriendsApi(),
  Future<void> Function(String userId)? challenge,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.card,
    isScrollControlled: true,
    builder: (_) => _PlayerSheet(
      userId: userId,
      name: name,
      friends: friends,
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
      required this.challenge,
      required this.messenger});

  final String userId;
  final String name;
  final FriendsApi friends;
  final Future<void> Function(String) challenge;
  final ScaffoldMessengerState messenger;

  @override
  State<_PlayerSheet> createState() => _PlayerSheetState();
}

class _PlayerSheetState extends State<_PlayerSheet> {
  List<Friend>? _list; // null = vennelisten kan ikke hentes
  bool _busy = false;
  String? _message;

  Friend? get _friend => _list?.where((f) => f.id == widget.userId).firstOrNull;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await widget.friends.list();
    if (mounted) setState(() => _list = list);
  }

  Future<void> _challenge() async {
    setState(() => _busy = true);
    try {
      await widget.challenge(widget.userId);
      if (!mounted) return;
      Navigator.pop(context);
      widget.messenger.showSnackBar(
          SnackBar(content: Text('Utfordring sendt til ${widget.name}.')));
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

  @override
  Widget build(BuildContext context) {
    final f = _friend;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
            if (f != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('Seier ${f.wins} · Uavgjort ${f.draws} · Tap ${f.losses}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textSecondary)),
              ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _busy ? null : _challenge,
              icon: const Icon(Icons.sports_mma),
              label: const Text('Utfordre til 1v1'),
            ),
            const SizedBox(height: 4),
            const Text('Dere får de samme ti spørsmålene, og har 48 timer på å spille.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            if (_list != null) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _busy ? null : _toggleFriend,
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
