import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Testmodus: alle svar blir riktige i fotballquiz, sortering, bildequiz og geografi, og
/// ingenting sendes til rangeringene. Slås på med 15 trykk på ballen på hovedmenyen, men bare i
/// testbygg: `--dart-define=TEST_MODE=true`. Utgitte versjoner har den ikke.
const _builtForTesting = bool.fromEnvironment('TEST_MODE');

final testModeAllowedProvider = Provider<bool>((_) => _builtForTesting);

/// Huskes ikke: av igjen når appen startes på nytt.
class TestMode extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
}

final testModeProvider = NotifierProvider<TestMode, bool>(TestMode.new);
