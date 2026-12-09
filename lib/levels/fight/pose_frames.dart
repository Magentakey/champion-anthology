import 'dart:ui' show Rect;

import 'pose.dart';
import 'pose_library.dart';

/// Lembar sprite petarung (assets/images/fight/player_sheet.png dan rock_sheet.png):
/// satu bingkai piksel per pose, disusun sebagai grid [columns] kolom (kiri ke kanan, lalu baris berikutnya)
/// sesuai urutan [poses]. Grid menjaga lebar gambar tetap kecil (1536 px) agar aman di GPU HP kelas bawah.
/// Dibuat oleh tools/art/pixel_fighters.py dari data pose yang sama; urutan harus sama
/// dengan urutan pose di pose_library.dart (dijaga oleh pose_frames_test.dart).
abstract final class PoseFrames {
  /// Sisi satu bingkai (piksel sprite).
  static const double frameSize = 96;

  /// Jumlah kolom grid lembar sprite (harus sama dengan COLUMNS di tools/art/pixel_fighters.py).
  static const int columns = 16;

  /// Jumlah baris grid untuk semua bingkai.
  static int get rows => (poses.length + columns - 1) ~/ columns;

  /// Kolom dan baris bingkai nomor [index] pada lembar sprite (piksel sprite).
  static Rect sourceRect(int index) =>
      Rect.fromLTWH((index % columns) * frameSize, (index ~/ columns) * frameSize, frameSize, frameSize);

  /// Titik tanah tepat di bawah pinggul pada bingkai (piksel sprite).
  static const double originX = 40;
  static const double originY = 68;

  /// Satuan ruang pose per piksel sprite (1 piksel sprite = 18 satuan).
  static const double unitsPerPixel = 18;

  static const poses = <Pose>[
    Poses.idleA,
    Poses.idleB,
    Poses.walkA,
    Poses.walkB,
    Poses.walkC,
    Poses.punchWind,
    Poses.punchHit,
    Poses.crossWind,
    Poses.crossHit,
    Poses.kickWind,
    Poses.kickHit,
    Poses.throwWind,
    Poses.throwHit,
    Poses.block,
    Poses.hurt,
    Poses.fall,
    Poses.ko,
    Poses.win,
    Poses.taunt,
    Poses.heavyWind,
    Poses.heavyHit,
    Poses.uppercutWind,
    Poses.uppercutHit,
    Poses.uppercutAir,
    Poses.hurtLight,
    Poses.stagger,
    Poses.roundhouseWind,
    Poses.roundhouseHit,
    Poses.dashWind,
    Poses.dashHit,
    Poses.idleC,
    Poses.kickHighHit,
    Poses.walkD,
    // Bingkai antara (v1.17.0): pre = mulai bersiap, mid = melaju, follow = tindak lanjut, rec = pemulihan.
    Poses.punchPre,
    Poses.punchMid,
    Poses.punchFollow,
    Poses.punchRec,
    Poses.crossPre,
    Poses.crossMid,
    Poses.crossFollow,
    Poses.crossRec,
    Poses.kickPre,
    Poses.kickMid,
    Poses.kickFollow,
    Poses.kickRec1,
    Poses.kickRec2,
    Poses.kickHighMid,
    Poses.kickHighFollow,
    Poses.kickHighRec1,
    Poses.uppercutPre,
    Poses.uppercutMid,
    Poses.uppercutRec,
    Poses.roundhouseMid,
    Poses.roundhouseFollow,
    Poses.roundhouseRec1,
    Poses.roundhouseRec2,
    Poses.dashMid,
    Poses.dashFollow,
    Poses.dashRec,
    Poses.throwPre,
    Poses.throwMid,
    Poses.throwFollow,
    Poses.throwRec,
    Poses.heavyMid,
    Poses.heavyFollow,
    Poses.heavyRec1,
    Poses.heavyRec2,
  ];

  /// Nomor bingkai untuk [pose] (0 bila bukan salah satu pose pustaka).
  static int indexOf(Pose pose) {
    for (var i = 0; i < poses.length; i++) {
      if (identical(poses[i], pose)) return i;
    }
    return 0;
  }
}
