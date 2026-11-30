import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';

import 'update_check.dart';

/// Henter og installerer en ny APK uten å gå om nettleseren (Android, se MainActivity.kt).
/// Filen ligger i appens mellomlager, så ingenting havner i Nedlastinger.
class ApkInstaller {
  const ApkInstaller();

  static const _channel = MethodChannel('ball_brain/update');

  Future<String> dir() async => (await _channel.invokeMethod<String>('dir'))!;

  /// Har brukeren tillatt at Ball Brain installerer apper?
  Future<bool> canInstall() async => await _channel.invokeMethod<bool>('canInstall') ?? false;

  Future<void> openSettings() => _channel.invokeMethod('openSettings');

  /// Ber Android installere. Brukeren får Androids eget spørsmål.
  Future<void> install(String path) => _channel.invokeMethod('install', {'path': path});

  /// Sletter gamle nedlastinger (når appen er oppdatert).
  Future<void> cleanUp() async {
    try {
      for (final f in Directory(await dir()).listSync()) {
        f.deleteSync(recursive: true);
      }
    } catch (_) {}
  }

  /// Laster ned [update] til [folder] og gir filstien. [progress] går fra 0 til 1.
  /// Kaster hvis nedlastingen er ufullstendig eller ikke stemmer med sjekksummen.
  Future<String> download(AppUpdate update, String folder, void Function(double) progress) async {
    final file = File('$folder/BallBrain-${update.build}.apk');
    // allerede hentet (f.eks. om Android startet appen på nytt etter tillatelsen)
    if (update.sha256 != null && file.existsSync() && await _hash(file) == update.sha256) {
      progress(1);
      return file.path;
    }
    final part = File('${file.path}.part');
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    IOSink? out;
    try {
      final req = await client.getUrl(Uri.parse(update.url));
      final res = await req.close().timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) throw HttpException('HTTP ${res.statusCode}');
      final total = res.contentLength > 0 ? res.contentLength : update.size;
      out = part.openWrite();
      var got = 0;
      var shown = 0.0;
      await for (final chunk in res.timeout(const Duration(seconds: 30))) {
        out.add(chunk);
        got += chunk.length;
        if (total > 0) {
          final p = (got / total).clamp(0.0, 1.0);
          if (p - shown >= 0.01 || p == 1) progress(shown = p);
        }
      }
      await out.close();
      out = null;
      if (total > 0 && got != total) throw const HttpException('ufullstendig nedlasting');
      if (update.sha256 != null && await _hash(part) != update.sha256) {
        throw const HttpException('feil sjekksum');
      }
      progress(1); // også når serveren ikke oppgir størrelsen
      if (file.existsSync()) file.deleteSync();
      return part.renameSync(file.path).path;
    } finally {
      try {
        await out?.close();
      } catch (_) {}
      if (part.existsSync()) part.deleteSync();
      client.close(force: true);
    }
  }

  static Future<String> _hash(File f) async => (await sha256.bind(f.openRead()).first).toString();
}
