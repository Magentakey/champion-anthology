import 'dart:math';

import 'reflex_config.dart';

/// Satu target di kisi: [cell] 0..[reflexCells]-1 (kiri ke kanan, lalu baris berikutnya).
class ReflexTarget {
  ReflexTarget({required this.id, required this.cell, required this.decoy});

  final int id;
  final int cell;
  final bool decoy;

  /// Umur target (ms).
  double ageMs = 0;

  int get column => cell % reflexColumns;
  int get row => cell ~/ reflexColumns;
}

enum ReflexEventKind {
  /// Target biasa diketuk tepat waktu.
  hit,

  /// Target biasa lolos (habis waktu): nyawa berkurang.
  miss,

  /// Pengecoh diketuk: nyawa berkurang.
  decoyHit,
}

class ReflexEvent {
  const ReflexEvent(this.kind, this.target);

  final ReflexEventKind kind;
  final ReflexTarget target;
}

/// Logika murni satu step Tap Refleks (tanpa Flame, jadi mudah dites). Pengecoh yang dibiarkan habis waktunya
/// hilang begitu saja tanpa hukuman.
class ReflexRound {
  ReflexRound(this.config, {Random? random}) : _rng = random ?? Random() {
    lives = config.lives;
    _sinceSpawnMs = (config.spawnMs - reflexStartDelayMs).toDouble();
  }

  final ReflexStep config;
  final Random _rng;

  final List<ReflexTarget> targets = [];
  int hits = 0;
  late int lives;
  int _nextId = 1;
  late double _sinceSpawnMs;

  bool get won => hits >= config.hits;
  bool get lost => lives <= 0;
  bool get finished => won || lost;

  /// Majukan waktu [dtMs]; mengembalikan kejadian yang terjadi (target lolos).
  List<ReflexEvent> update(double dtMs) {
    final events = <ReflexEvent>[];
    if (finished) return events;
    for (final t in List.of(targets)) {
      t.ageMs += dtMs;
      if (t.ageMs >= config.lifetimeMs) {
        targets.remove(t);
        if (!t.decoy) {
          lives--;
          events.add(ReflexEvent(ReflexEventKind.miss, t));
          if (lost) {
            targets.clear();
            return events;
          }
        }
      }
    }
    _sinceSpawnMs += dtMs;
    while (_sinceSpawnMs >= config.spawnMs && targets.length < config.maxActive) {
      _sinceSpawnMs -= config.spawnMs;
      _spawn();
    }
    if (targets.length >= config.maxActive) _sinceSpawnMs = min(_sinceSpawnMs, config.spawnMs.toDouble());
    return events;
  }

  /// Pemain mengetuk target [id]. null bila target sudah hilang.
  ReflexEvent? tap(int id) {
    if (finished) return null;
    final index = targets.indexWhere((t) => t.id == id);
    if (index < 0) return null;
    final t = targets.removeAt(index);
    if (t.decoy) {
      lives--;
      if (lost) targets.clear();
      return ReflexEvent(ReflexEventKind.decoyHit, t);
    }
    hits++;
    if (won) targets.clear();
    return ReflexEvent(ReflexEventKind.hit, t);
  }

  void _spawn() {
    final used = {for (final t in targets) t.cell};
    final free = [for (var c = 0; c < reflexCells; c++) if (!used.contains(c)) c];
    if (free.isEmpty) return;
    final decoy = config.decoyPercent > 0 && _rng.nextInt(100) < config.decoyPercent;
    targets.add(ReflexTarget(id: _nextId++, cell: free[_rng.nextInt(free.length)], decoy: decoy));
  }
}
