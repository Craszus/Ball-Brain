import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'club/club_league.dart';
import 'club/club_section.dart';
import 'club/club_table_screen.dart';
import 'duel/player_sheet.dart';
import 'club/club_api.dart';
import 'club/club_game_screen.dart';
import 'l10n/l10n.dart';
import 'services/stats.dart';
import 'leaderboard_screen.dart';
import 'services/cloud.dart';
import 'ui/football.dart';
import 'ui/theme.dart';

String groupError(String key) => switch (key) {
      'not_found' => 'Fant ingen klubb med den koden.',
      'too_many_groups' => 'Du kan være med i maks 10 klubber.',
      'group_full' => 'Klubben er full (maks 50 medlemmer).',
      'bad_name' => 'Klubbnavnet må ha 2–30 tegn.',
      'no_profile' => 'Lagre profilen din først.',
      _ => 'Kunne ikke nå serveren. Sjekk nettet.',
    };

/// «Venner»-fanen: gruppene dine, med knapper for å lage en gruppe eller bli med med kode.
class GroupsView extends StatefulWidget {
  const GroupsView({super.key});

  @override
  State<GroupsView> createState() => _GroupsViewState();
}

class _GroupsViewState extends State<GroupsView> {
  late Future<List<GroupInfo>?> _future = Cloud.myGroups();
  List<ClubGame> _invites = const [];

  @override
  void initState() {
    super.initState();
    _loadInvites();
  }

  Future<void> _loadInvites() async {
    try {
      final games = await ClubApi.games();
      if (!mounted) return;
      setState(() => _invites = [
            for (final g in games)
              if (g.invited && g.away.mine && !g.home.mine) g
          ]);
    } on ClubError {
      // uten nett vises bare klubbene
    }
  }

  void _reload() => setState(() => _future = Cloud.myGroups());

  Future<void> _ask({required bool create}) async {
    final ctrl = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(create ? 'Lag klubb' : 'Bli med i klubb'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          maxLength: create ? 30 : 6,
          textCapitalization:
              create ? TextCapitalization.sentences : TextCapitalization.characters,
          decoration: InputDecoration(labelText: (create ? 'Klubbnavn' : 'Invitasjonskode').tr),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Avbryt')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
              child: Text(create ? 'Lag' : 'Bli med')),
        ],
      ),
    );
    if (text == null || text.isEmpty || !mounted) return;
    final r = create ? await Cloud.createGroup(text) : await Cloud.joinGroup(text);
    if (!mounted) return;
    if (r.group == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(groupError(r.error!))));
      return;
    }
    _reload();
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => GroupScreen(group: r.group!)));
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<GroupInfo>?>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final groups = snap.data;
        if (groups != null && groups.isNotEmpty) {
          // pokalen «Signert»
          try {
            final stats =
                ProviderScope.containerOf(context, listen: false).read(statsProvider.notifier);
            Future.microtask(() => stats.bump('clubJoined', once: 'club-joined'));
          } catch (_) {}
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            for (final game in _invites)
              Card(
                color: AppColors.gold.withValues(alpha: 0.16),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  leading: const Icon(Icons.shield, color: AppColors.gold),
                  title: Text('${game.home.name} utfordrer klubben din',
                      style: const TextStyle(fontWeight: FontWeight.w900)),
                  subtitle: const Text('Trykk for å se og svare'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    await Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => ClubGameScreen(gameId: game.id)));
                    if (mounted) await _loadInvites();
                  },
                ),
              ),
            Row(children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: groups == null ? null : () => _ask(create: true),
                  icon: const Icon(Icons.add),
                  label: const Text('Lag klubb'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: groups == null ? null : () => _ask(create: false),
                  icon: const Icon(Icons.login),
                  label: const Text('Bli med'),
                ),
              ),
            ]),
            const SizedBox(height: 8),
            const ClubTableButton(),
            const SizedBox(height: 12),
            if (groups == null)
              Column(children: [
                const SizedBox(height: 24),
                Text(groupError('offline'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 16)),
                const SizedBox(height: 12),
                OutlinedButton(onPressed: _reload, child: const Text('Prøv igjen')),
              ])
            else if (groups.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 24),
                child: Text(
                  'Lag en klubb med vennegjengen og del koden, så ser dere hvem som kan mest.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
                ),
              )
            else
              for (final g in groups)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.groups_outlined, color: AppColors.gold),
                    title: Text(g.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text('${g.members} medlemmer'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      await Navigator.of(context)
                          .push(MaterialPageRoute(builder: (_) => GroupScreen(group: g)));
                      if (mounted) _reload();
                    },
                  ),
                ),
          ],
        );
      },
    );
  }
}

/// Rangeringen i én gruppe, med invitasjonskode.
class GroupScreen extends StatefulWidget {
  const GroupScreen({super.key, required this.group});
  final GroupInfo group;

  @override
  State<GroupScreen> createState() => _GroupScreenState();
}

class _GroupScreenState extends State<GroupScreen> {
  late final Future<List<LeaderboardRow>?> _future = Cloud.groupLeaderboard(widget.group.id);
  bool _league = true; // klubbserien, ellers poeng totalt

  /// Trykk på et navn: utfordre eller legge til som venn.
  Future<void> _player(String userId, String name) =>
      showPlayerSheet(context, userId: userId, name: name);

  Future<void> _leave() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Forlate klubben?'),
        content: const Text('Du kan bli med igjen med koden.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Avbryt')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Forlat')),
        ],
      ),
    );
    if (ok != true) return;
    await Cloud.leaveGroup(widget.group.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.group;
    return PitchScaffold(
      title: g.name,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          ClubSection(clubId: g.id),
          Card(
            child: ListTile(
              leading: const Icon(Icons.vpn_key_outlined, color: AppColors.gold),
              title: Text(g.code,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 4)),
              subtitle: const Text('Invitasjonskode for nye medlemmer'),
              trailing: IconButton(
                icon: const Icon(Icons.copy),
                tooltip: 'Kopier'.tr,
                onPressed: () {
                  Clipboard.setData(ClipboardData(
                      text:
                          '${'Bli med i klubben min i Ball Brain!'.tr} ${'Kode'.tr}: ${g.code}'));
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text('Kopiert')));
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              expandedInsets: EdgeInsets.zero,
              segments: const [
                ButtonSegment(value: true, label: Text('Klubbserien')),
                ButtonSegment(value: false, label: Text('Poeng totalt')),
              ],
              selected: {_league},
              onSelectionChanged: (v) => setState(() => _league = v.first),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 4),
            child: Text('Trykk på et navn for å utfordre eller legge til som venn.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          ),
          if (_league) ClubLeague(clubId: g.id, onChallenge: _player),
          if (!_league)
            FutureBuilder<List<LeaderboardRow>?>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              final rows = snap.data;
              if (rows == null) {
                return Center(
                    child: Text(groupError('offline'),
                        style: const TextStyle(color: AppColors.textSecondary)));
              }
              return Column(children: [
                for (final r in rows)
                  LeaderboardTile(r,
                      onTap: r.isMe || r.userId.isEmpty
                          ? null
                          : () => _player(r.userId, r.username),
                      trailingAction: r.isMe || r.userId.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.sports_mma, color: AppColors.gold),
                              tooltip: 'Utfordre til 1v1'.tr,
                              onPressed: () => _player(r.userId, r.username),
                            )),
              ]);
            },
          ),
          TextButton.icon(
            onPressed: _leave,
            icon: const Icon(Icons.logout, size: 18),
            label: const Text('Forlat klubben'),
          ),
        ],
      ),
    );
  }
}
