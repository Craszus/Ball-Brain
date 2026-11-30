import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../ui/rules_card.dart';
import '../ui/theme.dart';
import 'duel_api.dart';
import 'duel_history.dart';
import 'friends_api.dart';

/// Knapper som står ved siden av hverandre. Temaet gjør knapper uendelig brede, og i en rad
/// forsvinner de da helt, så bredden må settes her.
final _compactFilled = FilledButton.styleFrom(
    minimumSize: const Size(0, 44), padding: const EdgeInsets.symmetric(horizontal: 18));

/// Duell-fanen: utfordringer som venter først, så ny kamp, venner og det som pågår.
class DuelMenu extends StatelessWidget {
  const DuelMenu({
    super.key,
    required this.items,
    required this.friends,
    required this.clubInvites,
    required this.onPlay,
    required this.onTogether,
    required this.onDecline,
    required this.onRemove,
    required this.onQuickMatch,
    required this.onInvite,
    required this.onCode,
    required this.onPlayer,
    required this.onChallengeFriend,
    required this.onHistory,
    required this.onClubs,
  });

  final List<DuelListItem> items;
  final List<Friend>? friends;

  /// Klubbkamper klubben min er utfordret til.
  final int clubInvites;
  /// Spill min runde nå.
  final void Function(DuelListItem) onPlay;

  /// Gå i ventesalen og start samtidig med den andre.
  final void Function(DuelListItem) onTogether;
  final void Function(DuelListItem) onDecline;
  final void Function(DuelListItem) onRemove;
  final VoidCallback onQuickMatch;
  final VoidCallback onInvite;
  final VoidCallback onCode;
  final void Function(String userId, String name) onPlayer;
  final void Function(Friend) onChallengeFriend;
  final VoidCallback onHistory;
  final VoidCallback onClubs;

  static const rules = [
    '10 spørsmål, 15 sekunder per spørsmål. Begge får de samme spørsmålene.',
    'Riktig svar gir 10 poeng, pluss opptil 5 for fart. Feil svar og tom tid gir 0.',
    'Høyest poengsum vinner. Likt? Da vinner den som var raskest.',
    'Du må være på nett.',
  ];

