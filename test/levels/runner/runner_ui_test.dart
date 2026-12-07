import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:champion_anthology/core/audio/audio_service.dart';
import 'package:champion_anthology/core/level/level_session.dart';
import 'package:champion_anthology/levels/level_registry.dart';
import 'package:champion_anthology/levels/runner/runner_config.dart';
import 'package:champion_anthology/levels/runner/runner_dialog.dart';
import 'package:champion_anthology/levels/runner/runner_game.dart';
import 'package:champion_anthology/levels/runner/runner_hud.dart';
import 'package:champion_anthology/levels/runner/runner_run.dart';
import 'package:champion_anthology/levels/runner/runner_swipe.dart';
import 'package:champion_anthology/levels/runner/runner_stage.dart';
import 'package:champion_anthology/levels/runner/runner_track.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'runner_test_helpers.dart';

(int, int) _pngSize(String path) {
  final bytes = File(path).readAsBytesSync();
  final data = ByteData.sublistView(Uint8List.fromList(bytes.sublist(16, 24)));
  return (data.getUint32(0), data.getUint32(4));
}

void _screen(WidgetTester tester, double width, double height, {double ratio = 3}) {
  tester.view.physicalSize = Size(width * ratio, height * ratio);
  tester.view.devicePixelRatio = ratio;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Lintasan kosong yang aman: satu Peti di jalur 0 sangat jauh di depan.
RunnerTrack _quiet(int step, Random random) => RunnerTrack(step, [
      makeRow(0, RunnerKind.crateOne, [0], [60000], laneCount: runnerLanesOf(step)),
    ]);

RunnerGame _newGame() => RunnerGame(LevelSession(), trackFor: _quiet, random: Random(1), visualRandom: Random(2));

Future<void> _pumpHud(WidgetTester tester, RunnerGame game) async {
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: RunnerHud(game: game))));
}

String _text(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(ValueKey(key))).data!;

