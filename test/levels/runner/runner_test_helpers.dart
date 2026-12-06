import 'dart:math';

import 'package:champion_anthology/core/level/level_session.dart';
import 'package:champion_anthology/levels/runner/runner_config.dart';
import 'package:champion_anthology/levels/runner/runner_run.dart';
import 'package:champion_anthology/levels/runner/runner_track.dart';
import 'package:flutter_test/flutter_test.dart';

const double frame = 1 / 60;

/// Satu baris buatan tangan. [laneCount] = jumlah jalur step yang dipakai.
RunnerRow makeRow(int index, RunnerKind kind, List<int> lanes, List<int> beats, {int laneCount = 3}) =>
    RunnerRow(index: index, kind: kind, lanes: lanes, laneCount: laneCount, beatsMs: beats);

/// Pembuat lintasan tetap: tiap step memakai baris yang dikembalikan [rows].
RunnerTrack Function(int, Random) fixedTrack(List<RunnerRow> Function(int step) rows) =>
    (step, random) => RunnerTrack(step, rows(step));

/// Satu baris saja pada tiap step: [kind] di jalur [lanes] pada waktu [beats] (jumlah jalur mengikuti step).
RunnerTrack Function(int, Random) singleRow(RunnerKind kind, List<int> lanes, List<int> beats) =>
    fixedTrack((step) => [makeRow(0, kind, lanes, beats, laneCount: runnerLanesOf(step))]);

RunnerRun makeRun(LevelSession session, {RunnerTrack Function(int, Random)? trackFor, Random? random}) =>
    RunnerRun(session, trackFor: trackFor, random: random);

/// Memajukan [run] sampai [target] tercapai (maksimal [limit] detik).
void advanceUntil(RunnerRun run, RunnerPhase target, {double limit = 600, double dt = frame}) {
  var t = 0.0;
  while (run.phase != target && t < limit) {
    run.update(dt);
    t += dt;
  }
  expect(run.phase, target, reason: 'tidak mencapai $target dalam $limit detik');
}

/// Memajukan waktu sebanyak [ms] milidetik.
void tickMs(RunnerRun run, double ms, {double dt = frame}) {
  final frames = (ms / (dt * 1000)).round();
  for (var i = 0; i < frames; i++) {
    run.update(dt);
  }
}

/// Memajukan sampai waktu lari mencapai [ms] (hanya saat tahap lari).
void advanceToTime(RunnerRun run, int ms) {
  var guard = 0;
  while (run.phase == RunnerPhase.running && run.timeMs < ms && guard < 200000) {
    run.update(frame);
    guard++;
  }
}

/// Memulai step [step] sampai tahap lari (waktu lari 0).
void startRunning(RunnerRun run, int step) {
  run.beginStep(step);
  advanceUntil(run, RunnerPhase.running);
}

/// Pemain otomatis. Merencanakan jalur tiap baris lewat pencarian mundur (jalur yang masih bisa menyelesaikan sisa
/// baris dengan pergeseran paling jauh `runnerMaxShiftOf`), lalu bergerak sebelum tiap ketukan: pindah jalur
/// 700 ms sebelumnya, melompat atau merunduk 300 ms sebelumnya. [errorRate] = peluang tiap baris sengaja salah:
/// pemain pindah ke jalur berbahaya dan tidak berbuat apa-apa, sehingga tertabrak (kecuali sedang kebal).
class RunnerBot {
  RunnerBot(this.run, {this.errorRate = 0, Random? random}) : _random = random ?? Random(7);

  final RunnerRun run;
  final double errorRate;
  final Random _random;

  RunnerTrack? _planned;
  List<int> _plan = const [];
  List<bool> _sabotage = const [];
  int _cursor = 0;

  void _planFor(RunnerTrack track) {
    _planned = track;
    _cursor = 0;
    final rows = track.rows;
    final lanes = track.laneCount;
    final maxShift = runnerMaxShiftOf(track.step);
    final ok = List.generate(rows.length, (_) => List.filled(lanes, false));
    for (var i = rows.length - 1; i >= 0; i--) {
      for (final lane in rows[i].passableLanes) {
        if (i == rows.length - 1) {
          ok[i][lane] = true;
          continue;
        }
        for (var next = max(0, lane - maxShift); next <= min(lanes - 1, lane + maxShift); next++) {
          if (ok[i + 1][next]) {
            ok[i][lane] = true;
            break;
          }
        }
      }
    }
    final plan = <int>[];
    var current = run.lane;
    for (var i = 0; i < rows.length; i++) {
      int? best;
      for (var lane = 0; lane < lanes; lane++) {
        if (!ok[i][lane]) continue;
        if (i > 0 && (lane - current).abs() > maxShift) continue;
        if (best == null || (lane - current).abs() < (best - current).abs()) best = lane;
      }
      current = best ?? current;
      plan.add(current);
    }
    _plan = plan;
    _sabotage = [for (var i = 0; i < rows.length; i++) _random.nextDouble() < errorRate];
  }

  /// Lakukan paling banyak satu gerakan pada frame ini. Panggil sebelum [RunnerRun.update].
  void act() {
    if (run.phase != RunnerPhase.running) return;
    final track = run.track!;
    if (!identical(track, _planned)) _planFor(track);

    while (_cursor < track.beats.length && track.beats[_cursor].timeMs <= run.timeMs) {
      _cursor++;
    }
    if (_cursor >= track.beats.length) return;
    final next = track.beats[_cursor];
    final row = track.rows[next.row];
    final lead = next.timeMs - run.timeMs;

    var target = _plan[next.row];
    final sabotage = _sabotage[next.row];
    if (sabotage) {
      // pindah ke jalur berbahaya terdekat dan tidak berbuat apa-apa
      int? hazard;
      for (var lane = 0; lane < track.laneCount; lane++) {
        if (row.need(lane) == RunnerNeed.none) continue;
        if (hazard == null || (lane - run.lane).abs() < (hazard - run.lane).abs()) hazard = lane;
      }
      target = hazard ?? target;
    }

    if (lead <= 700 && run.lane != target) {
      if (target > run.lane) {
        run.moveRight();
      } else {
        run.moveLeft();
      }
      return;
    }
    if (!sabotage && lead <= 300 && run.lane == target) {
      switch (row.need(target)) {
        case RunnerNeed.jump:
          run.jump();
        case RunnerNeed.slide:
          run.slide();
        case RunnerNeed.none:
        case RunnerNeed.blocked:
          break;
      }
    }
  }
}

/// Memainkan satu step [step] dengan pemain otomatis sampai hasilnya pasti; mengembalikan true bila menang.
bool playStep(int step, int seed, {double errorRate = 0, double dt = frame}) {
  final session = LevelSession();
  final run = RunnerRun(session, random: Random(seed));
  final bot = RunnerBot(run, errorRate: errorRate, random: Random(seed + 1000));
  run.beginStep(step);
  var guard = 0;
  while (run.phase != RunnerPhase.result && guard < 400000) {
    bot.act();
    run.update(dt);
    guard++;
  }
  expect(run.phase, RunnerPhase.result, reason: 'step $step seed $seed tidak selesai');
  return run.passed;
}
