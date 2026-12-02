import 'package:flutter/widgets.dart';

/// Kaller [onUnlocked] etter [count] trykk på rad (en pause på to sekunder starter på nytt).
class SecretTaps extends StatefulWidget {
  const SecretTaps({super.key, required this.child, required this.onUnlocked, this.count = 15});

  final Widget child;
  final VoidCallback onUnlocked;
  final int count;

  @override
  State<SecretTaps> createState() => _SecretTapsState();
}

class _SecretTapsState extends State<SecretTaps> {
  var _taps = 0;
  DateTime? _last;

  void _tap() {
    final now = DateTime.now();
    if (_last != null && now.difference(_last!) > const Duration(seconds: 2)) _taps = 0;
    _last = now;
    if (++_taps >= widget.count) {
      _taps = 0;
      widget.onUnlocked();
    }
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
      behavior: HitTestBehavior.opaque, onTap: _tap, child: widget.child);
}
