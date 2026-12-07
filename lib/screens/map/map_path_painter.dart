import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'map_config.dart';
import 'map_layout.dart';

/// Jalur putus-putus antar node, digambar dari koordinat [MapConfig.nodes] tanpa antialias
/// (tiap potongan dicap pada piksel logis bulat, dua lapis: garis tepi gelap lalu isi pasir).
class MapPathPainter extends CustomPainter {
  const MapPathPainter(this.unit);

  final double unit;

  static const Color edge = Color(0xFFA07C4A);
  static const Color fill = Color(0xFFEAD9A6);

  /// Titik cap (px logis bulat) sepanjang semua ruas, hanya pada bagian "dash".
  static List<Offset> stamps() {
    final result = <Offset>[];
    const step = 2.0;
    const period = MapTuning.pathDash + MapTuning.pathGap;
    for (final (from, to) in MapLayout.pathSegments()) {
      final dx = to.dx - from.dx;
      final dy = to.dy - from.dy;
      final length = math.sqrt(dx * dx + dy * dy);
      for (var s = 0.0; s <= length; s += step) {
        if (s % period >= MapTuning.pathDash) continue;
        final t = s / length;
        result.add(Offset((from.dx + dx * t).roundToDouble(), (from.dy + dy * t).roundToDouble()));
      }
    }
    return result;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final edgePaint = Paint()
      ..color = edge
      ..isAntiAlias = false;
    final fillPaint = Paint()
      ..color = fill
      ..isAntiAlias = false;
    final points = stamps();
    final outer = MapTuning.pathWidth + 2;
    final inner = MapTuning.pathWidth;
    for (final p in points) {
      canvas.drawRect(
        Rect.fromCenter(center: p * unit, width: outer * unit, height: outer * unit),
        edgePaint,
      );
    }
    for (final p in points) {
      canvas.drawRect(
        Rect.fromCenter(center: p * unit, width: inner * unit, height: inner * unit),
        fillPaint,
      );
    }
  }

  @override
  bool shouldRepaint(MapPathPainter oldDelegate) => oldDelegate.unit != unit;
}
