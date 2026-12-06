import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import 'runner_config.dart';
import 'runner_run.dart';
import 'runner_track.dart';

/// Posisi dan ukuran (pecahan layar) yang dipakai bersama oleh Flame dan HUD Flutter.
/// Boss dan gelembung sama dengan level lain.
class RunnerLayout {
  const RunnerLayout._();

  static const double bossCenterX = 0.30;
  static const double bossCenterY = 0.19;
  static const double bossHeight = 0.22;
  static const double bubbleTop = 0.09;
  static const double bubbleHeight = 0.16;
  static const double bubbleLeft = 0.52;

  /// Zona vertikal (pecahan tinggi layar): bilah atas, boss, baris nyawa dan kemajuan, lintasan, dan margin bawah.
  static const double topBarBottom = 0.07;
  static const double bossTop = 0.08;
  static const double bossBottom = 0.26;
  static const double progressTop = 0.27;
  static const double progressBottom = 0.305;
  static const double trackTop = 0.315;
  static const double trackBottom = 0.96;

  /// Letak garis pemain di dalam lintasan (pecahan tinggi lintasan dari atas).
  static const double playerAt = 0.80;

  /// Jarak lintasan dari tepi layar (dp) dan ukuran terkecil satu jalur pada layar selebar 360.
  static const double sideMargin = 16;
  static const double minLaneWidth = 56;

  /// Kotak lintasan (area bermain dan area geser) di layar berukuran [size].
  static Rect trackRect(Size size) => Rect.fromLTRB(
        sideMargin,
        trackTop * size.height,
        size.width - sideMargin,
        trackBottom * size.height,
      );

  /// Kotak baris nyawa dan bar kemajuan.
  static Rect progressRect(Size size) => Rect.fromLTRB(
        sideMargin,
        progressTop * size.height,
        size.width - sideMargin,
        progressBottom * size.height,
      );

  /// Lebar satu jalur pada [step].
  static double laneWidth(int step, Size size) => trackRect(size).width / runnerLanesOf(step);

  /// Titik tengah horizontal jalur [lane] pada [step].
  static double laneCenterX(int step, int lane, Size size) {
    final rect = trackRect(size);
    final width = laneWidth(step, size);
    return rect.left + width * (lane + 0.5);
  }

  /// Tinggi layar (y) garis pemain.
  static double playerY(Size size) {
    final rect = trackRect(size);
    return rect.top + rect.height * playerAt;
  }

  /// Piksel per satuan jarak: jarak tampak ke depan = [RunnerTuning.visibleUnits] satuan.
  static double pixelsPerUnit(Size size) => (playerY(size) - trackRect(size).top) / RunnerTuning.visibleUnits;
}

/// Arena Flame: lintasan bergulir, rintangan, garis finis, bayangan dan pemain, serta kilat merah saat tabrak.
/// Tidak ada logika nilai di sini; semua keadaan dibaca dari [RunnerRun].
class RunnerStage extends PositionComponent {
  RunnerStage({required this.run, required this.images});

  final RunnerRun run;

  /// Gambar yang dimuat game: tile, player_run, player_jump, player_slide, player_hit, fence, crate, bar, finish.
  final Map<String, Image> images;

  /// Sisa kilat merah (0..1); turun sendiri.
  double flash = 0;

  /// Ketukan rintangan yang sudah hancur karena menabrak (kunci = baris x 2 + ketukan).
  final Set<int> smashed = {};

  double _laneX = -1;
  int _laneStep = 0;
  final Paint _paint = Paint()..filterQuality = FilterQuality.none;

  /// Memulai satu kilat merah. Tidak berulang cepat: hanya memudar satu kali.
  void startFlash() => flash = 1;

  /// Mengosongkan keadaan visual (awal step baru).
  void reset() {
    flash = 0;
    smashed.clear();
    _laneX = -1;
  }

  static int beatKey(int row, int beat) => row * 2 + beat;

  @override
  void update(double dt) {
    super.update(dt);
    if (flash > 0) {
      flash -= dt * 1000 / RunnerTuning.hitFlashMs;
      if (flash < 0) flash = 0;
    }
    final s = Size(size.x, size.y);
    final step = run.step;
    final target = RunnerLayout.laneCenterX(step, run.lane, s);
    if (_laneX < 0 || _laneStep != step) {
      _laneX = target;
      _laneStep = step;
      return;
    }
    final reach = RunnerLayout.laneWidth(step, s) * dt * 1000 / RunnerTuning.laneTweenMs;
    final diff = target - _laneX;
    _laneX = diff.abs() <= reach ? target : _laneX + reach * diff.sign;
  }

