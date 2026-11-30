import 'package:ball_brain/ui/football.dart';
import 'package:ball_brain/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('lang overskrift vises helt, uten å gå inn i poengene', (tester) async {
    tester.view.physicalSize = const Size(360, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(),
      home: Navigator(
        onGenerateInitialRoutes: (_, _) => [
          MaterialPageRoute<void>(builder: (_) => const SizedBox()),
          // med tilbakepil, slik som i spillet
          MaterialPageRoute<void>(
              builder: (_) => const PitchScaffold(
                  title: 'Gjett spilleren', actions: [ScoreChip(12)], body: SizedBox())),
        ],
      ),
    ));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    final title = find.text('GJETT SPILLEREN');
    expect(tester.renderObject<RenderBox>(title).size.width,
        greaterThanOrEqualTo(tester.renderObject<RenderBox>(title).getMaxIntrinsicWidth(100) - 1));
    expect(tester.getRect(title).right, lessThanOrEqualTo(tester.getRect(find.text('12 p')).left));
    expect(tester.getRect(title).left, greaterThanOrEqualTo(40));
  });
}
