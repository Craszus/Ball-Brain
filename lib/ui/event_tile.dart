import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import 'theme.dart';

/// En av rutene mellom nivåkortet og spillknappene (dagens utfordring og ukas quiz).
/// Uspilt lyser den i gull; spilt får den hake og tynnere kant.
class EventTile extends StatelessWidget {
  const EventTile({
    super.key,
    required this.icon,
    required this.title,
    required this.status,
    required this.done,
    required this.onTap,
    this.streak = 0,
    this.wide = false,
  });

  /// Lav stripe i full bredde, når ruten står alene (så spillknappene ikke blir små).
  final bool wide;

  EventTile asWide() => EventTile(
      key: key,
      icon: icon,
      title: title,
      status: status,
      done: done,
      onTap: onTap,
      streak: streak,
      wide: true);

  final IconData icon;
  final String title;
  /// Tom når det ikke er noe å fortelle (uspilt: gullgløden viser det).
  final String status;
  final bool done;
  final VoidCallback onTap;

  /// «På rad»-merket vises fra to dager.
  final int streak;

  List<Widget> get _fire => [
        if (streak > 1) ...[
          const Icon(Icons.local_fire_department, color: Color(0xFFFF8F00), size: 17),
          Text('$streak',
              style: const TextStyle(
                  color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900)),
        ],
      ];

  Widget _title(double size) => Text(title,
      maxLines: 1,
      style: TextStyle(color: Colors.white, fontSize: size, fontWeight: FontWeight.w900));

  Widget _status() => Text(status,
      style: const TextStyle(color: AppColors.gold, fontSize: 13, fontWeight: FontWeight.w900));

  Widget _row() => Row(children: [
        Icon(done ? Icons.check_circle : icon, color: AppColors.gold, size: 24),
        const SizedBox(width: 10),
        Expanded(
          child: FittedBox(
              fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: _title(17)),
        ),
        ..._fire,
        if (status.isNotEmpty) ...[const SizedBox(width: 10), _status()],
        const Icon(Icons.chevron_right, color: AppColors.gold),
      ]);

  Widget _column() => Column(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: AppColors.gold, size: 24),
        const SizedBox(height: 2),
        // lange navn (andre språk) skaleres ned i stedet for å brytes
        FittedBox(fit: BoxFit.scaleDown, child: _title(15)),
        const SizedBox(height: 2),
        if (status.isNotEmpty || streak > 1) FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (done) ...[
              const Icon(Icons.check_circle, color: AppColors.gold, size: 15),
              const SizedBox(width: 4),
            ],
            if (status.isNotEmpty) _status(),
            if (streak > 1 && status.isNotEmpty) const SizedBox(width: 8),
            ..._fire,
          ]),
        ),
      ]);

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: AppColors.card,
            gradient: done
                ? null
                : LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color.lerp(AppColors.card, AppColors.gold, 0.36)!,
                      Color.lerp(AppColors.card, AppColors.gold, 0.12)!,
                    ],
                  ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.gold, width: done ? 1 : 2),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: wide ? 14 : 8, vertical: 6),
              child: wide ? _row() : _column(),
            ),
          ),
        ),
      );
}
