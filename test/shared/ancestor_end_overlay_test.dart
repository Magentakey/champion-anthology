import 'package:champion_anthology/shared/widgets/level_overlays.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, Size size, {required bool passed}) async {
  tester.view.physicalSize = Size(size.width * 3, size.height * 3);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: AncestorEndOverlay(level: 7, passed: passed, onRetry: () {}, onExit: () {}),
      ),
    ),
  );
}

void main() {
  for (final size in const [Size(360, 800), Size(800, 360), Size(412, 915)]) {
    testWidgets('teks hasil level terpusat di tengah layar ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
      await _pump(tester, size, passed: true);
      final middle = size.width / 2;
      for (final key in const ['ancestor_end_level', 'ancestor_end_result']) {
        final box = tester.getRect(find.byKey(ValueKey(key)));
        expect((box.center.dx - middle).abs(), lessThan(1), reason: key);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('hasil gagal juga terpusat', (tester) async {
    await _pump(tester, const Size(360, 800), passed: false);
    final box = tester.getRect(find.byKey(const ValueKey('ancestor_end_result')));
    expect((box.center.dx - 180).abs(), lessThan(1));
  });
}
