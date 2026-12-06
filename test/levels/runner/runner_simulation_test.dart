import 'dart:math';

import 'package:champion_anthology/core/level/level_session.dart';
import 'package:champion_anthology/levels/runner/runner_run.dart';
import 'package:flutter_test/flutter_test.dart';

import 'runner_test_helpers.dart';

const int _trials = 150;
const double _dt = 1 / 30;

/// Peluang lulus tiap step (indeks = step - 1) menurut model galat per baris (hasil simulasi model yang sama dengan
/// tes ini, 20.000 percobaan; kebal 1,2 detik setelah tabrakan hanya mengubahnya sangat sedikit dari rumus binomial).
const Map<int, List<double>> _expectedPass = {
  1: [0.997, 0.994, 0.915],
  3: [0.944, 0.887, 0.558],
  5: [0.819, 0.692, 0.287],
};

double _passRate(int step, double errorRate, {int trials = _trials}) {
  var passed = 0;
  for (var i = 0; i < trials; i++) {
    if (playStep(step, 7000 + i, errorRate: errorRate, dt: _dt)) passed++;
  }
  return passed / trials;
}

/// Satu sesi penuh (Step 1 sampai gagal atau menang Step 3); mengembalikan bintang.
int _playSession(int seed, double errorRate) {
  final session = LevelSession();
  final run = RunnerRun(session, random: Random(seed));
  final bot = RunnerBot(run, errorRate: errorRate, random: Random(seed + 5000));
  run.beginStep(1);
  var guard = 0;
  while (!session.isFinished && guard < 400000) {
    bot.act();
    run.update(_dt);
    guard++;
  }
  expect(session.isFinished, isTrue);
  return session.stars;
}

void main() {
  const timeout = Timeout(Duration(minutes: 3));

  group('Pemain sempurna', () {
    test('menang di tiap step untuk 40 seed', () {
      for (var step = 1; step <= 3; step++) {
        for (var seed = 0; seed < 40; seed++) {
          expect(playStep(step, seed, dt: _dt), isTrue, reason: 'step $step seed $seed');
        }
      }
    });

    test('sesi penuh pemain sempurna berakhir dengan tiga bintang', () {
      for (var seed = 0; seed < 5; seed++) {
        expect(_playSession(seed, 0), 3, reason: 'seed $seed');
      }
    });
  });

  group('Pemain dengan galat per baris', () {
    for (final e in _expectedPass.keys) {
      test('galat $e%: peluang lulus tiap step sesuai model (toleransi 0,13)', () {
        final p = e / 100;
        final expected = _expectedPass[e]!;
        for (var step = 1; step <= 3; step++) {
          final rate = _passRate(step, p);
          expect(rate, closeTo(expected[step - 1], 0.13), reason: 'galat $e% step $step: $rate');
        }
      }, timeout: timeout);
    }

    test('makin besar galat makin kecil peluang lulus (Step 2 dan 3)', () {
      for (final step in [2, 3]) {
        final low = _passRate(step, 0.01, trials: 100);
        final high = _passRate(step, 0.08, trials: 100);
        expect(low, greaterThan(high + 0.2), reason: 'step $step: $low vs $high');
      }
    }, timeout: timeout);

    test('Step 3 lebih sulit dari Step 1 pada galat yang sama (3%)', () {
      final first = _passRate(1, 0.03, trials: 100);
      final last = _passRate(3, 0.03, trials: 100);
      expect(first, greaterThan(last + 0.2));
    }, timeout: timeout);

    test('rata-rata bintang sesi penuh pada galat 3% mendekati 2,25 (gagal di satu step mengakhiri sesi)', () {
      var total = 0;
      for (var i = 0; i < _trials; i++) {
        total += _playSession(9000 + i, 0.03);
      }
      expect(total / _trials, closeTo(2.25, 0.3));
    }, timeout: timeout);

    test('peluang tiga bintang pada galat 1% sekitar 90% dan pada galat 5% sekitar 16%', () {
      var good = 0;
      var poor = 0;
      for (var i = 0; i < _trials; i++) {
        if (_playSession(100 + i, 0.01) == 3) good++;
        if (_playSession(400 + i, 0.05) == 3) poor++;
      }
      expect(good / _trials, closeTo(0.90, 0.1));
      expect(poor / _trials, closeTo(0.16, 0.1));
    }, timeout: timeout);
  });

  group('Pemain tanpa kemampuan', () {
    test('pemain yang diam saja gagal di semua step', () {
      for (var step = 1; step <= 3; step++) {
        var wins = 0;
        for (var seed = 0; seed < 40; seed++) {
          final run = RunnerRun(LevelSession(), random: Random(seed));
          run.beginStep(step);
          var guard = 0;
          while (run.phase != RunnerPhase.result && guard < 100000) {
            run.update(_dt);
            guard++;
          }
          if (run.passed) wins++;
        }
        expect(wins, 0, reason: 'step $step');
      }
    });

    test('pemain yang menggeser sembarang tiap frame hampir selalu gagal di Step 3', () {
      var wins = 0;
      const players = 50;
      for (var seed = 0; seed < players; seed++) {
        final random = Random(seed);
        final run = RunnerRun(LevelSession(), random: Random(seed + 77));
        run.beginStep(3);
        var guard = 0;
        while (run.phase != RunnerPhase.result && guard < 100000) {
          if (run.phase == RunnerPhase.running && random.nextBool()) {
            switch (random.nextInt(4)) {
              case 0:
                run.moveLeft();
              case 1:
                run.moveRight();
              case 2:
                run.jump();
              default:
                run.slide();
            }
          }
          run.update(_dt);
          guard++;
        }
        if (run.passed) wins++;
      }
      expect(wins, lessThanOrEqualTo(2));
    });
  });
}
