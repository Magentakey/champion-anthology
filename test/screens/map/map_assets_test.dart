import 'dart:io';
import 'dart:typed_data';

import 'package:champion_anthology/screens/map/map_config.dart';
import 'package:flutter_test/flutter_test.dart';

/// Lebar dan tinggi PNG dari header IHDR (tanpa memuat gambar).
(int, int) _pngSize(String path) {
  final bytes = File(path).readAsBytesSync();
  expect(bytes.sublist(0, 8), [137, 80, 78, 71, 13, 10, 26, 10], reason: '$path bukan PNG');
  final data = ByteData.sublistView(bytes);
  return (data.getUint32(16), data.getUint32(20));
}

void main() {
  const dir = 'assets/images/map';

  test('latar peta: tiga irisan 720 x 1080 (240 x 1080 logis, 3x)', () {
    for (var i = 0; i < 3; i++) {
      expect(_pngSize('$dir/bg_$i.png'), (720, 1080), reason: 'bg_$i');
    }
  });

  test('bingkai node 40 x 40', () {
    expect(_pngSize('$dir/node_frame.png'), (40, 40));
    expect(_pngSize('$dir/node_frame_locked.png'), (40, 40));
  });

  test('potret node 32 x 32 untuk semua lawan termasuk node terakhir', () {
    for (final id in MapConfig.order) {
      expect(_pngSize('$dir/node_$id.png'), (32, 32), reason: id);
    }
  });

  test('dekorasi 48 x 48, kastil 64 x 64', () {
    for (final id in MapConfig.order) {
      final expected = id == MapConfig.finalId ? 64 : 48;
      expect(_pngSize('$dir/decor_$id.png'), (expected, expected), reason: id);
    }
  });

  test('pubspec mendaftarkan folder peta dan memuat nomor versi', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('assets/images/map/'));
    expect(RegExp(r'^version:\s*\d+\.\d+\.\d+\+\d+\s*$', multiLine: true).hasMatch(pubspec), isTrue);
  });
}
