import 'dart:math' as math;

import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../services/player_card.dart';
import '../services/profile.dart';
import '../ui/avatar_view.dart';
import '../ui/theme.dart';

const challengeArt = 'assets/art/challenge.webp';
const kickoffArt = 'assets/art/kickoff.webp';

/// Det store utfordringskortet: bilde øverst, gullfelt med tittel, de to spillerne mot
/// hverandre, og knappene sentrert under. Kortet spretter inn, bildet smeller på plass med
/// blink og gnister, og spillerne glir inn (ingenting beveger seg ved redusert bevegelse).
class ChallengeCard extends StatefulWidget {
  const ChallengeCard({
    super.key,
    required this.title,
    required this.message,
    required this.opponent,
    required this.actionLabel,
    required this.onAction,
    required this.secondary,
    this.opponentId,
    this.art = challengeArt,
    this.me,
    this.cards = const PlayerCardsApi(),
  });

  final String title;
  final String message;
  final String opponent;
  final String actionLabel;
  final VoidCallback onAction;

  /// Småknappene under, side om side (tekst og hva den gjør).
  final List<(String, VoidCallback)> secondary;
  final String? opponentId;

  /// Bildet øverst.
  final String art;

  /// Min avatar.
  final Avatar? me;
  final PlayerCardsApi cards;

  @override
  State<ChallengeCard> createState() => _ChallengeCardState();
}

class _ChallengeCardState extends State<ChallengeCard> with SingleTickerProviderStateMixin {
  late final _anim =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));
  Avatar? _their;

  @override
  void initState() {
    super.initState();
    final id = widget.opponentId;
    if (id != null) {
      widget.cards.get(id).then((c) {
        if (mounted && c?.avatar != null) setState(() => _their = c!.avatar);
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _anim.value = 1;
    } else if (!_anim.isAnimating && _anim.value == 0) {
      _anim.forward();
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  /// Hvor langt en del av animasjonen har kommet (0–1).
  double _span(double from, double to) => ((_anim.value - from) / (to - from)).clamp(0.0, 1.0);

  /// Bildet zoomer inn mot ballen, et hvitt blink i smellet og gnister utover.
  Widget _banner() => AspectRatio(
        // lavere bilde på lave skjermer, så knappene vises uten å rulle
        aspectRatio: MediaQuery.sizeOf(context).height < 700 ? 2.8 : 2,
        child: ClipRect(
          child: AnimatedBuilder(
            animation: _anim,
            builder: (context, _) {
              final zoom = 1.45 - 0.45 * Curves.easeOutExpo.transform(_span(0, 0.45));
              final flash = _span(0.12, 0.2) * (1 - _span(0.2, 0.45));
              return Stack(fit: StackFit.expand, children: [
                Transform.scale(
                  scale: zoom,
                  child: Image.asset(widget.art,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const ColoredBox(color: AppColors.pitch)),
                ),
                if (flash > 0) ColoredBox(color: Colors.white.withValues(alpha: 0.75 * flash)),
                CustomPaint(painter: _Sparks(_span(0.18, 1))),
              ]);
            },
          ),
        ),
      );

  Widget _player(Avatar? avatar, String name, double dx) => Expanded(
        child: AnimatedBuilder(
          animation: _anim,
          builder: (context, child) {
            // spillerne kommer inn fra hver sin side
            final t = Curves.easeOutBack.transform(_span(0.2, 0.6));
            return Transform.translate(offset: Offset(dx * (1 - t), 0), child: child);
          },
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (avatar != null)
              AvatarView(avatar, size: 78)
            else
              Container(
                width: 78,
                height: 78,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.tile,
                  border: Border.all(color: AppColors.gold, width: 3),
                ),
                child: Text(name.characters.take(1).toString().toUpperCase(),
                    style: const TextStyle(
                        fontSize: 34, fontWeight: FontWeight.w900, color: AppColors.goldLight)),
              ),
            const SizedBox(height: 6),
            Text(name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _anim,
        builder: (context, child) => Transform.scale(
            scale: 0.7 + 0.3 * Curves.easeOutBack.transform(_span(0, 0.25)), child: child),
        child: _dialog(),
      );

  Widget _dialog() {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppColors.gold, width: 2),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            _banner(),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(gradient: AppColors.goldGradient),
              child: Text(widget.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 25,
                      height: 1.15,
                      fontWeight: FontWeight.w900)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Column(children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _player(_their, widget.opponent, -120),
                  Padding(
                    padding: const EdgeInsets.only(top: 22),
                    child: ScaleTransition(
                      scale: CurvedAnimation(
                          parent: _anim,
                          curve: const Interval(0.45, 1, curve: Curves.elasticOut)),
                      child: const Text('VS',
                          style: TextStyle(
                              fontSize: 30,
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w900,
                              color: AppColors.gold)),
                    ),
                  ),
                  _player(widget.me, 'Deg'.tr, 120),
                ]),
                const SizedBox(height: 14),
                Text(widget.message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 15, height: 1.35)),
                const SizedBox(height: 18),
                // knappen pulserer to ganger når alt har landet
                AnimatedBuilder(
                  animation: _anim,
                  builder: (context, child) => Transform.scale(
                      scale: 1 + 0.05 * math.sin(_span(0.65, 1) * math.pi * 4).abs(),
                      child: child),
                  child: FilledButton.icon(
                    onPressed: widget.onAction,
                    icon: const Icon(Icons.play_arrow),
                    label: Text(widget.actionLabel),
                  ),
                ),
                const SizedBox(height: 4),
                Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                  for (final (label, tap) in widget.secondary)
                    Flexible(child: TextButton(onPressed: tap, child: Text(label))),
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Gnister i gull og hvitt som skytes ut fra midten av bildet og faller litt.
class _Sparks extends CustomPainter {
  _Sparks(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final rnd = math.Random(7); // samme gnister hver gang
    final centre = Offset(size.width / 2, size.height / 2);
    final out = Curves.easeOutCubic.transform(t);
    for (var i = 0; i < 46; i++) {
      final angle = rnd.nextDouble() * math.pi * 2;
      final reach = (0.25 + rnd.nextDouble() * 0.45) * size.width;
      final dir = Offset(math.cos(angle), math.sin(angle));
      final end = centre + dir * reach * out + Offset(0, size.height * 0.35 * t * t);
      final paint = Paint()
        ..color = (i.isEven ? AppColors.goldLighter : Colors.white).withValues(alpha: 1 - t)
        ..strokeWidth = 1.5 + rnd.nextDouble() * 2
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(end - dir * 12 * (1 - t), end, paint);
    }
  }

  @override
  bool shouldRepaint(_Sparks old) => old.t != t;
}
