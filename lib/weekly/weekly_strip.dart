import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../services/weekly.dart';
import '../ui/theme.dart';
import 'weekly_screen.dart';

/// «Ukas quiz» på hovedmenyen. Vises bare når serveren har slått den på og en quiz er åpen,
/// så den kan skrus av og på uten ny apputgave.
class WeeklyStrip extends StatefulWidget {
  const WeeklyStrip({super.key, this.api = const WeeklyApi()});

  final WeeklyApi api;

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

  @override
  Widget build(BuildContext context) {
    final s = _status;
    if (s == null || !s.visible) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: AppColors.card.withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.gold, width: s.finished ? 1 : 2),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () async {
              await Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => WeeklyScreen(api: widget.api)));
              await _load();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Row(children: [
                Icon(s.finished ? Icons.check_circle : Icons.newspaper,
                    color: AppColors.gold, size: 24),
                const SizedBox(width: 10),
                const Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text('Ukas quiz',
                        maxLines: 1,
                        style: TextStyle(
                            color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
                  ),
                ),
                Text(
                    s.finished
                        ? '${s.correct}/${s.total}'
                        : s.started
                            ? 'Fortsett'
                            : 'Spill',
                    style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.gold)),
                const Icon(Icons.chevron_right, color: AppColors.gold),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
