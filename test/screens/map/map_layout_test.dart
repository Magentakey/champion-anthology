import 'package:champion_anthology/screens/map/map_config.dart';
import 'package:champion_anthology/screens/map/map_layout.dart';
import 'package:champion_anthology/screens/map/map_path_painter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const regular = ['fight', 'genius', 'maze', 'cooking', 'archery', 'gambler', 'rhythm', 'memory', 'runner'];

  group('Bentuk node', () {
    test('kotak node 40 x 40 berpusat di koordinat, blok 56 x 67 memuat node', () {
      for (final id in MapConfig.order) {
        final node = MapLayout.nodeRect(id);
        final block = MapLayout.blockRect(id);
        expect(node.width, 40);
        expect(node.height, 40);
        expect(node.center, MapLayout.center(id));
        expect(block.width, 56);
        expect(block.height, 67);
        expect(block.left <= node.left && block.right >= node.right, isTrue, reason: id);
        expect(block.top < node.top && block.bottom > node.bottom, isTrue, reason: id);
        expect(MapLayout.hitRect(id), block);
      }
    });

    test('semua blok dan dekorasi berada di dalam konten peta', () {
      for (final id in MapConfig.order) {
        for (final r in [MapLayout.blockRect(id), MapLayout.decorRect(id)]) {
          expect(r.left >= 0 && r.right <= MapConfig.contentWidth, isTrue, reason: '$id $r');
          expect(r.top >= 0 && r.bottom <= MapConfig.contentHeight, isTrue, reason: '$id $r');
        }
      }
    });

    test('ukuran dekorasi: 48 untuk lawan, 64 untuk kastil', () {
      for (final id in regular) {
        final r = MapLayout.decorRect(id);
        expect([r.width, r.height], [48, 48], reason: id);
      }
      final castle = MapLayout.decorRect(MapConfig.finalId);
      expect([castle.width, castle.height], [64, 64]);
    });
  });

  group('Tidak saling menimpa', () {
    test('blok node tidak tumpang tindih dan berjarak minimal 30 px secara vertikal', () {
      for (var i = 0; i < MapConfig.order.length; i++) {
        for (var j = i + 1; j < MapConfig.order.length; j++) {
          final a = MapLayout.blockRect(MapConfig.order[i]);
          final b = MapLayout.blockRect(MapConfig.order[j]);
          expect(a.overlaps(b), isFalse, reason: '${MapConfig.order[i]} dan ${MapConfig.order[j]}');
        }
        if (i + 1 < MapConfig.order.length) {
          final a = MapLayout.blockRect(MapConfig.order[i]);
          final b = MapLayout.blockRect(MapConfig.order[i + 1]);
          expect(b.top - a.bottom, greaterThanOrEqualTo(30), reason: 'jarak ${MapConfig.order[i]}');
        }
      }
    });

    test('dekorasi tidak menimpa blok node mana pun (kecuali kastil di belakang node terakhir) dan antar-dekorasi', () {
      for (final id in MapConfig.order) {
        final decor = MapLayout.decorRect(id);
        for (final other in MapConfig.order) {
          if (id == MapConfig.finalId && other == MapConfig.finalId) continue; // kastil memang di belakang node
          expect(decor.overlaps(MapLayout.blockRect(other)), isFalse, reason: 'dekorasi $id dan blok $other');
        }
        for (final other in MapConfig.order) {
          if (other == id) continue;
          expect(decor.overlaps(MapLayout.decorRect(other)), isFalse, reason: 'dekorasi $id dan $other');
        }
      }
    });
  });

  group('Jalur', () {
    test('sembilan ruas menghubungkan pusat node berurutan', () {
      final segments = MapLayout.pathSegments();
      expect(segments, hasLength(9));
      for (var i = 0; i < segments.length; i++) {
        expect(segments[i].$1, MapLayout.center(MapConfig.order[i]));
        expect(segments[i].$2, MapLayout.center(MapConfig.order[i + 1]));
      }
    });

    test('titik cap berada di piksel logis bulat dan di dalam konten', () {
      final stamps = MapPathPainter.stamps();
      expect(stamps, isNotEmpty);
      for (final p in stamps) {
        expect(p.dx, p.dx.roundToDouble());
        expect(p.dy, p.dy.roundToDouble());
        expect(p.dx >= 0 && p.dx <= 240 && p.dy >= 0 && p.dy <= 1080, isTrue, reason: '$p');
      }
    });

    test('pola putus-putus: ada potongan dan ada jeda (lebih sedikit titik daripada jalur penuh)', () {
      var fullLength = 0.0;
      for (final (a, b) in MapLayout.pathSegments()) {
        fullLength += (b - a).distance;
      }
      final stamps = MapPathPainter.stamps();
      final solid = fullLength / 2; // satu cap tiap 2 px bila tanpa jeda
      expect(stamps.length, lessThan(solid));
      expect(stamps.length, greaterThan(solid * 0.45));
    });
  });

  group('Posisi gulir awal', () {
    const u = 1.5;
    const viewport = 749.0;
    const maxOffset = MapConfig.contentHeight * u - viewport;

    test('tanpa id atau id tidak dikenal mulai dari atas', () {
      expect(MapLayout.initialOffset(viewportHeight: viewport, u: u), 0);
      expect(MapLayout.initialOffset(viewportHeight: viewport, u: u, id: 'hilang'), 0);
    });

    test('node dipusatkan di layar bila ada ruang gulir', () {
      final offset = MapLayout.initialOffset(viewportHeight: viewport, u: u, id: 'maze');
      expect(offset, closeTo(278 * u - viewport / 2, 1e-9));
    });

    test('dijepit di atas untuk node awal dan di bawah untuk node akhir', () {
      expect(MapLayout.initialOffset(viewportHeight: viewport, u: u, id: 'fight'), 0);
      expect(MapLayout.initialOffset(viewportHeight: viewport, u: u, id: 'runner'), closeTo(maxOffset, 1e-9));
      expect(MapLayout.initialOffset(viewportHeight: viewport, u: u, id: MapConfig.finalId), closeTo(maxOffset, 1e-9));
    });

    test('layar lebih tinggi dari konten tidak menggulir', () {
      expect(MapLayout.initialOffset(viewportHeight: 5000, u: u, id: 'runner'), 0);
    });

    test('hasil selalu di dalam rentang gulir untuk semua node dan beberapa tinggi layar', () {
      for (final h in [400.0, 568.0, 749.0, 1100.0]) {
        for (final id in MapConfig.order) {
          final o = MapLayout.initialOffset(viewportHeight: h, u: u, id: id);
          expect(o, greaterThanOrEqualTo(0));
          expect(o, lessThanOrEqualTo((MapConfig.contentHeight * u - h).clamp(0.0, double.infinity)));
        }
      }
    });
  });

  group('Panel peringkat', () {
    test('panel di dalam konten peta dan tidak menimpa blok node', () {
      for (final id in MapConfig.order) {
        final panel = MapLayout.panelRect(id);
        expect(panel.left >= 0 && panel.right <= MapConfig.contentWidth, isTrue, reason: '$id $panel');
        expect(panel.top >= 0 && panel.bottom <= MapConfig.contentHeight, isTrue, reason: '$id $panel');
        expect(panel.overlaps(MapLayout.blockRect(id)), isFalse, reason: id);
      }
    });

    test('panel lawan reguler di sisi seberang node, sejajar vertikal dengan node', () {
      for (final id in regular) {
        final panel = MapLayout.panelRect(id);
        expect(panel.center.dy, MapLayout.center(id).dy, reason: id);
        expect((panel.center.dx - MapLayout.center(id).dx).abs(), 96, reason: id);
        expect(panel.width, MapConfig.panelWidth);
      }
    });

    test('panel antar-node tidak saling menimpa', () {
      final rects = [for (final id in MapConfig.order) MapLayout.panelRect(id)];
      for (var i = 0; i < rects.length; i++) {
        for (var j = i + 1; j < rects.length; j++) {
          expect(rects[i].overlaps(rects[j]), isFalse, reason: '${MapConfig.order[i]} vs ${MapConfig.order[j]}');
        }
      }
    });
  });
}
