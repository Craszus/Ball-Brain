import 'dart:convert';
import 'dart:io';

import 'package:ball_brain/l10n/l10n.dart';
import 'package:ball_brain/services/apk_installer.dart';
import 'package:ball_brain/services/update_check.dart';
import 'package:ball_brain/ui/theme.dart';
import 'package:ball_brain/update_prompt.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:crypto/crypto.dart';

class FakeInstaller extends ApkInstaller {
  bool allowed = false;
  bool fail = false;
  final installed = <String>[];

  @override
  Future<String> dir() async => '/tmp';
  @override
  Future<bool> canInstall() async => allowed;
  @override
  Future<void> openSettings() async {}
  @override
  Future<void> install(String path) async => installed.add(path);
  @override
  Future<String> download(AppUpdate u, String folder, void Function(double) progress) async {
    if (fail) throw const HttpException('nei');
    progress(1);
    return '/tmp/ny.apk';
  }
}

Map<String, dynamic> release({String body = 'Bygg 12 fra abc1234.', String name = 'siste', List assets = const [
  {'name': 'BallBrain.apk', 'browser_download_url': 'https://example.com/BallBrain.apk'}
]}) =>
    {'body': body, 'name': name, 'html_url': 'https://example.com/release', 'assets': assets};

void main() {
  test('nyere bygg gir oppdatering med direkte APK-lenke', () {
    final u = parseLatestRelease(release(), 5);
    expect(u, isNotNull);
    expect(u!.build, 12);
    expect(u.url, 'https://example.com/BallBrain.apk');
  });

  test('samme eller eldre bygg gir ingen oppdatering', () {
    expect(parseLatestRelease(release(), 12), isNull);
    expect(parseLatestRelease(release(), 40), isNull);
  });

  test('byggnummer kan stå i tittelen, og uten APK brukes utgavesiden', () {
    final u = parseLatestRelease(release(body: '', name: 'Ball Brain – siste bygg (7)', assets: const []), 3);
    expect(u!.build, 7);
    expect(u.url, 'https://example.com/release');
  });

  test('utgave uten byggnummer eller lenke ignoreres', () {
    expect(parseLatestRelease(release(body: 'Hei', name: 'v1'), 1), isNull);
    expect(parseLatestRelease({'body': 'Bygg 9', 'assets': const []}, 1), isNull);
  });

  test('sjekksum og størrelse leses fra utgaven', () {
    final u = parseLatestRelease(
        release(assets: const [
          {'name': 'a.apk', 'browser_download_url': 'https://x/a.apk', 'digest': 'sha256:abc', 'size': 5}
        ]),
        1);
    expect(u!.sha256, 'abc');
    expect(u.size, 5);
  });

  test('nedlasting: riktig sjekksum lagres, feil sjekksum forkastes', () async {
    // testbindingen stenger ellers all nettrafikk, også til den lokale testserveren
    final mocked = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = mocked);
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((r) async {
      r.response.add(utf8.encode('apk-innhold'));
      await r.response.close();
    });
    final folder = Directory.systemTemp.createTempSync('bb');
    addTearDown(() async {
      await server.close(force: true);
      folder.deleteSync(recursive: true);
    });
    final url = 'http://127.0.0.1:${server.port}/a.apk';
    final good = sha256.convert(utf8.encode('apk-innhold')).toString();
    var progress = 0.0;
    final path = await const ApkInstaller()
        .download(AppUpdate(build: 7, url: url, sha256: good), folder.path, (p) => progress = p);
    expect(File(path).readAsStringSync(), 'apk-innhold');
    expect(progress, 1);
    await expectLater(
        const ApkInstaller()
            .download(AppUpdate(build: 8, url: url, sha256: 'feil'), folder.path, (_) {}),
        throwsA(isA<HttpException>()));
    expect(folder.listSync().length, 1);
  });

  testWidgets('oppdatering i appen: hent, gi tillatelse, installer', (tester) async {
    final installer = FakeInstaller();
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(),
      home: const Scaffold(),
    ));
    showUpdateDialog(tester.element(find.byType(Scaffold)),
        const AppUpdate(build: 12, url: 'https://example.com/a.apk'),
        installer: installer);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Oppdater'));
    await tester.pumpAndSettle();
    expect(find.text('Åpne innstillinger'), findsOneWidget);
    await tester.tap(find.text('Åpne innstillinger'));
    installer.allowed = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(installer.installed, ['/tmp/ny.apk']);
    expect(find.text('Installer'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('går nedlastingen galt, kan man prøve igjen eller bruke nettleseren',
      (tester) async {
    await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: const Scaffold()));
    showUpdateDialog(tester.element(find.byType(Scaffold)),
        const AppUpdate(build: 12, url: 'https://example.com/a.apk'),
        installer: FakeInstaller()..fail = true);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Oppdater'));
    await tester.pumpAndSettle();
    expect(find.text('Prøv igjen'), findsOneWidget);
    expect(find.text('Last ned i nettleseren'), findsOneWidget);
  });

  testWidgets('dialogen viser byggnummer og knappene Last ned / Senere', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(),
      home: Builder(
        builder: (ctx) => Scaffold(
          body: TextButton(
            onPressed: () => showUpdateDialog(
                ctx, const AppUpdate(build: 12, url: 'https://example.com/a.apk')),
            child: const Text('åpne'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('åpne'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Ny versjon tilgjengelig'), findsOneWidget);
    expect(find.text('Bygg 12 er klar. Last ned og installer for å oppdatere.'), findsOneWidget);
    expect(find.text('Last ned'), findsOneWidget);
    await tester.tap(find.text('Senere'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Ny versjon tilgjengelig'), findsNothing);
  });
}