void main() {
  group('Dialog', () {
    test('lengkap: intro 3 step, hasil 4 bintang, dan variasi reaksi', () {
      expect(RunnerDialog.stepIntro, hasLength(3));
      expect(RunnerDialog.win, hasLength(3));
      expect(RunnerDialog.lose, hasLength(3));
      expect(RunnerDialog.resultByStars, hasLength(4));
      for (final lines in [...RunnerDialog.win, ...RunnerDialog.lose, ...RunnerDialog.resultByStars]) {
        expect(lines.length, greaterThanOrEqualTo(2));
      }
      expect(RunnerDialog.dodgeReact.length, greaterThanOrEqualTo(3));
      expect(RunnerDialog.hitReact.length, greaterThanOrEqualTo(3));
      expect(RunnerDialog.lastLifeReact.length, greaterThanOrEqualTo(2));
      expect(RunnerDialog.cleanReact.length, greaterThanOrEqualTo(2));
    });

    test('semua teks tidak kosong dan hanya ASCII yang bisa digambar font piksel', () {
      final all = <String>[
        RunnerDialog.intro,
        RunnerDialog.tip,
        RunnerDialog.bannerWord,
        RunnerDialog.livesLabel,
        RunnerDialog.progressLabel,
        RunnerDialog.swipeHint,
        RunnerDialog.go,
        RunnerDialog.passed,
        RunnerDialog.failed,
        ...RunnerDialog.stepIntro,
        ...RunnerDialog.dodgeReact,
        ...RunnerDialog.hitReact,
        ...RunnerDialog.lastLifeReact,
        ...RunnerDialog.cleanReact,
        for (final l in RunnerDialog.win) ...l,
        for (final l in RunnerDialog.lose) ...l,
        for (final l in RunnerDialog.resultByStars) ...l,
        for (var s = 1; s <= 3; s++) ...[
          RunnerDialog.roundLabel(s),
          RunnerDialog.lanesLabel(s),
          RunnerDialog.rowsLabel(s),
        ],
      ];
      for (final s in all) {
        expect(s.trim(), isNotEmpty);
        for (final r in s.runes) {
          expect(r == 10 || (r >= 32 && r <= 126), isTrue, reason: 'karakter di luar ASCII pada "$s"');
        }
      }
    });

    test('label berasal dari konstanta konfigurasi', () {
      expect(RunnerDialog.roundLabel(1), 'Ronde 1/3');
      expect(RunnerDialog.roundLabel(3), 'Ronde 3/3');
      expect(RunnerDialog.lanesLabel(1), '3 jalur');
      expect(RunnerDialog.lanesLabel(2), '4 jalur');
      expect(RunnerDialog.lanesLabel(3), '5 jalur');
      expect(RunnerDialog.rowsLabel(1), '30 rintangan');
      expect(RunnerDialog.rowsLabel(2), '40 rintangan');
      expect(RunnerDialog.rowsLabel(3), '50 rintangan');
      expect(RunnerDialog.bannerWord, 'LARI');
      expect(RunnerDialog.go, 'LARI!');
      expect(RunnerDialog.passed, 'LULUS!');
      expect(RunnerDialog.failed, 'GAGAL');
    });
  });

  group('Registri level', () {
    test('Level 9 terdaftar sebagai Dash the Sprinter, setelah Mira', () {
      final level = levelById('runner');
      expect(level, isNotNull);
      expect(level!.number, 9);
      expect(level.bossName, 'Dash the Sprinter');
      expect(level.introDialog, RunnerDialog.intro);
      expect(level.tip, RunnerDialog.tip);
      expect(level.available, isTrue);
      expect(level.bossImage, 'assets/images/runner/boss_idle.png');
      expect(levelRegistry.indexOf(level), 8);
      expect(levelRegistry[7].id, 'memory');
    });

    test('nomor level berurutan 1 sampai 9 dan id unik', () {
      expect(levelRegistry.map((l) => l.number).toList().sublist(0, 9), [1, 2, 3, 4, 5, 6, 7, 8, 9]);
      expect(levelRegistry.map((l) => l.id).toSet().length, levelRegistry.length);
    });
  });

  group('Tata letak', () {
    test('zona vertikal berurutan tanpa tumpang tindih', () {
      expect(RunnerLayout.topBarBottom, lessThanOrEqualTo(RunnerLayout.bossTop));
      expect(RunnerLayout.bossBottom, lessThanOrEqualTo(RunnerLayout.progressTop));
      expect(RunnerLayout.progressBottom, lessThanOrEqualTo(RunnerLayout.trackTop));
      expect(RunnerLayout.trackBottom, lessThan(1.0));
      expect(RunnerLayout.bubbleTop + RunnerLayout.bubbleHeight, lessThanOrEqualTo(RunnerLayout.progressTop));
    });

    test('lebar jalur minimal 56 dp pada layar selebar 360 untuk semua step', () {
      for (final size in const [Size(360, 640), Size(360, 800), Size(411, 891)]) {
        for (var step = 1; step <= 3; step++) {
          expect(RunnerLayout.laneWidth(step, size), greaterThanOrEqualTo(RunnerLayout.minLaneWidth), reason: 'step $step $size');
        }
      }
    });

    test('pusat jalur berurutan dan di dalam lintasan; pemain di dalam lintasan', () {
      const size = Size(360, 800);
      final track = RunnerLayout.trackRect(size);
      for (var step = 1; step <= 3; step++) {
        double previous = track.left;
        for (var lane = 0; lane < runnerLanesOf(step); lane++) {
          final x = RunnerLayout.laneCenterX(step, lane, size);
          expect(x, greaterThan(previous), reason: 'step $step jalur $lane');
          expect(x, lessThan(track.right));
          previous = x;
        }
      }
      final y = RunnerLayout.playerY(size);
      expect(y, greaterThan(track.top));
      expect(y, lessThan(track.bottom));
      expect(RunnerLayout.pixelsPerUnit(size), greaterThan(0));
    });
  });

  group('Aset', () {
    test('ukuran PNG sesuai kisi piksel', () {
      expect(_pngSize('assets/images/runner/stage.png'), (720, 1278));
      expect(_pngSize('assets/images/runner/track_tile.png'), (60, 60));
      expect(_pngSize('assets/images/runner/player_run.png'), (240, 60));
      for (final f in ['player_jump', 'player_slide', 'player_hit']) {
        expect(_pngSize('assets/images/runner/$f.png'), (60, 60), reason: f);
      }
      expect(_pngSize('assets/images/runner/obstacle_fence.png'), (60, 36));
      expect(_pngSize('assets/images/runner/obstacle_bar.png'), (60, 36));
      expect(_pngSize('assets/images/runner/obstacle_crate.png'), (60, 60));
      expect(_pngSize('assets/images/runner/finish.png'), (720, 36));
      expect(_pngSize('assets/images/runner/heart_on.png'), (24, 24));
      expect(_pngSize('assets/images/runner/heart_off.png'), (24, 24));
    });

    test('gambar boss Dash lengkap dan folder terdaftar di pubspec', () {
      for (final f in ['boss_idle', 'boss_shock', 'boss_laugh', 'boss_defeat']) {
        expect(File('assets/images/runner/$f.png').existsSync(), isTrue, reason: f);
      }
      expect(File('pubspec.yaml').readAsStringSync(), contains('assets/images/runner/'));
    });

    test('pubspec memuat nomor versi', () {
      expect(File('pubspec.yaml').readAsStringSync(), matches(RegExp(r'version: \d+\.\d+\.\d+\+\d+')));
    });

    test('daftar aset game cocok dengan file yang ada', () {
      for (final path in _newGame().assetPaths) {
        final full = path.startsWith('assets/') ? path : 'assets/images/$path';
        expect(File(full).existsSync(), isTrue, reason: full);
      }
    });

    test('delapan SFX dan satu BGM ada dan terdaftar', () {
      final sfx = {
        Sfx.runnerJump: 'runner_jump.wav',
        Sfx.runnerSlide: 'runner_slide.wav',
        Sfx.runnerLane: 'runner_lane.wav',
        Sfx.runnerHit: 'runner_hit.wav',
        Sfx.runnerCount: 'runner_count.wav',
        Sfx.runnerClear: 'runner_clear.wav',
        Sfx.runnerWin: 'runner_win.wav',
        Sfx.runnerLose: 'runner_lose.wav',
      };
      sfx.forEach((key, name) {
        expect(key.file, name);
        final file = File('assets/audio/$name');
        expect(file.existsSync(), isTrue, reason: name);
        expect(file.lengthSync(), greaterThan(1000), reason: name);
      });
      expect(AudioService.runnerBgm, 'runner_bgm.wav');
      expect(File('assets/audio/runner_bgm.wav').lengthSync(), greaterThan(100000));
    });
  });

  group('Game', () {
    // Dibisukan agar pemutar musik (plugin platform) tidak dipanggil di lingkungan tes.
    setUp(() => AudioService.instance.muted.value = true);
    tearDown(() => AudioService.instance.muted.value = false);

    test('game mulai dari Step 1 dengan nyawa penuh', () {
      final game = _newGame();
      expect(game.stepLabel, 'Ronde');
      expect(game.displayStep.value, 1);
      expect(game.lives.value, 3);
    });

    test('swipe diteruskan ke mesin tahap saat berlari', () {
      final game = _newGame();
      game.run.beginStep(1);
      advanceUntil(game.run, RunnerPhase.running);
      game.run.update(frame);
      game.swipe(RunnerSwipe.left);
      expect(game.run.lane, 0);
      game.run.update(frame);
      game.swipe(RunnerSwipe.up);
      expect(game.run.isJumping, isTrue);
    });
  });

  group('HUD', () {
    testWidgets('label Ronde sesuai step dan baris nyawa tiap step', (tester) async {
      _screen(tester, 360, 800);
      final game = _newGame();
      await _pumpHud(tester, game);
      for (var step = 1; step <= 3; step++) {
        game.displayStep.value = step;
        game.lives.value = runnerLivesOf(step);
        await tester.pump();
        expect(_text(tester, 'round_label'), 'Ronde $step/3');
        for (var i = 0; i < 4; i++) {
          expect(find.byKey(ValueKey('heart_on_$i')), i < runnerLivesOf(step) ? findsOneWidget : findsNothing, reason: 'step $step hati $i');
        }
        expect(find.byKey(const ValueKey('heart_off_0')), findsNothing);
      }
      expect(find.byKey(const ValueKey('progress_bar')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('nyawa berkurang tampil sebagai hati kosong', (tester) async {
      _screen(tester, 360, 800);
      final game = _newGame();
      await _pumpHud(tester, game);
      game.displayStep.value = 1;
      game.lives.value = 3;
      await tester.pump();
      game.lives.value = 1;
      await tester.pump();
      expect(find.byKey(const ValueKey('heart_on_0')), findsOneWidget);
      expect(find.byKey(const ValueKey('heart_off_1')), findsOneWidget);
      expect(find.byKey(const ValueKey('heart_off_2')), findsOneWidget);
      expect(find.byKey(const ValueKey('heart_on_1')), findsNothing);
    });

    testWidgets('petunjuk geser hanya muncul bersama banner Step 1', (tester) async {
      _screen(tester, 360, 800);
      final game = _newGame();
      await _pumpHud(tester, game);
      expect(find.byKey(const ValueKey('swipe_hint')), findsNothing);
      game.displayStep.value = 1;
      game.showBanner.value = true;
      await tester.pump();
      expect(find.byKey(const ValueKey('swipe_hint')), findsOneWidget);
      expect(_text(tester, 'swipe_hint'), RunnerDialog.swipeHint);
      game.displayStep.value = 2;
      await tester.pump();
      expect(find.byKey(const ValueKey('swipe_hint')), findsNothing);
      game.showBanner.value = false;
      game.displayStep.value = 1;
      await tester.pump();
      expect(find.byKey(const ValueKey('swipe_hint')), findsNothing);
    });

    testWidgets('hitung mundur dan hasil LULUS/GAGAL tampil dari notifier', (tester) async {
      _screen(tester, 360, 800);
      final game = _newGame();
      await _pumpHud(tester, game);
      expect(find.byKey(const ValueKey('countdown_text')), findsNothing);
      expect(find.byKey(const ValueKey('result_text')), findsNothing);
      game.countText.value = '3';
      await tester.pump();
      expect(_text(tester, 'countdown_text'), '3');
      game.countText.value = RunnerDialog.go;
      await tester.pump();
      expect(_text(tester, 'countdown_text'), 'LARI!');
      game.countText.value = null;
      game.resultText.value = RunnerDialog.passed;
      await tester.pump();
      expect(_text(tester, 'result_text'), 'LULUS!');
      game.resultText.value = RunnerDialog.failed;
      await tester.pump();
      expect(_text(tester, 'result_text'), 'GAGAL');
    });

    testWidgets('area geser menerima gestur: kiri, kanan, atas, bawah', (tester) async {
      _screen(tester, 360, 800);
      final game = _newGame();
      await _pumpHud(tester, game);
      game.run.beginStep(1);
      advanceUntil(game.run, RunnerPhase.running);
      game.run.update(frame);
      final area = find.byKey(const ValueKey('track_area'));
      expect(area, findsOneWidget);
      expect(area.hitTestable(), findsOneWidget);

      Future<void> swipe(Offset delta) async {
        final g = await tester.startGesture(tester.getCenter(area));
        await g.moveBy(delta);
        await g.up();
        await tester.pump();
        game.run.update(frame);
      }

      await swipe(const Offset(-60, 0));
      expect(game.run.lane, 0);
      await swipe(const Offset(60, 0));
      expect(game.run.lane, 1);
      await swipe(const Offset(0, -60));
      expect(game.run.isJumping, isTrue);
      advanceToTime(game.run, game.run.timeMs + 700);
      await swipe(const Offset(0, 60));
      expect(game.run.isSliding, isTrue);
    });

    testWidgets('geser pendek di bawah ambang tidak memindahkan pemain', (tester) async {
      _screen(tester, 360, 800);
      final game = _newGame();
      await _pumpHud(tester, game);
      game.run.beginStep(1);
      advanceUntil(game.run, RunnerPhase.running);
      game.run.update(frame);
      final g = await tester.startGesture(tester.getCenter(find.byKey(const ValueKey('track_area'))));
      await g.moveBy(const Offset(10, 0));
      await g.up();
      await tester.pump();
      expect(game.run.lane, 1);
      expect(game.run.action, RunnerAction.none);
    });

    for (final size in const [Size(360, 640), Size(411, 891)]) {
      testWidgets('tidak ada overflow pada layar ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
        _screen(tester, size.width, size.height, ratio: 2);
        final game = _newGame();
        await _pumpHud(tester, game);
        for (var step = 1; step <= 3; step++) {
          game.displayStep.value = step;
          game.lives.value = runnerLivesOf(step);
          game.showBanner.value = true;
          game.bossSay.value = RunnerDialog.stepIntro[step - 1];
          game.countText.value = '3';
          game.resultText.value = RunnerDialog.passed;
          await tester.pump();
          expect(tester.takeException(), isNull, reason: 'step $step');
        }
      });
    }
  });
}
