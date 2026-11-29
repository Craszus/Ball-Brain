import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart' hide Text;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../services/feedback.dart';
import '../services/stats.dart';
import 'theme.dart';
import 'trophy_badge.dart';

/// Viser nye pokaler, én om gangen, når skjermen den ligger rundt er øverst og [enabled].
///
/// Legges rundt skjermer der en runde eller kamp slutter, så feiringen aldri kommer midt i et
/// spørsmål. Pokalene venter i [trophyQueueProvider] til noen viser dem.
class TrophyWatcher extends ConsumerStatefulWidget {
  const TrophyWatcher({super.key, required this.child, this.enabled = true, this.onDone});

  final Widget child;
  final bool enabled;

  /// Kalles når feiringen er lukket.
  final VoidCallback? onDone;

  /// Tiden resultatet får stå før første pokal kommer.
  static const delay = Duration(milliseconds: 700);

  @override
  ConsumerState<TrophyWatcher> createState() => _TrophyWatcherState();
}

class _TrophyWatcherState extends ConsumerState<TrophyWatcher> {
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _show() async {
    _timer = null;
    if (!mounted || !widget.enabled || ModalRoute.of(context)?.isCurrent == false) return;
    final list = ref.read(trophyQueueProvider.notifier).take();
    if (list.isEmpty) return;
    final feedback = ref.read(feedbackProvider);
    await showTrophyCelebration(context, list,
        onCard: () => unawaited(feedback.play(Effect.levelUp)));
    if (mounted) widget.onDone?.call();
  }

  @override
  Widget build(BuildContext context) {
    final waiting = ref.watch(trophyQueueProvider).isNotEmpty;
    // gir ny bygging når skjermen blir øverst igjen
    final current = ModalRoute.isCurrentOf(context) ?? true;
    if (waiting && widget.enabled && current) {
      _timer ??= Timer(TrophyWatcher.delay, _show);
    } else {
      _timer?.cancel();
      _timer = null;
    }
    return widget.child;
  }
}

/// Fullskjerms feiring: ett kort per pokal.
Future<void> showTrophyCelebration(BuildContext context, List<Trophy> list,
        {VoidCallback? onCard}) =>
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.9),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (_, _, _) => TrophyCelebration(trophies: list, onCard: onCard),
    );

class TrophyCelebration extends StatefulWidget {
  const TrophyCelebration({super.key, required this.trophies, this.onCard});

  final List<Trophy> trophies;

  /// Kalles hver gang et nytt kort kommer (lyd og vibrasjon).
  final VoidCallback? onCard;

  @override
  State<TrophyCelebration> createState() => _TrophyCelebrationState();
}

