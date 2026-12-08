import 'dart:io';

import 'package:champion_anthology/screens/story_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('storyboard punya 4 panel dengan caption dan gambar yang ada', () {
    expect(storyPanels.length, 4);
    for (final p in storyPanels) {
      expect(p.caption.trim(), isNotEmpty);
      expect(File(p.image).existsSync(), isTrue, reason: 'Tidak ada: ${p.image}');
    }
  });

  test('akhir cerita punya 5 panel dengan caption ASCII dan gambar yang ada', () {
    expect(endingPanels.length, 5);
    for (final p in endingPanels) {
      expect(p.caption.trim(), isNotEmpty);
      expect(p.caption.codeUnits.every((c) => c < 128), isTrue, reason: p.caption);
      expect(File(p.image).existsSync(), isTrue, reason: 'Tidak ada: ${p.image}');
    }
  });
}