  @override
  void render(Canvas canvas) {
    final track = run.track;
    if (track == null) return;
    final s = Size(size.x, size.y);
    final rect = RunnerLayout.trackRect(s);
    final ppu = RunnerLayout.pixelsPerUnit(s);
    final distance = run.distance;
    final playerY = RunnerLayout.playerY(s);
    final laneW = RunnerLayout.laneWidth(run.step, s);

    canvas.save();
    canvas.clipRect(rect);
    _drawGround(canvas, rect, laneW, distance * ppu);
    _drawFinish(canvas, track, rect, playerY, ppu, distance);
    _drawObstacles(canvas, track, rect, laneW, playerY, ppu, distance);
    _drawPlayer(canvas, laneW, playerY);
    canvas.restore();

    if (flash > 0) {
      _paint.color = Color.fromRGBO(232, 48, 48, 0.22 * flash);
      canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), _paint);
    }
  }

  void _drawGround(Canvas canvas, Rect rect, double laneW, double scroll) {
    _paint.color = const Color(0xFF2A2440);
    canvas.drawRect(rect, _paint);

    final tile = images['tile'];
    if (tile != null) {
      final tileSize = laneW; // satu ubin persegi selebar satu jalur
      final offset = scroll % tileSize;
      final src = Rect.fromLTWH(0, 0, tile.width.toDouble(), tile.height.toDouble());
      for (var lane = 0; lane < runnerLanesOf(run.step); lane++) {
        for (var y = rect.top - tileSize + offset; y < rect.bottom; y += tileSize) {
          canvas.drawImageRect(tile, src, Rect.fromLTWH(rect.left + lane * laneW, y, tileSize, tileSize), _paint);
        }
      }
    }

    // Garis pemisah jalur putus-putus yang ikut bergulir, dan tepi lintasan.
    final dash = laneW * 0.28;
    _paint.color = const Color(0x66FFF0D0);
    for (var lane = 1; lane < runnerLanesOf(run.step); lane++) {
      final x = rect.left + lane * laneW;
      for (var y = rect.top - dash * 2 + scroll % (dash * 2); y < rect.bottom; y += dash * 2) {
        canvas.drawRect(Rect.fromLTWH(x - 1, y, 2, dash), _paint);
      }
    }
    _paint.color = const Color(0xFFFFC830);
    canvas.drawRect(Rect.fromLTWH(rect.left - 2, rect.top, 3, rect.height), _paint);
    canvas.drawRect(Rect.fromLTWH(rect.right - 1, rect.top, 3, rect.height), _paint);
  }

  void _drawFinish(Canvas canvas, RunnerTrack track, Rect rect, double playerY, double ppu, double distance) {
    final image = images['finish'];
    if (image == null) return;
    final y = playerY - (track.distanceAt(track.finishMs) - distance) * ppu;
    final h = rect.width * image.height / image.width;
    if (y > rect.bottom + h || y < rect.top - h) return;
    final src = Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
    canvas.drawImageRect(image, src, Rect.fromLTWH(rect.left, y - h, rect.width, h), _paint);
  }

  void _drawObstacles(
    Canvas canvas,
    RunnerTrack track,
    Rect rect,
    double laneW,
    double playerY,
    double ppu,
    double distance,
  ) {
    for (final beat in track.beats) {
      if (smashed.contains(beatKey(beat.row, beat.beat))) continue;
      final y = playerY - (track.distanceAt(beat.timeMs) - distance) * ppu;
      if (y < rect.top - laneW || y > rect.bottom + laneW) continue;
      final row = track.rows[beat.row];
      for (final lane in row.lanes) {
        _drawObstacle(canvas, row.need(lane), rect.left + (lane + 0.5) * laneW, y, laneW);
      }
    }
  }

  void _drawObstacle(Canvas canvas, RunnerNeed need, double cx, double cy, double laneW) {
    final key = switch (need) {
      RunnerNeed.jump => 'fence',
      RunnerNeed.slide => 'bar',
      RunnerNeed.blocked => 'crate',
      RunnerNeed.none => '',
    };
    final image = images[key];
    if (image == null) return;
    final w = laneW * 0.86;
    final h = w * image.height / image.width;
    final src = Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
    canvas.drawImageRect(image, src, Rect.fromCenter(center: Offset(cx, cy), width: w, height: h), _paint);
  }

  void _drawPlayer(Canvas canvas, double laneW, double playerY) {
    final cx = _laneX < 0 ? RunnerLayout.laneCenterX(run.step, run.lane, Size(size.x, size.y)) : _laneX;
    final base = math.min(laneW * 0.8, 72.0);

    // Bayangan di tanah; mengecil dan memudar saat melompat.
    final lift = run.isJumping ? math.sin(math.pi * run.actionProgress) : 0.0;
    _paint.color = Color.fromRGBO(0, 0, 0, 0.35 - 0.15 * lift);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, playerY + base * 0.34), width: base * (0.7 - 0.2 * lift), height: base * 0.2),
      _paint,
    );

    // Tiga ratus milidetik pertama setelah tabrakan: pose tersandung. Sisa waktu kebal: berkedip tiap 100 ms.
    final stumbling = run.invulnerableLeftMs > RunnerTuning.invulnerableMs - RunnerTuning.stumbleMs;
    if (run.invulnerable && !stumbling && (run.timeMs ~/ 100).isOdd) return;

    final String key;
    if (stumbling) {
      key = 'player_hit';
    } else if (run.isJumping) {
      key = 'player_jump';
    } else if (run.isSliding) {
      key = 'player_slide';
    } else {
      key = 'player_run';
    }
    final image = images[key];
    if (image == null) return;
    final Rect src;
    if (key == 'player_run') {
      final frame = (run.distance * 0.9).floor() % 4;
      src = Rect.fromLTWH(frame * 60.0, 0, 60, 60);
    } else {
      src = Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
    }
    final scale = 1 + 0.35 * lift;
    final side = base * scale;
    var height = side;
    var width = side;
    if (key == 'player_slide') {
      width = side * 1.15;
      height = side * 0.85;
    }
    _paint.color = const Color(0xFFFFFFFF);
    canvas.drawImageRect(
      image,
      src,
      Rect.fromCenter(center: Offset(cx, playerY - 2 * lift * base * 0.2), width: width, height: height),
      _paint,
    );
  }
}
