import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'l10n/l10n.dart';
import 'ui/football.dart';
import 'ui/theme.dart';
import 'ui/snack.dart';

/// Lenken QR-koden peker til. Standard er siste utgave på GitHub (med APK til Android); den
/// byttes til appens side i Google Play/App Store når appen er publisert, ved bygging med
/// `--dart-define=APP_SHARE_URL=https://...`.
const appShareUrl = String.fromEnvironment('APP_SHARE_URL',
    defaultValue: 'https://github.com/Craszus/Ball-Brain/releases/latest');

/// Nettversjonen, som brukes på iPhone (legges på Hjem-skjermen).
const iphoneShareUrl = String.fromEnvironment('IPHONE_SHARE_URL',
    defaultValue: 'https://craszus.github.io/Ball-Brain/');

/// «Del appen»: en QR-kode vennene kan skanne, og en lenke som kan kopieres.
class ShareScreen extends StatefulWidget {
  const ShareScreen({super.key, this.url = appShareUrl, this.iphoneUrl = iphoneShareUrl});

  final String url;
  final String iphoneUrl;

  @override
  State<ShareScreen> createState() => _ShareScreenState();
}

class _ShareScreenState extends State<ShareScreen> {
  // nettversjonen brukes mest på iPhone, så den starter der
  bool _iphone = kIsWeb;

  @override
  Widget build(BuildContext context) {
    final url = _iphone ? widget.iphoneUrl : widget.url;
    return PitchScaffold(
      title: 'Del appen',
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, icon: Icon(Icons.android), label: Text('Android')),
              ButtonSegment(value: true, icon: Icon(Icons.phone_iphone), label: Text('iPhone')),
            ],
            selected: {_iphone},
            onSelectionChanged: (v) => setState(() => _iphone = v.first),
          ),
          const SizedBox(height: 18),
          Text(
              _iphone
                  ? 'Skann med kameraet på iPhone, trykk Del og velg «Legg til på Hjem-skjerm».'
                  : 'La en venn skanne koden for å laste ned Ball Brain.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, height: 1.3)),
          const SizedBox(height: 22),
          Center(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.gold, width: 3),
              ),
              child: QrImageView(
                data: url,
                version: QrVersions.auto,
                size: 240,
                backgroundColor: Colors.white,
                eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.pitch),
                dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square, color: AppColors.pitch),
                semanticsLabel: 'QR-kode til Ball Brain'.tr,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(url,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: '${'Spill Ball Brain med meg!'.tr} $url'));
              ScaffoldMessenger.of(context)
                  .showSnackBar(appSnack('Kopiert'));
            },
            icon: const Icon(Icons.copy, size: 18),
            label: const Text('Kopier lenke'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
          ),
        ],
      ),
    );
  }
}
