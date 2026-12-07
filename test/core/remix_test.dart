import 'dart:math';

import 'package:champion_anthology/core/level/level_session.dart';
import 'package:champion_anthology/core/level/remix_mode.dart';
import 'package:champion_anthology/core/level/star_calculator.dart';
import 'package:champion_anthology/levels/archery/archery_config.dart';
import 'package:champion_anthology/levels/cooking/cooking_config.dart';
import 'package:champion_anthology/levels/genius/genius_config.dart';
import 'package:champion_anthology/levels/maze/maze_config.dart';
import 'package:champion_anthology/levels/memory/memory_config.dart';
import 'package:champion_anthology/levels/rhythm/rhythm_chart.dart';
import 'package:champion_anthology/levels/rhythm/rhythm_config.dart';
import 'package:champion_anthology/levels/gambler/gambler_config.dart';
import 'package:champion_anthology/levels/runner/runner_config.dart';
import 'package:champion_anthology/levels/runner/runner_track.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() => RemixMode.active = false);

  group('RemixScore', () {
    test('tiap kelipatan tiga remix lulus menambah satu bintang', () {
      const expected = {0: 0, 1: 1, 2: 1, 3: 1, 4: 2, 5: 2, 6: 2, 7: 3, 8: 3, 9: 3};
      expected.forEach((clears, stars) {
        expect(RemixScore.starsFor(clears), stars, reason: '$clears lulus');
      });
    });

    test('nilai di luar rentang dipotong ke 0..3', () {
      expect(RemixScore.starsFor(-2), 0);
      expect(RemixScore.starsFor(30), 3);
    });
  });

  group('LevelSession untuk Remix', () {
    test('startStep 3: menang langsung selesai dengan satu step menang', () {
      final session = LevelSession(startStep: StarCalculator.totalSteps);
      expect(session.step, 3);
      session.winStep();
      expect(session.isFinished, isTrue);
      expect(session.stepsWon, 1);
    });

    test('startStep 3: kalah langsung selesai tanpa step menang', () {
      final session = LevelSession(startStep: StarCalculator.totalSteps)..loseStep();
      expect(session.isFinished, isTrue);
      expect(session.stepsWon, 0);
    });

    test('sesi biasa tetap mulai dari Step 1 dan berakhir di Step 3', () {
      final session = LevelSession();
      expect(session.step, 1);
      expect(session.finalStep, 3);
      session.winStep();
      session.winStep();
      expect(session.isFinished, isFalse);
      session.winStep();
      expect(session.isFinished, isTrue);
      expect(session.stepsWon, 3);
    });

    test('finalStep 2: menang di Step 2 langsung menyelesaikan sesi (Remix Gambler)', () {
      final session = LevelSession(startStep: 2, finalStep: 2)..winStep();
      expect(session.isFinished, isTrue);
      expect(session.stepsWon, 1);
      expect(session.step, 2);
    });
  });

  group('Step Remix per lawan', () {
    test('Gambler memakai Lempar Koin (Step 2); lawan lain Step 3', () {
      expect(remixStepFor('gambler', 3), 2);
      expect(gamblerGameOf(remixStepFor('gambler', 3)), LuckGame.coin);
      expect(gamblerChanceOf(remixStepFor('gambler', 3)), 0.5);
      for (final id in ['fight', 'genius', 'maze', 'cooking', 'archery', 'rhythm', 'memory', 'runner']) {
        expect(remixStepFor(id, 3), 3, reason: id);
      }
    });
  });

  group('Lintasan Runner Remix', () {
    test('rapat (jalur terkena banyak, celah sedikit) dan tetap adil di ratusan seed', () {
      RemixMode.active = true;
      var gaps = 0;
      var rows = 0;
      for (var seed = 0; seed < 300; seed++) {
        final track = RunnerTrack.generate(3, Random(seed));
        expect(RunnerTrack.violations(track), isEmpty, reason: 'seed $seed');
        for (final row in track.rows) {
          if (row.isChain) {
            expect(row.lanes, hasLength(runnerRemixChainWidth));
          } else {
            expect(row.lanes.length, greaterThanOrEqualTo(3), reason: 'seed $seed baris ${row.index}');
          }
          gaps += row.laneCount - row.lanes.length;
          rows++;
        }
      }
      // rata-rata jalur bebas per baris: jauh di bawah 3 (sebelumnya 3-4 dari 5 jalur bebas)
      expect(gaps / rows, lessThan(2.2));
    });

    test('di luar Remix lintasan tidak berubah: Peti Tunggal tetap satu jalur', () {
      expect(RemixMode.active, isFalse);
      final track = RunnerTrack.generate(3, Random(1));
      for (final row in track.rows) {
        if (row.kind == RunnerKind.crateOne || row.kind == RunnerKind.fenceOne || row.kind == RunnerKind.barOne) {
          expect(row.lanes, hasLength(1));
        }
      }
    });
  });

  group('Tuning Remix', () {
    test('mati secara bawaan dan permainan biasa memakai tuning Step', () {
      expect(RemixMode.active, isFalse);
      expect(geniusStepConfig(3), geniusSteps[2]);
      expect(mazeStepConfig(3), mazeSteps[2]);
      expect(cookingStepConfig(3), cookingSteps[2]);
      expect(archeryStepConfig(3), archerySteps[2]);
      expect(runnerRowsOf(3), 50);
      expect(memoryRoundsOf(3), 7);
      expect(rhythmBarsOf(3), 24);
    });

    test('Remix lebih singkat dari Step 3 di semua permainan berkonfigurasi', () {
      RemixMode.active = true;
      expect(geniusStepConfig(3).targetCorrect, lessThan(geniusSteps[2].targetCorrect));
      expect(mazeStepConfig(3).seconds, lessThan(mazeSteps[2].seconds));
      expect(mazeStepConfig(3).cols * mazeStepConfig(3).rows, lessThan(mazeSteps[2].cols * mazeSteps[2].rows));
      expect(cookingStepConfig(3).ingredients, lessThan(cookingSteps[2].ingredients));
      expect(cookingStepConfig(3).seconds, lessThan(cookingSteps[2].seconds));
      expect(archeryStepConfig(3).arrows, lessThan(archerySteps[2].arrows));
      expect(runnerRowsOf(3), lessThan(runnerRows.last));
      expect(memoryRoundsOf(3), lessThan(memoryRounds.last));
      expect(rhythmBarsOf(3), lessThan(rhythmBars.last));
      expect(rhythmNoteCountOf(3), lessThan(rhythmNoteCount.last));
    });

    test('Remix mempertahankan tingkat tersulit: kesulitan inti sama dengan Step 3', () {
      RemixMode.active = true;
      expect(runnerLanesOf(3), runnerLanes.last);
      expect(runnerLivesOf(3), runnerLives.last);
      expect(runnerMinGapMsOf(3), runnerMinGapMs.last);
      expect(runnerWeightsOf(3), runnerKindWeights.last);
      expect(memoryPadsOf(3), memoryPadCount.last);
      expect(memoryShowMsOf(3), memoryShowMs.last);
      expect(memoryTimeoutMsOf(3), memoryInputTimeoutMs.last);
      expect(rhythmBpmOf(3), rhythmBpm.last);
      expect(rhythmThresholdOf(3), rhythmPassThreshold.last);
      expect(archeryStepConfig(3).wind, archerySteps[2].wind);
      expect(archeryStepConfig(3).targetSpeed, archerySteps[2].targetSpeed);
      expect(cookingStepConfig(3).chop.tapsNeeded, cookingSteps[2].chop.tapsNeeded);
    });

    test('lagu ritme Remix tersimpan terpisah dari lagu Step 3 asli', () {
      final normal = RhythmChart.forStep(3);
      RemixMode.active = true;
      final remix = RhythmChart.forStep(3);
      RemixMode.active = false;

      expect(identical(normal, remix), isFalse);
      expect(remix.bars, 6);
      expect(remix.noteCount, rhythmRemixNoteCount);
      expect(remix.doubleCount, rhythmRemixDoubleCount);
      expect(normal.bars, 24);
      expect(identical(RhythmChart.forStep(3), normal), isTrue);
    });

    test('jumlah baris dan ronde Remix memberi durasi kira-kira 10 sampai 25 detik', () {
      RemixMode.active = true;
      final runnerSeconds = (2000 + runnerRowsOf(3) * runnerMinGapMsOf(3) + 1500) / 1000;
      expect(runnerSeconds, inInclusiveRange(10, 25));
      expect(rhythmSongSeconds(3), inInclusiveRange(8, 20));
    });
  });
}
