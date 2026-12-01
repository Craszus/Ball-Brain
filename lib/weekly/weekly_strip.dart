import 'package:flutter/material.dart';

import '../services/weekly.dart';
import '../ui/event_tile.dart';
import 'weekly_screen.dart';

/// «Ukas quiz» på hovedmenyen, som rute ved siden av [leading]. Vises bare når serveren har slått den på og en quiz er åpen,
/// så den kan skrus av og på uten ny apputgave.
class WeeklyStrip extends StatefulWidget {
  const WeeklyStrip({super.key, this.api = const WeeklyApi(), this.leading});

  final WeeklyApi api;

  /// Ruten til venstre (dagens utfordring). Står alene når ukas quiz er skjult.
  final EventTile? leading;

  @override
  State<WeeklyStrip> createState() => _WeeklyStripState();
}

class _WeeklyStripState extends State<WeeklyStrip> with WidgetsBindingObserver {
  WeeklyStatus? _status;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _load();
  }

  Future<void> _load() async {
    final s = await widget.api.status();
    // uten nett beholdes det vi visste
    if (mounted && s != null) setState(() => _status = s);
  }

  Future<void> _open() async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => WeeklyScreen(api: widget.api)));
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final s = _status;
    final tiles = <EventTile>[
      ?widget.leading,
      if (s != null && s.visible)
        EventTile(
          icon: Icons.newspaper,
          title: 'Ukas quiz',
          status: s.finished
              ? '${s.correct}/${s.total}'
              : s.started
                  ? 'Fortsett'
                  : 'Spill',
          done: s.finished,
          onTap: _open,
        ),
    ];
    if (tiles.isEmpty) return const SizedBox.shrink();
    // alene tar den en lav stripe i full bredde
    if (tiles.length == 1) return tiles.first.asWide();
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final (i, tile) in tiles.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: tile),
        ],
      ]),
    );
  }
}
