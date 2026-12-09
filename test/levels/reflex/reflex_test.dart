import 'dart:io';
import 'dart:math';

import 'package:champion_anthology/core/level/level_flags.dart';
import 'package:champion_anthology/core/level/level_session.dart';
import 'package:champion_anthology/core/level/remix_mode.dart';
import 'package:champion_anthology/levels/level_registry.dart';
import 'package:champion_anthology/levels/reflex/reflex_config.dart';
import 'package:champion_anthology/levels/reflex/reflex_dialog.dart';
import 'package:champion_anthology/levels/reflex/reflex_game.dart';
import 'package:champion_anthology/levels/reflex/reflex_hud.dart';
import 'package:champion_anthology/levels/reflex/reflex_round.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

ReflexRound _round(int step, {int seed = 1}) => ReflexRound(reflexSteps[step - 1], random: Random(seed));

/// Majukan waktu sampai ada target tampil.
void _untilTarget(ReflexRound r) {
  for (var i = 0; i < 200 && r.targets.isEmpty; i++) {
    r.update(50);
  }
}

void main() {
  group('Konfigurasi', () {
    test('makin sulit: lebih banyak target, lebih singkat, lebih padat; pengecoh hanya di Step 3', () {
      for (var i = 1; i < reflexSteps.length; i++) {
        expect(reflexSteps[i].hits, greaterThan(reflexSteps[i - 1].hits));
        expect(reflexSteps[i].lifetimeMs, lessThan(reflexSteps[i - 1].lifetimeMs));
        expect(reflexSteps[i].spawnMs, lessThan(reflexSteps[i - 1].spawnMs));
        expect(reflexSteps[i].maxActive, greaterThanOrEqualTo(reflexSteps[i - 1].maxActive));
      }
      expect(reflexSteps[0].decoyPercent, 0);
      expect(reflexSteps[1].decoyPercent, 0);
      expect(reflexSteps[2].decoyPercent, greaterThan(0));
      for (final s in reflexSteps) {
        expect(s.maxActive, lessThanOrEqualTo(reflexCells));
        expect(s.lives, greaterThan(0));
      }
    });

    test('Remix memakai tempo Step 3 tetapi singkat', () {
      RemixMode.active = true;
      addTearDown(() => RemixMode.active = false);
      final c = reflexStepConfig(1);
      expect(c.lifetimeMs, reflexSteps[2].lifetimeMs);
      expect(c.spawnMs, reflexSteps[2].spawnMs);
      expect(c.hits, lessThan(reflexSteps[2].hits));
    });

    test('di luar Remix memakai angka step', () {
      expect(reflexStepConfig(2), reflexSteps[1]);
    });
  });

  group('ReflexRound', () {
    test('target pertama muncul setelah jeda awal, bukan langsung', () {
      final r = _round(1);
      r.update(reflexStartDelayMs - 100);
      expect(r.targets, isEmpty);
      r.update(200);
      expect(r.targets, hasLength(1));
    });

    test('mengetuk target menambah hit dan menghapusnya', () {
      final r = _round(1);
      _untilTarget(r);
      final t = r.targets.first;
      final e = r.tap(t.id)!;
      expect(e.kind, ReflexEventKind.hit);
      expect(r.hits, 1);
      expect(r.targets, isEmpty);
      expect(r.tap(t.id), isNull, reason: 'target sudah hilang');
    });

    test('target yang lolos mengurangi nyawa; nyawa habis = kalah', () {
      final r = _round(1);
      var misses = 0;
      for (var i = 0; i < 400 && !r.lost; i++) {
        misses += r.update(100).where((e) => e.kind == ReflexEventKind.miss).length;
      }
      expect(r.lost, isTrue);
      expect(misses, reflexSteps[0].lives);
      expect(r.targets, isEmpty);
    });

    test('mengetuk terus-menerus sampai target terpenuhi = menang', () {
      final r = _round(1);
      for (var i = 0; i < 2000 && !r.won; i++) {
        r.update(100);
        for (final t in List.of(r.targets)) {
          r.tap(t.id);
        }
      }
      expect(r.won, isTrue);
      expect(r.hits, reflexSteps[0].hits);
      expect(r.lives, reflexSteps[0].lives);
    });

    test('tidak pernah melebihi jumlah target bersamaan dan tidak menumpuk di satu sel', () {
      for (var step = 1; step <= 3; step++) {
        final r = _round(step, seed: step);
        for (var i = 0; i < 300 && !r.lost; i++) {
          r.update(40);
          expect(r.targets.length, lessThanOrEqualTo(reflexSteps[step - 1].maxActive));
          expect({for (final t in r.targets) t.cell}.length, r.targets.length);
          for (final t in List.of(r.targets)) {
            if (!t.decoy && t.ageMs > 200) r.tap(t.id);
          }
        }
      }
    });

    test('pengecoh hanya muncul di step yang mengizinkan dan mengetuknya mengurangi nyawa', () {
      final easy = _round(1);
      for (var i = 0; i < 300; i++) {
        easy.update(100);
        for (final t in List.of(easy.targets)) {
          expect(t.decoy, isFalse);
          easy.tap(t.id);
        }
      }
      final hard = ReflexRound(
        const ReflexStep(hits: 100, lives: 50, lifetimeMs: 950, spawnMs: 560, maxActive: 3, decoyPercent: 20),
        random: Random(7),
      );
      ReflexTarget? decoy;
      for (var i = 0; i < 4000 && decoy == null && !hard.lost; i++) {
        hard.update(30);
        for (final t in List.of(hard.targets)) {
          if (t.decoy) {
            decoy = t;
          } else {
            hard.tap(t.id);
          }
        }
      }
      expect(decoy, isNotNull);
      final livesBefore = hard.lives;
      final e = hard.tap(decoy!.id)!;
      expect(e.kind, ReflexEventKind.decoyHit);
      expect(hard.lives, livesBefore - 1);
    });

    test('pengecoh yang dibiarkan lolos tidak menghukum', () {
      final r = ReflexRound(
        const ReflexStep(hits: 5, lives: 2, lifetimeMs: 500, spawnMs: 400, maxActive: 1, decoyPercent: 100),
        random: Random(3),
      );
      for (var i = 0; i < 100; i++) {
        r.update(100);
      }
      expect(r.lives, 2);
      expect(r.hits, 0);
    });
  });

  group('Level terdaftar', () {
    test('slot Level 1 (id fight) berisi Tika the Tapper bila Fight disimpan', () {
      final level = levelById('fight')!;
      expect(level.number, 1);
      expect(level.available, isTrue);
      if (!kFightEnabled) {
        expect(level.bossName, 'Tika the Tapper');
        expect(level.bossImage, 'assets/images/reflex/boss_idle.png');
        expect(level.shortName.length, lessThanOrEqualTo(8));
      }
    });

    test('gambar boss lengkap, folder terdaftar di pubspec, dan daftar aset ada', () {
      for (final f in ['boss_idle', 'boss_shock', 'boss_laugh', 'boss_defeat']) {
        expect(File('assets/images/reflex/$f.png').existsSync(), isTrue, reason: f);
      }
      expect(File('pubspec.yaml').readAsStringSync(), contains('assets/images/reflex/'));
      for (final path in ReflexGame(LevelSession()).assetPaths) {
        expect(File('assets/images/$path').existsSync(), isTrue, reason: path);
      }
    });

    test('dialog lengkap', () {
      expect(ReflexDialog.stepIntro, hasLength(3));
      expect(ReflexDialog.resultByStars, hasLength(4));
      for (final lines in [ReflexDialog.hit, ReflexDialog.miss, ReflexDialog.decoy]) {
        expect(lines.length, greaterThanOrEqualTo(2));
      }
    });
  });

  group('ReflexHud', () {
    void screen(WidgetTester tester) {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    testWidgets('banner step tampil dulu, lalu kisi target; mengetuk target menaikkan hit', (tester) async {
      screen(tester);
      final game = ReflexGame(LevelSession(), random: Random(1));
      game.round = ReflexRound(reflexSteps[0], random: Random(1));
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: ReflexHud(game: game))));
      expect(find.text('STEP 1'), findsOneWidget);

      game.bannerVisible.value = false;
      _untilTarget(game.round!);
      game.frame.value++;
      await tester.pump();
      final target = game.round!.targets.first;
      final finder = find.byKey(ValueKey('reflex_target_${target.id}'));
      expect(finder, findsOneWidget);

      await tester.tap(finder);
      await tester.pump();
      expect(game.round!.hits, 1);
      expect(find.byKey(ValueKey('reflex_target_${target.id}')), findsNothing);
    });
  });
}
