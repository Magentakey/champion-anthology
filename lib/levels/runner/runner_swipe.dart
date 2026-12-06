import 'dart:ui';

/// Arah geser jari di lintasan.
enum RunnerSwipe { left, right, up, down }

/// Pembaca geser murni (tanpa widget, mudah dites). Satu gestur = satu arah, diputuskan saat jari pertama melewati
/// ambang geser, bukan saat jari diangkat. Hanya pointer pertama yang dipakai; pointer lain diabaikan sampai selesai.
class SwipeDetector {
  SwipeDetector({required this.threshold});

  /// Jarak geser minimum (piksel logis) agar dianggap geser.
  final double threshold;

  int? _pointer;
  Offset _origin = Offset.zero;
  bool _decided = false;

  /// Pointer yang sedang dilacak (null = tidak ada).
  int? get activePointer => _pointer;

  /// Jari menyentuh. Pointer kedua saat satu pointer aktif diabaikan.
  void down(int pointer, Offset position) {
    if (_pointer != null) return;
    _pointer = pointer;
    _origin = position;
    _decided = false;
  }

  /// Jari bergerak. Mengembalikan arah tepat sekali per gestur, saat ambang terlewati; selain itu null.
  RunnerSwipe? move(int pointer, Offset position) {
    if (pointer != _pointer || _decided) return null;
    final d = position - _origin;
    if (d.distance < threshold) return null;
    _decided = true;
    if (d.dx.abs() >= d.dy.abs()) return d.dx < 0 ? RunnerSwipe.left : RunnerSwipe.right;
    return d.dy < 0 ? RunnerSwipe.up : RunnerSwipe.down;
  }

  /// Jari diangkat atau dibatalkan.
  void end(int pointer) {
    if (pointer != _pointer) return;
    _pointer = null;
    _decided = false;
  }
}
