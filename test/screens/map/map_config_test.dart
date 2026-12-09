import 'dart:io';

import 'package:champion_anthology/levels/level_registry.dart';
import 'package:champion_anthology/screens/map/map_config.dart';
import 'package:champion_anthology/screens/map/map_progress.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Konstanta', () {
    test('sesuai rancangan', () {
      expect(MapConfig.finalId, 'final');
      expect(MapConfig.finalStarsRequired, 27);
      expect(MapConfig.contentWidth, 240);
      expect(MapConfig.contentHeight, 1080);
      expect(MapConfig.barHeight, 34);
      expect(MapConfig.nodeSize, 40);
      expect(MapConfig.portraitSize, 32);
      expect(MapConfig.decorSize, 48);
      expect(MapConfig.finalDecorSize, 64);
      expect(MapConfig.nodeSpacingY, 104);
      expect(MapConfig.starsSize, 9);
      expect(MapConfig.pillWidth, 56);
      expect(MapConfig.pillHeight, 12);
      expect(MapTuning.cardSlideMs, 120);
      expect(MapTuning.pulseMs, 1000);
      expect(MapTuning.scrimAlpha, 128);
      expect(MapTuning.cardMaxPercent, 75);
      expect(MapTuning.pathWidth, 6);
      expect(MapTuning.pathDash, 8);
      expect(MapTuning.pathGap, 6);
    });

    test('tidak ada angka desimal di sumber konfigurasi (hanya bilangan bulat)', () {
      final code = File('lib/screens/map/map_config.dart')
          .readAsLinesSync()
          .where((l) => !l.trimLeft().startsWith('//'))
          .join('\n');
      expect(RegExp(r'\d\.\d').hasMatch(code), isFalse);
    });

    test('ambang lawan terakhir masuk akal terhadap bintang maksimum', () {
      expect(MapConfig.finalStarsRequired, greaterThan(0));
      expect(MapConfig.finalStarsRequired, lessThanOrEqualTo(MapProgress.maxStars()));
      expect(MapProgress.maxStars(), 27);
    });
  });

  group('Node', () {
    test('urutan dan tabel posisi memuat id yang sama, tanpa duplikat', () {
      expect(MapConfig.order.toSet().length, MapConfig.order.length);
      expect(MapConfig.nodes.keys.toSet(), MapConfig.order.toSet());
      expect(MapConfig.order.last, MapConfig.finalId);
    });

    test('setiap entri registri punya posisi di peta dan sebaliknya', () {
      expect(levelRegistry.map((l) => l.id).toSet(), MapConfig.order.toSet());
      expect(levelRegistry.length, 10);
    });

    test('tepat satu node terakhir: belum ada permainannya dan tidak dihitung di bintang maksimum', () {
      final finals = levelRegistry.where((l) => l.isFinal).toList();
      expect(finals, hasLength(1));
      expect(finals.single.id, MapConfig.finalId);
      expect(finals.single.available, isTrue);
      expect(finals.single.isRemix, isTrue);
      expect(MapProgress.regularCount(), 9);
    });

    test('urutan peta mengikuti urutan rilis di registri', () {
      final regular = levelRegistry.where((l) => !l.isFinal).map((l) => l.id).toList();
      expect(MapConfig.order.sublist(0, 9), regular);
    });

    test('zig-zag: x bergantian 72 dan 168, y naik 104 per node, node terakhir di tengah', () {
      for (var i = 0; i < 9; i++) {
        final c = MapConfig.nodes[MapConfig.order[i]]!.center;
        expect(c.dx, i.isEven ? 72 : 168, reason: 'node ${i + 1}');
        expect(c.dy, 70 + i * MapConfig.nodeSpacingY, reason: 'node ${i + 1}');
      }
      final last = MapConfig.nodes[MapConfig.finalId]!.center;
      expect(last.dx, 120);
      expect(last.dy, 1006);
    });

    test('dekorasi lawan reguler di sisi seberang pada y yang sama', () {
      for (final id in MapConfig.order.sublist(0, 9)) {
        final spec = MapConfig.nodes[id]!;
        expect(spec.decor.dx, MapConfig.contentWidth - spec.center.dx, reason: id);
        expect(spec.decor.dy, spec.center.dy, reason: id);
      }
    });

    test('nama pendek tiap lawan sesuai rancangan dan muat di pil (maks 8 huruf)', () {
      final names = {
        'fight': 'Tika',
        'genius': 'Bob',
        'maze': 'Asep',
        'cooking': 'Chef',
        'archery': 'Bima',
        'gambler': 'Lexi',
        'rhythm': 'Rhea',
        'memory': 'Mira',
        'runner': 'Dash',
        'final': 'Master',
      };
      names.forEach((id, name) {
        expect(levelById(id)!.shortName, name, reason: id);
        expect(name.length * 6, lessThanOrEqualTo(MapConfig.pillWidth.toInt() - 8), reason: id);
      });
    });
  });
}