class _TrophyCelebrationState extends State<TrophyCelebration>
    with SingleTickerProviderStateMixin {
  /// Går én gang for hvert kort og stopper så (ingen evig animasjon som tapper batteriet).
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 4500));
  int _index = 0;
  List<_Spark> _sparks = const [];
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _start();
  }

  void _start() {
    _sparks = _makeSparks(_index);
    // «reduser bevegelse» på telefonen: vis kortet ferdig, uten animasjon
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
    } else {
      _c.forward(from: 0);
    }
    widget.onCard?.call();
  }

  void _next() {
    if (_index + 1 >= widget.trophies.length) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _index++);
    _start();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  static const _confetti = [
    AppColors.gold,
    AppColors.goldLight,
    AppColors.goldLighter,
    Colors.white,
    AppColors.grass,
  ];

  /// En stor eksplosjon fra pokalen, tre fyrverkerier etterpå og konfettiregn.
  static List<_Spark> _makeSparks(int seed) {
    final rnd = math.Random(seed + 11);
    Color color() => _confetti[rnd.nextInt(_confetti.length)];
    List<_Spark> burst(Offset at, double start, int n, double speed, {bool dots = false}) => [
          for (var i = 0; i < n; i++)
            _Spark(
              origin: at,
              start: start,
              angle: rnd.nextDouble() * math.pi * 2,
              speed: speed * (0.35 + rnd.nextDouble() * 0.65),
              size: dots ? 3 + rnd.nextDouble() * 4 : 7 + rnd.nextDouble() * 9,
              spin: (rnd.nextDouble() - 0.5) * 24,
              color: color(),
              dot: dots,
            )
        ];
    return [
      ...burst(const Offset(0.5, 0.36), 0.07, 150, 1.15),
      ...burst(const Offset(0.18, 0.18), 0.24, 45, 0.55, dots: true),
      ...burst(const Offset(0.83, 0.24), 0.38, 45, 0.55, dots: true),
      ...burst(const Offset(0.5, 0.1), 0.52, 55, 0.65, dots: true),
      // regn ovenfra
      for (var i = 0; i < 60; i++)
        _Spark(
          origin: Offset(rnd.nextDouble(), -0.05),
          start: 0.2 + rnd.nextDouble() * 0.45,
          angle: math.pi / 2,
          speed: 0.15 + rnd.nextDouble() * 0.2,
          size: 6 + rnd.nextDouble() * 7,
          spin: (rnd.nextDouble() - 0.5) * 18,
          color: color(),
          dot: false,
        ),
    ];
  }

  static const _tierNames = {
    TrophyTier.bronze: 'BRONSEPOKAL',
    TrophyTier.silver: 'SØLVPOKAL',
    TrophyTier.gold: 'GULLPOKAL',
  };

  static const _tierColors = {
    TrophyTier.bronze: Color(0xFFD08A4E),
    TrophyTier.silver: Color(0xFFD5DEE6),
    TrophyTier.gold: AppColors.gold,
  };

  /// Hvor langt animasjonen har kommet mellom [from] og [to], som 0–1.
  double _part(double from, double to, [Curve curve = Curves.linear]) =>
      curve.transform(((_c.value - from) / (to - from)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    final t = widget.trophies[_index];
    final color = _tierColors[t.tier]!;
    final many = widget.trophies.length > 1;
    final last = _index + 1 >= widget.trophies.length;
    final short = MediaQuery.sizeOf(context).height < 640;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _next();
      },
      child: Material(
        type: MaterialType.transparency,
        child: Stack(children: [
          // stråler bak kortet
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(painter: _RaysPainter(_c, color)),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 380),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    AnimatedBuilder(
                      animation: _c,
                      builder: (_, child) => Transform.scale(
                          scale: 0.3 + 0.7 * _part(0, 0.18, Curves.elasticOut), child: child),
                      child: const Text('NY POKAL!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 3,
                              color: AppColors.gold,
                              shadows: [Shadow(color: Colors.black, blurRadius: 12)])),
                    ),
                    SizedBox(height: short ? 10 : 18),
                    // kortet snurrer inn
                    AnimatedBuilder(
                      key: ValueKey(_index),
                      animation: _c,
                      builder: (_, child) {
                        final flip = 1 - _part(0, 0.2, Curves.easeOutBack);
                        return Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.0012)
                            ..rotateY(flip * math.pi * 1.5),
                          child: Transform.scale(
                              scale: _part(0, 0.16, Curves.easeOut), child: child),
                        );
                      },
                      child: _card(t, color, short),
                    ),
                    SizedBox(height: short ? 12 : 22),
                    if (many)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text('${_index + 1} av ${widget.trophies.length}',
                            style: const TextStyle(color: AppColors.textSecondary)),
                      ),
                    FilledButton(
                      onPressed: _next,
                      child: Text(last ? 'Fortsett' : 'Neste pokal'),
                    ),
                    if (widget.trophies.length - _index > 2)
                      TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Hopp over alle')),
                  ]),
                ),
              ),
            ),
          ),
          // konfettien ligger øverst, men tar ikke imot trykk
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(painter: _BurstPainter(_c, _sparks)),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _card(Trophy t, Color color, bool short) {
    final size = short ? 130.0 : 190.0;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, short ? 14 : 24, 20, short ? 14 : 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A6B4D), Color(0xFF0A3326)],
        ),
        border: Border.all(color: color, width: 3),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.65), blurRadius: 45, spreadRadius: 4)
        ],
      ),
      child: Column(children: [
        Text(_tierNames[t.tier]!,
            style: TextStyle(
                fontSize: 13, letterSpacing: 4, fontWeight: FontWeight.w900, color: color)),
        SizedBox(height: short ? 8 : 14),
        // pokalen spretter ut av kortet og vugger
        AnimatedBuilder(
          animation: _c,
          builder: (_, child) {
            final pop = _part(0.12, 0.42, Curves.elasticOut);
            final wiggle = math.sin(_part(0.4, 0.75) * math.pi * 6) * 0.09 * (1 - _part(0.4, 0.75));
            return Transform.rotate(
                angle: wiggle, child: Transform.scale(scale: 0.2 + 0.8 * pop, child: child));
          },
          child: TrophyBadge(tier: t.tier, asset: t.asset, size: size),
        ),
        SizedBox(height: short ? 8 : 16),
        Text(t.title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white)),
        const SizedBox(height: 6),
        Text(t.description,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, color: AppColors.textSecondary)),
      ]),
    );
  }
}

