import 'dart:math';

import 'package:champion_anthology/core/level/level_session.dart';
import 'package:champion_anthology/levels/runner/runner_config.dart';
import 'package:champion_anthology/levels/runner/runner_run.dart';
import 'package:champion_anthology/levels/runner/runner_track.dart';
import 'package:flutter_test/flutter_test.dart';

import 'runner_test_helpers.dart';

/// Pembuat lintasan yang rintangannya tidak mengenai pemain yang tetap di jalur tengah (baris terjauh jalur 0).
RunnerTrack _harmless(int step, Random random) => RunnerTrack(step, [
      makeRow(0, RunnerKind.crateOne, [0], [2000], laneCount: runnerLanesOf(step)),
    ]);

/// Tiga Peti di jalur tengah Step 1 dengan jarak 1300 ms (lebih dari masa kebal): tiga tabrakan, nyawa habis.
RunnerTrack _threeCrates(int step, Random random) => RunnerTrack(step, [
      for (var i = 0; i < 3; i++) makeRow(i, RunnerKind.crateOne, [runnerLanesOf(step) ~/ 2], [2000 + i * 1300], laneCount: runnerLanesOf(step)),
    ]);

void main() {
  group('Alur tahap', () {
    test('beginStep: banner, nyawa penuh, jalur tengah, lintasan terpasang', () {
      final run = makeRun(LevelSession(), trackFor: _harmless);
      final expectedLane = {1: 1, 2: 2, 3: 2};
      for (var step = 1; step <= 3; step++) {
        run.beginStep(step);
        expect(run.phase, RunnerPhase.intro);
        expect(run.step, step);
        expect(run.lives, runnerLivesOf(step));
        expect(run.maxLives, runnerLivesOf(step));
        expect(run.lanes, runnerLanesOf(step));
        expect(run.lane, expectedLane[step]);
        expect(run.track, isNotNull);
        expect(run.track!.step, step);
        expect(run.timeMs, 0);
        expect(run.progress, 0);
        expect(run.hits, 0);
        expect(run.dodges, 0);
      }
    });

    test('urutan tahap: banner, hitung mundur, lari, hasil', () {
      final phases = <RunnerPhase>[];
      final run = makeRun(LevelSession(), trackFor: _harmless)..onPhase = (from, to) => phases.add(to);
      run.beginStep(1);
      advanceUntil(run, RunnerPhase.result);
      expect(phases, [RunnerPhase.intro, RunnerPhase.countdown, RunnerPhase.running, RunnerPhase.result]);
      expect(run.passed, isTrue);
    });

    test('banner 2,2 detik lalu hitung mundur 3-2-1 (600 ms tiap angka)', () {
      final run = makeRun(LevelSession(), trackFor: _harmless);
      run.beginStep(1);
      expect(run.countdownNumber, 0);
      tickMs(run, (RunnerTuning.introMs - 100).toDouble());
      expect(run.phase, RunnerPhase.intro);
      tickMs(run, 200);
      expect(run.phase, RunnerPhase.countdown);
      expect(run.countdownNumber, 3);
      tickMs(run, 650);
      expect(run.countdownNumber, 2);
      tickMs(run, 600);
      expect(run.countdownNumber, 1);
      tickMs(run, 600);
      expect(run.phase, RunnerPhase.running);
      expect(run.countdownNumber, 0);
      expect(run.timeMs, lessThan(200));
    });

    test('lintasan mencapai garis finis 1,5 detik setelah rintangan terakhir dan step menang', () {
      final session = LevelSession();
      final results = <bool>[];
      final run = makeRun(session, trackFor: _harmless)..onStepResult = results.add;
      startRunning(run, 1);
      advanceUntil(run, RunnerPhase.result);
      expect(results, [true]);
      expect(run.lives, 3);
      expect(run.timeMs, greaterThanOrEqualTo(2000 + RunnerTuning.finishLeadMs));
      expect(run.timeMs, lessThan(2000 + RunnerTuning.finishLeadMs + 40));
      expect(run.progress, 1);
    });

    test('kemajuan, jarak, dan kecepatan naik selama lari', () {
      final run = makeRun(LevelSession(), trackFor: _harmless);
      startRunning(run, 2);
      final p0 = run.progress;
      final d0 = run.distance;
      final v0 = run.speed;
      tickMs(run, 1500);
      expect(run.progress, greaterThan(p0));
      expect(run.distance, greaterThan(d0));
      expect(run.speed, greaterThan(v0));
      expect(v0, closeTo(runnerSpeedStartOf(2).toDouble(), 0.2));
    });

    test('lonjakan frame dibatasi 100 ms agar pemain tidak melompati rintangan', () {
      final run = makeRun(LevelSession(), trackFor: _harmless);
      startRunning(run, 1);
      final before = run.timeMs;
      run.update(10);
      expect(run.timeMs - before, greaterThan(0));
      expect(run.timeMs - before, lessThanOrEqualTo(100));
    });
  });

  group('Gerakan', () {
    test('masukan diabaikan di luar tahap lari (banner dan hitung mundur)', () {
      final run = makeRun(LevelSession(), trackFor: _harmless);
      run.beginStep(1);
      expect(run.moveLeft(), RunnerInput.ignored);
      expect(run.jump(), RunnerInput.ignored);
      run.update(frame);
      advanceUntil(run, RunnerPhase.countdown);
      run.update(frame);
      expect(run.moveRight(), RunnerInput.ignored);
      expect(run.slide(), RunnerInput.ignored);
      expect(run.lane, 1);
      expect(run.action, RunnerAction.none);
    });

    test('pindah jalur, ditolak di tepi, dan memberi tahu pendengar', () {
      final lanes = <int>[];
      final run = makeRun(LevelSession(), trackFor: _harmless)..onLane = lanes.add;
      startRunning(run, 1);
      expect(run.lane, 1);
      expect(run.moveLeft(), RunnerInput.accepted);
      expect(run.lane, 0);
      run.update(frame);
      expect(run.moveLeft(), RunnerInput.ignored); // tepi kiri
      expect(run.lane, 0);
      expect(run.moveRight(), RunnerInput.accepted); // penolakan di tepi tidak memakai jatah frame
      run.update(frame);
      expect(run.moveRight(), RunnerInput.accepted);
      run.update(frame);
      expect(run.lane, 2);
      expect(run.moveRight(), RunnerInput.ignored); // tepi kanan
      expect(lanes, [0, 1, 2]);
    });

    test('hanya satu gerakan diproses per frame', () {
      final run = makeRun(LevelSession(), trackFor: _harmless);
      startRunning(run, 1);
      expect(run.moveRight(), RunnerInput.accepted);
      expect(run.moveLeft(), RunnerInput.ignored);
      expect(run.jump(), RunnerInput.ignored);
      expect(run.lane, 2);
      expect(run.action, RunnerAction.none);
      run.update(frame);
      expect(run.jump(), RunnerInput.accepted);
    });

    test('lompat: berjalan 550 ms lalu selesai', () {
      final actions = <RunnerAction>[];
      final run = makeRun(LevelSession(), trackFor: _harmless)..onAction = actions.add;
      startRunning(run, 1);
      expect(run.jump(), RunnerInput.accepted);
      expect(run.isJumping, isTrue);
      expect(run.isSliding, isFalse);
      expect(run.actionProgress, 0);
      tickMs(run, 500);
      expect(run.isJumping, isTrue);
      expect(run.actionProgress, greaterThan(0.7));
      tickMs(run, 100);
      expect(run.isJumping, isFalse);
      expect(run.action, RunnerAction.none);
      expect(run.actionProgress, 0);
      expect(actions, [RunnerAction.jump]);
    });

    test('merunduk: berjalan 550 ms lalu selesai', () {
      final run = makeRun(LevelSession(), trackFor: _harmless);
      startRunning(run, 2);
      expect(run.slide(), RunnerInput.accepted);
      expect(run.isSliding, isTrue);
      tickMs(run, 500);
      expect(run.isSliding, isTrue);
      tickMs(run, 100);
      expect(run.isSliding, isFalse);
    });

    test('lompat saat gerakan masih lama ditolak; di 150 ms terakhir disimpan dan dijalankan setelahnya', () {
      final actions = <RunnerAction>[];
      final run = makeRun(LevelSession(), trackFor: _harmless)..onAction = actions.add;
      startRunning(run, 1);
      run.jump();
      tickMs(run, 100);
      expect(run.jump(), RunnerInput.ignored); // masih sisa sekitar 450 ms
      expect(run.slide(), RunnerInput.ignored);
      tickMs(run, 320); // sisa sekitar 130 ms
      expect(run.jump(), RunnerInput.accepted); // masuk penyangga
      expect(actions, [RunnerAction.jump]);
      tickMs(run, 300); // gerakan pertama selesai, penyangga mulai
      expect(actions, [RunnerAction.jump, RunnerAction.jump]);
      expect(run.isJumping, isTrue);
      expect(run.actionProgress, lessThan(0.6));
      tickMs(run, 700);
      expect(run.isJumping, isFalse);
    });

    test('penyangga bisa berganti jenis: merunduk dipesan di akhir lompat', () {
      final actions = <RunnerAction>[];
      final run = makeRun(LevelSession(), trackFor: _harmless)..onAction = actions.add;
      startRunning(run, 2);
      run.jump();
      tickMs(run, 450);
      expect(run.slide(), RunnerInput.accepted);
      tickMs(run, 200);
      expect(actions, [RunnerAction.jump, RunnerAction.slide]);
      expect(run.isSliding, isTrue);
    });

    test('pindah jalur boleh dilakukan saat melompat', () {
      final run = makeRun(LevelSession(), trackFor: _harmless);
      startRunning(run, 1);
      run.jump();
      run.update(frame);
      expect(run.moveLeft(), RunnerInput.accepted);
      expect(run.lane, 0);
      expect(run.isJumping, isTrue);
    });
  });

  group('Tabrakan', () {
    test('Pagar tanpa lompat: nyawa berkurang satu, kebal menyala, pendengar dipanggil', () {
      final hits = <RunnerHit>[];
      final run = makeRun(LevelSession(), trackFor: singleRow(RunnerKind.fenceOne, [1], [2000]))..onHit = hits.add;
      startRunning(run, 1);
      advanceToTime(run, 2100);
      expect(run.lives, 2);
      expect(run.hits, 1);
      expect(run.invulnerable, isTrue);
      expect(hits, hasLength(1));
      expect(hits.single.row, 0);
      expect(hits.single.beat, 0);
      expect(hits.single.lane, 1);
      expect(hits.single.livesLeft, 2);
    });

    test('Pagar dengan lompat tepat waktu dilewati tanpa luka', () {
      final dodges = <RunnerNeed>[];
      final run = makeRun(LevelSession(), trackFor: singleRow(RunnerKind.fenceOne, [1], [2000]))
        ..onDodge = (beat, need) => dodges.add(need);
      startRunning(run, 1);
      advanceToTime(run, 1800);
      run.jump();
      advanceToTime(run, 2100);
      expect(run.lives, 3);
      expect(run.invulnerable, isFalse);
      expect(run.dodges, 1);
      expect(dodges, [RunnerNeed.jump]);
    });

    test('Pagar dengan merunduk tetap menabrak, dan lompat yang terlalu awal juga', () {
      final run = makeRun(LevelSession(), trackFor: singleRow(RunnerKind.fenceOne, [1], [2000]));
      startRunning(run, 1);
      advanceToTime(run, 1800);
      run.slide();
      advanceToTime(run, 2100);
      expect(run.lives, 2);

      final early = makeRun(LevelSession(), trackFor: singleRow(RunnerKind.fenceOne, [1], [2000]));
      startRunning(early, 1);
      advanceToTime(early, 1100); // lompat berakhir di sekitar 1650: sudah mendarat saat Pagar tiba
      early.jump();
      advanceToTime(early, 2100);
      expect(early.lives, 2);
    });

    test('Palang hanya dilewati dengan merunduk', () {
      final ok = makeRun(LevelSession(), trackFor: singleRow(RunnerKind.barOne, [2], [2000]));
      startRunning(ok, 2);
      expect(ok.lane, 2);
      advanceToTime(ok, 1800);
      ok.slide();
      advanceToTime(ok, 2100);
      expect(ok.lives, 3);

      final jumped = makeRun(LevelSession(), trackFor: singleRow(RunnerKind.barOne, [2], [2000]));
      startRunning(jumped, 2);
      advanceToTime(jumped, 1800);
      jumped.jump();
      advanceToTime(jumped, 2100);
      expect(jumped.lives, 2);
    });

    test('Peti tidak bisa dilompati, hanya dihindari lewat pindah jalur', () {
      final jumped = makeRun(LevelSession(), trackFor: singleRow(RunnerKind.crateOne, [1], [2000]));
      startRunning(jumped, 1);
      advanceToTime(jumped, 1800);
      jumped.jump();
      advanceToTime(jumped, 2100);
      expect(jumped.lives, 2);

      final moved = makeRun(LevelSession(), trackFor: singleRow(RunnerKind.crateOne, [1], [2000]));
      startRunning(moved, 1);
      advanceToTime(moved, 1500);
      moved.moveLeft();
      advanceToTime(moved, 2100);
      expect(moved.lane, 0);
      expect(moved.lives, 3);
    });

    test('rintangan di jalur lain dihitung sebagai ketukan yang dilewati (tuntutan none)', () {
      final needs = <RunnerNeed>[];
      final run = makeRun(LevelSession(), trackFor: singleRow(RunnerKind.crateOne, [0], [2000]))
        ..onDodge = (beat, need) => needs.add(need);
      startRunning(run, 1);
      advanceToTime(run, 2100);
      expect(run.lives, 3);
      expect(needs, [RunnerNeed.none]);
    });

    test('baris penuh Pagar menuntut lompat di jalur mana pun', () {
      for (final lane in [0, 1, 2]) {
        final run = makeRun(LevelSession(), trackFor: singleRow(RunnerKind.fenceAll, [0, 1, 2], [2000]));
        startRunning(run, 1);
        advanceToTime(run, 1000);
        while (run.lane > lane) {
          run.moveLeft();
          run.update(frame);
        }
        while (run.lane < lane) {
          run.moveRight();
          run.update(frame);
        }
        advanceToTime(run, 1800);
        run.jump();
        advanceToTime(run, 2100);
        expect(run.lives, 3, reason: 'jalur $lane');
      }
      final still = makeRun(LevelSession(), trackFor: singleRow(RunnerKind.fenceAll, [0, 1, 2], [2000]));
      startRunning(still, 1);
      advanceToTime(still, 2100);
      expect(still.lives, 2);
    });

    test('Peti beruntun: ketukan kedua dalam masa kebal tidak melukai', () {
      final hits = <RunnerHit>[];
      final run = makeRun(LevelSession(), trackFor: singleRow(RunnerKind.crateChain, [1], [2000, 2600]))..onHit = hits.add;
      startRunning(run, 1);
      advanceToTime(run, 2700);
      expect(hits, hasLength(1));
      expect(run.lives, 2);
      expect(run.dodges, 1); // ketukan kedua lewat saat kebal
    });

    test('kebal berakhir setelah 1200 ms: tabrakan berikutnya dihitung lagi', () {
      final run = makeRun(LevelSession(), trackFor: _threeCrates);
      startRunning(run, 1);
      advanceToTime(run, 2100);
      expect(run.lives, 2);
      expect(run.invulnerable, isTrue);
      expect(run.invulnerableLeftMs, greaterThan(1000));
      advanceToTime(run, 3250);
      expect(run.invulnerable, isFalse);
      expect(run.invulnerableLeftMs, 0);
      advanceToTime(run, 3400);
      expect(run.lives, 1);
    });

    test('rintangan yang ditabrak tidak melukai dua kali dan gerakan tidak dibatalkan', () {
      final run = makeRun(LevelSession(), trackFor: singleRow(RunnerKind.crateOne, [1], [2000]));
      startRunning(run, 1);
      advanceToTime(run, 1900);
      run.jump();
      advanceToTime(run, 2100);
      expect(run.lives, 2);
      expect(run.isJumping, isTrue); // lompat tetap berjalan
      advanceToTime(run, 3000);
      expect(run.lives, 2);
    });

    test('nyawa habis: step gagal seketika, dilaporkan satu kali, dan waktu berhenti', () {
      final results = <bool>[];
      final session = LevelSession();
      final run = makeRun(session, trackFor: _threeCrates)..onStepResult = results.add;
      startRunning(run, 1);
      advanceUntil(run, RunnerPhase.result);
      expect(run.lives, 0);
      expect(run.passed, isFalse);
      expect(results, [false]);
      final frozen = run.timeMs;
      expect(frozen, lessThan(5000)); // sebelum garis finis
      tickMs(run, 1000);
      expect(run.timeMs, frozen);
      expect(results, [false]);
      expect(session.isPlaying, isTrue); // sesi baru dilapori setelah jeda hasil
    });
  });

  group('Sesi dan bintang', () {
    test('menang tiga step = tiga bintang, tiap step dilapori sekali', () {
      final session = LevelSession();
      var notifications = 0;
      session.addListener(() => notifications++);
      final run = makeRun(session, trackFor: _harmless);
      run.beginStep(1);
      var guard = 0;
      while (!session.isFinished && guard < 100000) {
        run.update(frame);
        guard++;
      }
      expect(session.isFinished, isTrue);
      expect(session.stepsWon, 3);
      expect(session.stars, 3);
      expect(run.phase, RunnerPhase.done);
      expect(notifications, 3);
    });

    test('gagal di Step 1: sesi selesai dengan nol bintang dan hanya satu laporan', () {
      final session = LevelSession();
      var notifications = 0;
      session.addListener(() => notifications++);
      final run = makeRun(session, trackFor: _threeCrates);
      run.beginStep(1);
      var guard = 0;
      while (!session.isFinished && guard < 100000) {
        run.update(frame);
        guard++;
      }
      expect(session.stars, 0);
      expect(session.stepsWon, 0);
      expect(run.phase, RunnerPhase.done);
      expect(notifications, 1);
      tickMs(run, 3000);
      expect(notifications, 1);
    });

    test('lulus dua step lalu gagal di Step 3 = dua bintang', () {
      final session = LevelSession();
      RunnerTrack trackFor(int step, Random random) => step < 3 ? _harmless(step, random) : _threeCrates(step, random);
      final run = makeRun(session, trackFor: trackFor);
      run.beginStep(1);
      var guard = 0;
      while (!session.isFinished && guard < 200000) {
        run.update(frame);
        guard++;
      }
      expect(session.stepsWon, 2);
      expect(session.stars, 2);
    });

    test('nyawa dipulihkan penuh di awal tiap step', () {
      final session = LevelSession();
      RunnerTrack trackFor(int step, Random random) => step == 1
          ? RunnerTrack(step, [makeRow(0, RunnerKind.crateOne, [1], [2000])]) // satu tabrakan di Step 1
          : _harmless(step, random);
      final run = makeRun(session, trackFor: trackFor);
      run.beginStep(1);
      advanceUntil(run, RunnerPhase.result);
      expect(run.lives, 2);
      expect(run.passed, isTrue);
      advanceUntil(run, RunnerPhase.intro);
      expect(run.step, 2);
      expect(run.lives, runnerLivesOf(2));
      expect(run.hits, 0);
    });

    test('onBeforeCommit dipanggil sebelum sesi berubah', () {
      final session = LevelSession();
      final seen = <(bool, int)>[];
      final run = makeRun(session, trackFor: _harmless)..onBeforeCommit = (won) => seen.add((won, session.stepsWon));
      run.beginStep(1);
      advanceUntil(run, RunnerPhase.gap);
      expect(seen, [(true, 0)]);
      expect(session.stepsWon, 1);
    });
  });

  group('Jeda dan lanjut', () {
    test('jeda sesi membekukan waktu simulasi', () {
      final session = LevelSession();
      final run = makeRun(session, trackFor: _harmless);
      startRunning(run, 1);
      tickMs(run, 500);
      final frozen = run.timeMs;
      session.pause();
      tickMs(run, 2000);
      expect(run.timeMs, frozen);
      session.resume();
      tickMs(run, 200);
      expect(run.timeMs, greaterThan(frozen));
    });

    test('lanjut setelah jeda: hitung mundur 3-2-1, waktu tetap beku, masukan ditolak', () {
      final run = makeRun(LevelSession(), trackFor: singleRow(RunnerKind.fenceOne, [1], [2000]));
      startRunning(run, 1);
      advanceToTime(run, 1900);
      final frozen = run.timeMs;
      run.resumeFromPause();
      expect(run.phase, RunnerPhase.resume);
      expect(run.countdownNumber, 3);
      expect(run.moveLeft(), RunnerInput.ignored);
      tickMs(run, 1500);
      expect(run.phase, RunnerPhase.resume);
      expect(run.countdownNumber, 1);
      expect(run.timeMs, frozen);
      expect(run.lives, 3); // Pagar di 2000 ms belum bisa mengenai selama waktu beku
      tickMs(run, 400);
      expect(run.phase, RunnerPhase.running);
      advanceToTime(run, 2100);
      expect(run.lives, 2); // setelah lari lanjut, Pagar tetap menabrak bila tidak dilompati
    });

    test('lanjut di tahap selain lari tidak mengubah apa pun', () {
      final run = makeRun(LevelSession(), trackFor: _harmless);
      run.beginStep(1);
      run.resumeFromPause();
      expect(run.phase, RunnerPhase.intro);
      advanceUntil(run, RunnerPhase.countdown);
      run.resumeFromPause();
      expect(run.phase, RunnerPhase.countdown);
    });

    test('gerakan yang sedang berjalan tetap berjalan setelah hitung mundur lanjut', () {
      final run = makeRun(LevelSession(), trackFor: _harmless);
      startRunning(run, 1);
      run.jump();
      tickMs(run, 100);
      run.resumeFromPause();
      tickMs(run, 2000);
      expect(run.phase, RunnerPhase.running);
      expect(run.isJumping, isTrue);
      tickMs(run, 600);
      expect(run.isJumping, isFalse);
    });
  });

  group('Pemain otomatis dan kebebasan dari laju frame', () {
    for (final dt in [1 / 30, 1 / 60, 1 / 144]) {
      test('pemain sempurna menang semua step pada laju ${(1 / dt).round()} fps (5 seed)', () {
        for (var step = 1; step <= 3; step++) {
          for (var seed = 0; seed < 5; seed++) {
            expect(playStep(step, seed, dt: dt), isTrue, reason: 'step $step seed $seed dt $dt');
          }
        }
      });
    }

    test('pemain sempurna tidak pernah tertabrak sekali pun', () {
      final session = LevelSession();
      final run = makeRun(session, random: Random(3));
      final bot = RunnerBot(run);
      run.beginStep(3);
      var guard = 0;
      while (run.phase != RunnerPhase.result && guard < 100000) {
        bot.act();
        run.update(frame);
        guard++;
      }
      expect(run.passed, isTrue);
      expect(run.hits, 0);
      expect(run.lives, runnerLivesOf(3));
    });

    test('pemain yang diam saja tidak bisa menyelesaikan satu step pun', () {
      for (var step = 1; step <= 3; step++) {
        for (var seed = 0; seed < 5; seed++) {
          final run = makeRun(LevelSession(), random: Random(step * 10 + seed));
          run.beginStep(step);
          var guard = 0;
          while (run.phase != RunnerPhase.result && guard < 100000) {
            run.update(frame);
            guard++;
          }
          expect(run.passed, isFalse, reason: 'step $step');
        }
      }
    });
  });
}
