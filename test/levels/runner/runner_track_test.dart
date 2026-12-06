import 'dart:math';

import 'package:champion_anthology/levels/runner/runner_config.dart';
import 'package:champion_anthology/levels/runner/runner_track.dart';
import 'package:flutter_test/flutter_test.dart';

import 'runner_test_helpers.dart';

void main() {
  group('RunnerRow', () {
    test('tuntutan jalur menurut jenis baris', () {
      final fence = makeRow(0, RunnerKind.fenceOne, [1], [2000]);
      expect(fence.need(0), RunnerNeed.none);
      expect(fence.need(1), RunnerNeed.jump);
      expect(fence.need(2), RunnerNeed.none);

      final bar = makeRow(0, RunnerKind.barOne, [2], [2000]);
      expect(bar.need(2), RunnerNeed.slide);
      expect(bar.need(1), RunnerNeed.none);

      final crate = makeRow(0, RunnerKind.crateOne, [0], [2000]);
      expect(crate.need(0), RunnerNeed.blocked);
      expect(crate.need(1), RunnerNeed.none);

      final two = makeRow(0, RunnerKind.crateTwo, [1, 2], [2000], laneCount: 4);
      expect([for (var l = 0; l < 4; l++) two.need(l)], [RunnerNeed.none, RunnerNeed.blocked, RunnerNeed.blocked, RunnerNeed.none]);

      final fenceAll = makeRow(0, RunnerKind.fenceAll, [0, 1, 2], [2000]);
      expect([for (var l = 0; l < 3; l++) fenceAll.need(l)], everyElement(RunnerNeed.jump));
      final barAll = makeRow(0, RunnerKind.barAll, [0, 1, 2], [2000]);
      expect([for (var l = 0; l < 3; l++) barAll.need(l)], everyElement(RunnerNeed.slide));
    });

    test('jalur yang bisa dilewati: semuanya kecuali jalur Peti', () {
      expect(makeRow(0, RunnerKind.crateOne, [1], [2000]).passableLanes, [0, 2]);
      expect(makeRow(0, RunnerKind.fenceAll, [0, 1, 2], [2000]).passableLanes, [0, 1, 2]);
      expect(makeRow(0, RunnerKind.crateTwo, [0, 1], [2000], laneCount: 4).passableLanes, [2, 3]);
    });

    test('baris penuh dan Peti beruntun dikenali', () {
      expect(makeRow(0, RunnerKind.fenceAll, [0, 1, 2], [0]).isFull, isTrue);
      expect(makeRow(0, RunnerKind.barAll, [0, 1, 2], [0]).isFull, isTrue);
      expect(makeRow(0, RunnerKind.fenceOne, [0], [0]).isFull, isFalse);
      expect(makeRow(0, RunnerKind.crateChain, [0], [0, 600]).isChain, isTrue);
      final chain = makeRow(0, RunnerKind.crateChain, [0], [2000, 2600]);
      expect(chain.firstMs, 2000);
      expect(chain.lastMs, 2600);
    });
  });

  group('RunnerTrack', () {
    test('ketukan diurutkan menurut waktu dan Peti beruntun punya dua ketukan', () {
      final track = RunnerTrack(3, [
        makeRow(0, RunnerKind.crateChain, [1], [2000, 2600], laneCount: 5),
        makeRow(1, RunnerKind.fenceOne, [2], [3600], laneCount: 5),
      ]);
      expect(track.beats.map((b) => b.timeMs).toList(), [2000, 2600, 3600]);
      expect(track.beats.map((b) => b.row).toList(), [0, 0, 1]);
      expect(track.beats.map((b) => b.beat).toList(), [0, 1, 0]);
    });

    test('garis finis 1,5 detik setelah ketukan terakhir', () {
      final track = RunnerTrack(1, [makeRow(0, RunnerKind.fenceOne, [1], [2000])]);
      expect(track.finishMs, 2000 + RunnerTuning.finishLeadMs);
    });

    test('kecepatan naik linear dari awal ke akhir dan jarak bertambah monoton', () {
      for (var step = 1; step <= 3; step++) {
        final track = RunnerTrack.generate(step, Random(step));
        expect(track.speedAt(0), closeTo(runnerSpeedStartOf(step).toDouble(), 1e-9));
        expect(track.speedAt(track.finishMs), closeTo(runnerSpeedEndOf(step).toDouble(), 1e-9));
        var previous = -1.0;
        var previousSpeed = 0.0;
        for (var ms = 0; ms <= track.finishMs; ms += 250) {
          final d = track.distanceAt(ms);
          expect(d, greaterThan(previous), reason: 'jarak harus naik (step $step, $ms ms)');
          previous = d;
          final v = track.speedAt(ms);
          expect(v, greaterThanOrEqualTo(previousSpeed));
          previousSpeed = v;
        }
      }
    });

    test('jarak tempuh sesuai rumus kecepatan linear (integral)', () {
      final track = RunnerTrack(1, [makeRow(0, RunnerKind.fenceOne, [1], [8500])]); // finis 10000 ms = 10 dtk
      expect(track.finishMs, 10000);
      // v dari 8 ke 10 selama 10 dtk: jarak = 8 x 10 + (10 - 8) x 10 / 2 = 90
      expect(track.distanceAt(10000), closeTo(90, 1e-9));
      // setengah waktu: 8 x 5 + 2 x 25 / 20 = 42,5
      expect(track.distanceAt(5000), closeTo(42.5, 1e-9));
      expect(track.distanceAt(0), 0);
    });
  });

  group('Pembuat lintasan', () {
    for (var step = 1; step <= 3; step++) {
      test('Step $step: 300 seed tidak melanggar satu pun aturan keadilan', () {
        for (var seed = 0; seed < 300; seed++) {
          final track = RunnerTrack.generate(step, Random(seed));
          final problems = RunnerTrack.violations(track);
          expect(problems, isEmpty, reason: 'seed $seed: $problems');
        }
      });
    }

    test('jumlah baris dan jalur sesuai step', () {
      for (var step = 1; step <= 3; step++) {
        final track = RunnerTrack.generate(step, Random(5));
        expect(track.rows, hasLength(runnerRowsOf(step)));
        expect(track.laneCount, runnerLanesOf(step));
        for (final row in track.rows) {
          expect(row.laneCount, runnerLanesOf(step));
        }
      }
    });

    test('jarak antar baris sedikitnya jarak minimum step dan baris pertama setelah 2 detik', () {
      for (var step = 1; step <= 3; step++) {
        for (var seed = 0; seed < 50; seed++) {
          final track = RunnerTrack.generate(step, Random(seed));
          expect(track.rows.first.firstMs, greaterThanOrEqualTo(RunnerTuning.startDelayMs));
          for (var i = 1; i < track.rows.length; i++) {
            final gap = track.rows[i].firstMs - track.rows[i - 1].lastMs;
            expect(gap, greaterThanOrEqualTo(runnerMinGapMsOf(step)), reason: 'step $step seed $seed baris $i');
          }
        }
      }
    });

    test('jenis baris hanya yang diizinkan step: Step 1 tanpa Palang, Peti dua jalur, dan Peti beruntun', () {
      for (var seed = 0; seed < 100; seed++) {
        final kinds = RunnerTrack.generate(1, Random(seed)).rows.map((r) => r.kind).toSet();
        expect(kinds.intersection({RunnerKind.barOne, RunnerKind.barAll, RunnerKind.crateTwo, RunnerKind.crateChain}), isEmpty);
      }
      for (var seed = 0; seed < 100; seed++) {
        final kinds = RunnerTrack.generate(2, Random(seed)).rows.map((r) => r.kind).toSet();
        expect(kinds.contains(RunnerKind.crateChain), isFalse);
      }
    });

    test('Step 3 memakai Peti beruntun dengan jarak tetap 600 ms', () {
      var chains = 0;
      for (var seed = 0; seed < 40; seed++) {
        for (final row in RunnerTrack.generate(3, Random(seed)).rows) {
          if (!row.isChain) continue;
          chains++;
          expect(row.beatsMs, hasLength(2));
          expect(row.beatsMs[1] - row.beatsMs[0], RunnerTuning.chainGapMs);
          expect(row.lanes, hasLength(1));
        }
      }
      expect(chains, greaterThan(100)); // 40 lintasan x 50 baris x sekitar 20%
    });

    test('Peti tidak pernah memblok semua jalur dan baris selalu punya jalur yang bisa dilewati', () {
      for (var step = 1; step <= 3; step++) {
        for (var seed = 0; seed < 100; seed++) {
          for (final row in RunnerTrack.generate(step, Random(seed)).rows) {
            expect(row.passableLanes, isNotEmpty);
            if (row.kind == RunnerKind.crateOne || row.kind == RunnerKind.crateTwo || row.kind == RunnerKind.crateChain) {
              expect(row.lanes.length, lessThan(row.laneCount));
            }
          }
        }
      }
    });

    test('tidak ada tiga pola sama berturut-turut', () {
      for (var step = 1; step <= 3; step++) {
        for (var seed = 0; seed < 100; seed++) {
          final rows = RunnerTrack.generate(step, Random(seed)).rows;
          for (var i = 2; i < rows.length; i++) {
            final same = rows[i].signature == rows[i - 1].signature && rows[i].signature == rows[i - 2].signature;
            expect(same, isFalse, reason: 'step $step seed $seed baris $i');
          }
        }
      }
    });

    test('dua baris penuh berbeda jenis diberi jarak tambahan', () {
      var checked = 0;
      for (var step = 2; step <= 3; step++) {
        for (var seed = 0; seed < 300; seed++) {
          final rows = RunnerTrack.generate(step, Random(seed)).rows;
          for (var i = 1; i < rows.length; i++) {
            final a = rows[i - 1];
            final b = rows[i];
            if (a.isFull && b.isFull && a.kind != b.kind) {
              checked++;
              expect(b.firstMs - a.lastMs, greaterThanOrEqualTo(runnerMinGapMsOf(step) + RunnerTuning.fullRowExtraGapMs));
            }
          }
        }
      }
      expect(checked, greaterThan(0));
    });

    test('seed sama memberi lintasan sama, seed berbeda memberi lintasan berbeda', () {
      String describe(RunnerTrack t) => t.rows.map((r) => '${r.signature}@${r.beatsMs.join('/')}').join('|');
      final a = describe(RunnerTrack.generate(3, Random(42)));
      final b = describe(RunnerTrack.generate(3, Random(42)));
      final c = describe(RunnerTrack.generate(3, Random(43)));
      expect(a, b);
      expect(a, isNot(c));
    });

    test('komposisi baris mendekati bobot pada banyak lintasan', () {
      for (var step = 1; step <= 3; step++) {
        final counts = List.filled(RunnerKind.values.length, 0);
        var total = 0;
        for (var seed = 0; seed < 200; seed++) {
          for (final row in RunnerTrack.generate(step, Random(seed)).rows) {
            counts[row.kind.index]++;
            total++;
          }
        }
        final weights = runnerWeightsOf(step);
        for (var i = 0; i < weights.length; i++) {
          final share = counts[i] / total * 100;
          if (weights[i] == 0) {
            expect(counts[i], 0, reason: 'step $step jenis $i');
          } else {
            // aturan keadilan menolak sebagian undian, jadi toleransi lebar (10 poin persen)
            expect((share - weights[i]).abs(), lessThan(10), reason: 'step $step jenis ${RunnerKind.values[i].name}: $share%');
          }
        }
      }
    });
  });

  group('violations (pendeteksi pelanggaran)', () {
    test('mendeteksi baris yang menutup semua jalur', () {
      final track = RunnerTrack(1, [makeRow(0, RunnerKind.crateOne, [0, 1, 2], [2000])]);
      expect(RunnerTrack.violations(track).any((p) => p.contains('tertutup')), isTrue);
    });

    test('mendeteksi jarak antar baris yang terlalu rapat', () {
      final rows = [
        for (var i = 0; i < 30; i++) makeRow(i, RunnerKind.fenceOne, [i % 3], [2000 + i * 500]),
      ];
      final problems = RunnerTrack.violations(RunnerTrack(1, rows));
      expect(problems.any((p) => p.contains('jarak')), isTrue);
    });

    test('mendeteksi baris pertama terlalu awal, tiga pola sama, dan jumlah baris salah', () {
      final rows = [
        for (var i = 0; i < 3; i++) makeRow(i, RunnerKind.fenceOne, [1], [1000 + i * 1200]),
      ];
      final problems = RunnerTrack.violations(RunnerTrack(1, rows));
      expect(problems.any((p) => p.contains('terlalu awal')), isTrue);
      expect(problems.any((p) => p.contains('tiga pola')), isTrue);
      expect(problems.any((p) => p.contains('jumlah baris')), isTrue);
    });

    test('mendeteksi jalur yang tidak terjangkau dari baris sebelumnya', () {
      // Step 1 (3 jalur, geser maks 1): baris 0 hanya jalur 0 yang lolos, baris 1 hanya jalur 2 yang lolos.
      final rows = [
        makeRow(0, RunnerKind.crateTwo, [1, 2], [2000]),
        makeRow(1, RunnerKind.crateTwo, [0, 1], [3200]),
      ];
      final problems = RunnerTrack.violations(RunnerTrack(1, rows));
      expect(problems.any((p) => p.contains('tidak terjangkau')), isTrue);
    });

    test('mendeteksi dua baris penuh berbeda jenis yang terlalu rapat', () {
      final rows = [
        makeRow(0, RunnerKind.fenceAll, [0, 1, 2], [2000]),
        makeRow(1, RunnerKind.barAll, [0, 1, 2], [3000]),
      ];
      final problems = RunnerTrack.violations(RunnerTrack(1, rows));
      expect(problems.any((p) => p.contains('penuh')), isTrue);
    });

    test('mendeteksi jenis yang tidak boleh muncul di step itu dan Peti beruntun yang salah jarak', () {
      final rows = [
        makeRow(0, RunnerKind.barOne, [0], [2000]),
        makeRow(1, RunnerKind.crateChain, [1], [3200, 3700]),
      ];
      final problems = RunnerTrack.violations(RunnerTrack(1, rows));
      expect(problems.any((p) => p.contains('tidak boleh muncul')), isTrue);
      expect(problems.any((p) => p.contains('Peti beruntun')), isTrue);
    });
  });
}
