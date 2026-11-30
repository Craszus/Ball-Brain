import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart' hide Text;
import 'package:url_launcher/url_launcher.dart';

import 'l10n/l10n.dart';
import 'services/apk_installer.dart';
import 'services/update_check.dart';
import 'ui/theme.dart';

ApkInstaller? _platformInstaller() => !kIsWeb && Platform.isAndroid ? const ApkInstaller() : null;

/// «Ny versjon tilgjengelig»: på Android henter appen APK-en selv og ber Android installere.
/// Går noe galt, kan man fortsatt laste ned i nettleseren.
Future<void> showUpdateDialog(BuildContext context, AppUpdate update, {ApkInstaller? installer}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) =>
        UpdateDialog(update: update, installer: installer ?? _platformInstaller()),
  );
}

enum _Step { offer, loading, permission, ready, failed }

class UpdateDialog extends StatefulWidget {
  const UpdateDialog({super.key, required this.update, this.installer});

  final AppUpdate update;

  /// null: bare nettleseren (ikke Android).
  final ApkInstaller? installer;

  @override
  State<UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<UpdateDialog> with WidgetsBindingObserver {
  _Step _step = _Step.offer;
  double _progress = 0;
  String? _path;

  bool get _inApp => widget.installer != null && widget.update.url.endsWith('.apk');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // tilbake fra innstillingene med tillatelsen gitt: fortsett av seg selv
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _step == _Step.permission) _install();
  }

  void _set(_Step step) {
    if (mounted) setState(() => _step = step);
  }

  Future<void> _download() async {
    _set(_Step.loading);
    try {
      final installer = widget.installer!;
      _path = await installer.download(widget.update, await installer.dir(), (p) {
        if (mounted) setState(() => _progress = p);
      });
      await _install();
    } catch (_) {
      _set(_Step.failed);
    }
  }

  Future<void> _install() async {
    final installer = widget.installer!;
    try {
      if (!await installer.canInstall()) {
        _set(_Step.permission);
        return;
      }
      _set(_Step.ready);
      await installer.install(_path!);
    } catch (_) {
      _set(_Step.failed);
    }
  }

  void _browser() {
    launchUrl(Uri.parse(widget.update.url), mode: LaunchMode.externalApplication);
    Navigator.pop(context);
  }

  Widget _message(String text) => Text(text, textAlign: TextAlign.center);

  @override
  Widget build(BuildContext context) {
    final build = widget.update.build;
    final Widget content = switch (_step) {
      _Step.offer => _message(_inApp
          ? 'Bygg $build er klar. Trykk «Oppdater», så henter appen den selv.'
          : 'Bygg $build er klar. Last ned og installer for å oppdatere.'),
      _Step.loading => Column(mainAxisSize: MainAxisSize.min, children: [
          _message('Henter oppdateringen …'),
          const SizedBox(height: 14),
          LinearProgressIndicator(
              value: _progress == 0 ? null : _progress,
              minHeight: 10,
              backgroundColor: Colors.black38,
              color: AppColors.gold),
          const SizedBox(height: 6),
          Text('${(_progress * 100).round()} %'),
        ]),
      _Step.permission => _message(
          'Android må få lov til å installere fra Ball Brain. Slå på bryteren, og gå tilbake hit.'),
      _Step.ready => _message('Trykk «Installer» i vinduet fra Android.'),
      _Step.failed =>
        _message('Det gikk ikke. Sjekk nettet og prøv igjen, eller last ned i nettleseren.'),
    };
    final (String, VoidCallback)? main = switch (_step) {
      _Step.offer => _inApp ? ('Oppdater', _download) : ('Last ned', _browser),
      _Step.loading => null,
      _Step.permission => ('Åpne innstillinger', () => widget.installer!.openSettings()),
      _Step.ready => ('Installer', _install),
      _Step.failed => ('Prøv igjen', _download),
    };
    return AlertDialog(
      title: const Text('Ny versjon tilgjengelig', textAlign: TextAlign.center),
      content: content,
      actions: [
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (main != null) FilledButton(onPressed: main.$2, child: Text(main.$1)),
          if (_step == _Step.failed)
            TextButton(onPressed: _browser, child: const Text('Last ned i nettleseren')),
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(_step == _Step.loading ? 'Avbryt' : 'Senere')),
        ]),
      ],
    );
  }
}

/// Legges rundt hovedmenyen: sjekker én gang ved oppstart om det finnes en ny versjon, og
/// viser da en dialog. Gjør ingenting uten nett eller utenfor Android.
class UpdateGate extends StatefulWidget {
  const UpdateGate({super.key, required this.child});

  final Widget child;

  @override
  State<UpdateGate> createState() => _UpdateGateState();
}

class _UpdateGateState extends State<UpdateGate> {
  /// Sjekk bare én gang pr. oppstart, selv om hovedmenyen bygges på nytt.
  static bool _checked = false;

  @override
  void initState() {
    super.initState();
    if (_checked) return;
    _checked = true;
    checkForUpdate().then((update) {
      if (!mounted) return;
      if (update != null) {
        showUpdateDialog(context, update);
      } else {
        // ingen ny versjon: rydd bort filer fra forrige oppdatering
        _platformInstaller()?.cleanUp();
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