/// Solstråler som dreier sakte bak kortet.
class _RaysPainter extends CustomPainter {
  _RaysPainter(this.anim, this.color) : super(repaint: anim);

  final Animation<double> anim;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.4);
    final grow = Curves.easeOut.transform((anim.value / 0.25).clamp(0.0, 1.0));
    final radius = size.longestSide * grow;
    if (radius <= 0) return;
    final paint = Paint()
      ..shader = RadialGradient(colors: [
        color.withValues(alpha: 0.38),
        color.withValues(alpha: 0),
      ]).createShader(Rect.fromCircle(center: center, radius: radius));
    const rays = 14;
    const step = math.pi * 2 / rays;
    final turn = anim.value * 0.9;
    for (var i = 0; i < rays; i++) {
      canvas.drawPath(
        Path()
          ..moveTo(center.dx, center.dy)
          ..arcTo(Rect.fromCircle(center: center, radius: radius), turn + i * step, step * 0.45,
              false)
          ..close(),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RaysPainter old) => old.color != color;
}

class _Spark {
  const _Spark({
    required this.origin,
    required this.start,
    required this.angle,
    required this.speed,
    required this.size,
    required this.spin,
    required this.color,
    required this.dot,
  });

  /// Andel av skjermbredden og -høyden.
  final Offset origin;
  final double start, angle, speed, size, spin;
  final Color color;

  /// Rund gnist (fyrverkeri) eller papirbit (konfetti).
  final bool dot;
}

/// Eksplosjonen: glimt, trykkbølge og biter som skytes ut og faller ned.
class _BurstPainter extends CustomPainter {
  _BurstPainter(this.anim, this.sparks) : super(repaint: anim);

  final Animation<double> anim;
  final List<_Spark> sparks;

  @override
  void paint(Canvas canvas, Size size) {
    final t = anim.value;
    final center = Offset(size.width * 0.5, size.height * 0.36);

    final flash = (t - 0.07) / 0.1;
    if (flash > 0 && flash < 1) {
      canvas.drawRect(Offset.zero & size,
          Paint()..color = Colors.white.withValues(alpha: 0.55 * (1 - flash)));
    }
    for (final from in const [0.07, 0.13]) {
      final ring = (t - from) / 0.2;
      if (ring > 0 && ring < 1) {
        canvas.drawCircle(
          center,
          size.width * 0.8 * Curves.easeOut.transform(ring),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 14 * (1 - ring)
            ..color = AppColors.goldLighter.withValues(alpha: 1 - ring),
        );
      }
    }

    final paint = Paint();
    for (final s in sparks) {
      // tid siden denne biten ble skutt ut, som andel av resten av animasjonen
      final age = (t - s.start) / (1 - s.start);
      if (age <= 0 || age >= 1) continue;
      // farten bremses raskt, og tyngden tar over etter hvert
      final out = (1 - math.pow(1 - age, 3)) * s.speed * size.width * 0.75;
      final fall = age * age * size.height * (s.dot ? 0.12 : 0.45);
      final sway = math.sin(age * 12 + s.spin) * 8 * age;
      final pos = Offset(
        s.origin.dx * size.width + math.cos(s.angle) * out + sway,
        s.origin.dy * size.height + math.sin(s.angle) * out + fall,
      );
      paint.color = s.color.withValues(alpha: (1 - math.pow(age, 3)).toDouble().clamp(0.0, 1.0));
      if (s.dot) {
        canvas.drawCircle(pos, s.size * (1 - age * 0.6), paint);
      } else {
        canvas.save();
        canvas.translate(pos.dx, pos.dy);
        canvas.rotate(age * s.spin);
        // flipper rundt, så papirbiten ser ut til å blafre
        canvas.scale(1, math.cos(age * 18 + s.spin).abs() * 0.8 + 0.2);
        canvas.drawRect(
            Rect.fromCenter(center: Offset.zero, width: s.size, height: s.size * 0.6), paint);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter old) => old.sparks != sparks;
}
