import 'dart:io';

import 'package:champion_anthology/levels/runner/runner_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Tabel per step', () {
    test('tiga step dengan angka sesuai rancangan', () {
      expect(runnerLanes, [3, 4, 5]);
      expect(runnerRows, [30, 40, 50]);
      expect(runnerSpeedStart, [8, 10, 12]);
      expect(runnerSpeedEnd, [10, 13, 16]);
      expect(runnerMinGapMs, [1000, 900, 800]);
      expect(runnerLives, [3, 3, 2]);
      expect(runnerMaxShift, [1, 1, 2]);
    });

    test('semua tabel berpanjang tiga dan pemetanya mengembalikan nilai tabel', () {
      for (final table in [runnerLanes, runnerRows, runnerSpeedStart, runnerSpeedEnd, runnerMinGapMs, runnerLives, runnerMaxShift]) {
        expect(table, hasLength(3));
      }
      expect(runnerKindWeights, hasLength(3));
      for (var step = 1; step <= 3; step++) {
        expect(runnerLanesOf(step), runnerLanes[step - 1]);
        expect(runnerRowsOf(step), runnerRows[step - 1]);
        expect(runnerSpeedStartOf(step), runnerSpeedStart[step - 1]);
        expect(runnerSpeedEndOf(step), runnerSpeedEnd[step - 1]);
        expect(runnerMinGapMsOf(step), runnerMinGapMs[step - 1]);
        expect(runnerLivesOf(step), runnerLives[step - 1]);
        expect(runnerMaxShiftOf(step), runnerMaxShift[step - 1]);
        expect(runnerWeightsOf(step), runnerKindWeights[step - 1]);
      }
    });

    test('step di luar rentang dipotong ke ujung', () {
      expect(runnerLanesOf(0), 3);
      expect(runnerLanesOf(9), 5);
      expect(runnerRowsOf(-1), 30);
    });

    test('kecepatan akhir tidak lebih kecil dari awal, jarak minimum menurun, jalur bertambah', () {
      for (var i = 0; i < 3; i++) {
        expect(runnerSpeedEnd[i], greaterThanOrEqualTo(runnerSpeedStart[i]));
        expect(runnerLanes[i], lessThanOrEqualTo(runnerMaxLanes));
      }
      expect(runnerMinGapMs[0], greaterThan(runnerMinGapMs[1]));
      expect(runnerMinGapMs[1], greaterThan(runnerMinGapMs[2]));
      expect(runnerLanes[0], lessThan(runnerLanes[1]));
      expect(runnerLanes[1], lessThan(runnerLanes[2]));
      expect(runnerLanes.last, runnerMaxLanes);
    });

    test('step bertambah sulit: nyawa tidak bertambah dan baris bertambah', () {
      expect(runnerRows[0], lessThan(runnerRows[1]));
      expect(runnerRows[1], lessThan(runnerRows[2]));
      expect(runnerLives[2], lessThanOrEqualTo(runnerLives[0]));
    });
  });

  group('Komposisi baris', () {
    test('bobot tiap step berjumlah 100 dan urutan sesuai enum', () {
      expect(RunnerKind.values, hasLength(7));
      for (final weights in runnerKindWeights) {
        expect(weights, hasLength(RunnerKind.values.length));
        expect(weights.fold<int>(0, (a, b) => a + b), 100);
      }
    });

    test('jenis baru muncul bertahap: Palang mulai Step 2, Peti beruntun mulai Step 3', () {
      final bar = [RunnerKind.barOne.index, RunnerKind.barAll.index];
      final chain = RunnerKind.crateChain.index;
      final two = RunnerKind.crateTwo.index;
      expect(bar.map((i) => runnerKindWeights[0][i]), everyElement(0));
      expect(bar.map((i) => runnerKindWeights[1][i]), everyElement(greaterThan(0)));
      expect(runnerKindWeights[0][two], 0);
      expect(runnerKindWeights[1][chain], 0);
      expect(runnerKindWeights[2][chain], 20);
      expect(runnerKindWeights[0][RunnerKind.fenceOne.index], 35);
    });
  });

  group('Tuning', () {
    test('lompat dan merunduk 550 ms, penyangga 150 ms, kebal 1200 ms', () {
      expect(RunnerTuning.jumpMs, 550);
      expect(RunnerTuning.slideMs, 550);
      expect(RunnerTuning.bufferMs, 150);
      expect(RunnerTuning.invulnerableMs, 1200);
      expect(RunnerTuning.laneTweenMs, 120);
      expect(RunnerTuning.chainGapMs, 600);
    });

    test('waktu awal dan finis, hitung mundur, dan ambang geser', () {
      expect(RunnerTuning.startDelayMs, 2000);
      expect(RunnerTuning.finishLeadMs, 1500);
      expect(RunnerTuning.countdownStepMs, 600);
      expect(RunnerTuning.countdownSteps, 3);
      expect(RunnerTuning.swipeThresholdDp, 24);
      expect(RunnerTuning.fixedStepMs, greaterThan(0));
      expect(RunnerTuning.jumpMs % RunnerTuning.fixedStepMs, isNonNegative);
    });

    test('jarak minimum tiap step cukup untuk satu lompatan ditambah ruang bernapas', () {
      for (final gap in runnerMinGapMs) {
        expect(gap, greaterThanOrEqualTo(RunnerTuning.jumpMs + RunnerTuning.bufferMs));
      }
    });
  });

  test('berkas konfigurasi tidak punya angka desimal (semua nilai bulat)', () {
    final source = File('lib/levels/runner/runner_config.dart').readAsStringSync();
    final code = source.split('\n').where((l) => !l.trimLeft().startsWith('//')).join('\n');
    final found = RegExp(r'(?<![\w.])\d+\.\d+(?![\w.])').allMatches(code).map((m) => m.group(0)).toList();
    expect(found, isEmpty);
  });
}