  Widget _heading(String text) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 6),
        child: Text(text,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.gold)),
      );

  Widget _choice(IconData icon, String title, String subtitle, VoidCallback onTap) => Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: Icon(icon, color: AppColors.gold, size: 30),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right, color: AppColors.gold),
          onTap: onTap,
        ),
      );

  /// Fortsatt mulig å starte samtidig: spør hvordan. Ellers er det bare å spille.
  void _choose(BuildContext context, DuelListItem i) {
    if (!i.canTogether) return onPlay(i);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.card,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.people, color: AppColors.gold),
            title: const Text('Spill sammen'),
            subtitle: Text('${i.opponent} får beskjed, og dere starter samtidig.'),
            onTap: () {
              Navigator.pop(ctx);
              onTogether(i);
            },
          ),
          ListTile(
            leading: const Icon(Icons.person, color: AppColors.gold),
            title: const Text('Spill alene nå'),
            subtitle: Text('${i.opponent} spiller senere.'),
            onTap: () {
              Navigator.pop(ctx);
              onPlay(i);
            },
          ),
        ]),
      ),
    );
  }

  Widget _incoming(DuelListItem i) {
    final left = i.timeLeft();
    return Card(
      color: AppColors.gold.withValues(alpha: 0.16),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.gold, width: 2)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            const Icon(Icons.sports_mma, color: AppColors.gold),
            const SizedBox(width: 10),
            Expanded(
              child: Text(i.oppReady ? '${i.opponent} er klar nå!' : '${i.opponent} utfordrer deg',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            ),
          ]),
          if (left != null)
            Text('Utløper om ${left.inHours.clamp(0, 48)} t',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          const SizedBox(height: 10),
          if (i.oppReady)
            FilledButton.icon(
              onPressed: () => onTogether(i),
              icon: const Icon(Icons.play_arrow),
              label: const Text('Bli med nå'),
            )
          else if (i.canTogether) ...[
            FilledButton.icon(
              onPressed: () => onTogether(i),
              icon: const Icon(Icons.people),
              label: const Text('Godta og spill sammen'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: () => onPlay(i), child: const Text('Spill alene nå')),
          ] else
            FilledButton.icon(
              onPressed: () => onPlay(i),
              icon: const Icon(Icons.play_arrow),
              label: const Text('Spill nå'),
            ),
          if (i.incoming)
            TextButton(onPressed: () => onDecline(i), child: const Text('Avslå')),
        ]),
      ),
    );
  }

  Widget _ongoing(BuildContext context, DuelListItem i) {
    final String title;
    String? sub;
    var canPlay = false;
    var remove = 'Avslutt';
    if (i.isDeclined) {
      title = '${i.opponent} avslo utfordringen.';
      remove = 'Fjern';
    } else if (!i.myDone) {
      title = 'Din tur mot ${i.opponent}';
      canPlay = true;
    } else {
      title = 'Venter på ${i.opponent}';
      sub = '${i.myScore} poeng';
    }
    final id = i.opponentId;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 3),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: id == null ? null : () => onPlayer(id, i.opponent),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
                if (sub != null)
                  Text(sub,
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              ]),
            ),
            if (canPlay)
              FilledButton(
                  style: _compactFilled,
                  onPressed: () => _choose(context, i),
                  child: const Text('Spill')),
            IconButton(
              onPressed: () => onRemove(i),
              tooltip: remove.tr,
              icon: const Icon(Icons.close, size: 20, color: AppColors.textSecondary),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _friend(Friend f) {
    final waiting = items.any((i) => i.isActive && i.opponentId == f.id);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 3),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: () => onPlayer(f.id, f.name),
        leading: CircleAvatar(
          backgroundColor: AppColors.tile,
          child: Text(f.name.characters.take(1).toString().toUpperCase(),
              style: const TextStyle(color: AppColors.goldLight)),
        ),
        title: Text(f.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(!f.accepts
            ? 'Tar ikke imot utfordringer'
            : 'Seier ${f.wins} · Tap ${f.losses}'),
        trailing: waiting
            ? const Icon(Icons.hourglass_top, color: AppColors.textSecondary)
            : FilledButton(
                style: _compactFilled,
                onPressed: f.canChallenge ? () => onChallengeFriend(f) : null,
                child: const Text('Utfordre'),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // øverst: de der den andre venter på meg akkurat nå, så de jeg må svare på
    bool urgent(DuelListItem i) => i.needsMyAnswer || i.oppReady;
    final incoming = [
      for (final i in items) if (i.oppReady) i,
      for (final i in items) if (i.needsMyAnswer && !i.oppReady) i,
    ];
    final ongoing = [for (final i in items) if (!i.isFinished && !urgent(i)) i].take(8).toList();
    final list = friends;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        if (incoming.isNotEmpty) ...[
          _heading(incoming.first.oppReady ? 'Klar til avspark!' : 'Du er utfordret!'),
          for (final i in incoming) _incoming(i),
        ],
        if (clubInvites > 0)
          _choice(Icons.shield, 'Klubben din er utfordret', 'Trykk for å se og svare', onClubs),
        if (ongoing.isNotEmpty) ...[
          _heading('Pågår'),
          for (final i in ongoing) _ongoing(context, i),
        ],
        _heading('Ny kamp'),
        _choice(Icons.bolt, 'Tilfeldig motstander', 'Spill nå mot en annen som venter',
            onQuickMatch),
        _choice(Icons.group_add, 'Spill mot en venn',
            'Du får en kode som vennen skriver inn', onInvite),
        _choice(Icons.keyboard, 'Jeg har en kode', 'Skriv inn koden du har fått', onCode),
        if (list != null) ...[
          _heading('Venner'),
          if (list.isEmpty)
            const Text(
                'Ingen venner ennå. Spill mot noen med kode, eller trykk på et navn i klubben din.',
                style: TextStyle(color: AppColors.textSecondary))
          else
            for (final f in list) _friend(f),
        ],
        const SizedBox(height: 10),
        LastOpponentCard(items: items, onOpenHistory: onHistory),
        const SizedBox(height: 10),
        const RulesCard(rules: rules),
      ],
    );
  }
}
