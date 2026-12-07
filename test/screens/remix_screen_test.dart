import 'dart:math';

import 'package:champion_anthology/app/strings.dart';
import 'package:champion_anthology/core/level/level_definition.dart';
import 'package:champion_anthology/core/level/level_game.dart';
import 'package:champion_anthology/core/level/level_session.dart';
import 'package:champion_anthology/core/level/remix_mode.dart';
import 'package:champion_anthology/core/save/progress_repository.dart';
import 'package:champion_anthology/screens/remix_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Game tiruan: tanpa aset dan tanpa HUD; tes menentukan hasilnya lewat sesi.
class _StubGame extends LevelGame {
  _StubGame(super.session, this.levelId);

  final String levelId;

  @override
  void startStep(int step) {}
}

class _Harness {
  final List<String> built = [];
  final List<LevelSession> sessions = [];
  final List<bool> modeAtBuild = [];
  final List<String> ids = [];

  LevelGame build(LevelDefinition level, LevelSession session) {
    built.add(level.id);
    ids.add(level.id);
    sessions.add(session);
    modeAtBuild.add(RemixMode.active);
    return _StubGame(session, level.id);
  }
}

Future<(_Harness, SharedPreferences)> _pump(WidgetTester tester, {int seed = 7}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  SharedPreferences.setMockInitialValues({});
  final store = await SharedPreferences.getInstance();
  final harness = _Harness();
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => RemixScreen(random: Random(seed), gameBuilder: harness.build, betweenMs: 10),
      ),
      GoRoute(path: '/levels', builder: (context, state) => const Text('peta')),
      GoRoute(path: '/ending', builder: (context, state) => const Text('layar ending')),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPrefsProvider.overrideWithValue(store)],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await _settle(tester);
  return (harness, store);
}

/// Game Flame terus menjadwalkan frame, jadi pumpAndSettle tidak dipakai; majukan waktu secukupnya.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
}

/// Selesaikan remix yang sedang berjalan: menang atau kalah, lalu lewati jeda antar-remix.
Future<void> _finishCurrent(WidgetTester tester, _Harness h, {required bool win}) async {
  final session = h.sessions.last;
  if (win) {
    session.winStep();
  } else {
    session.loseStep();
  }
  await _settle(tester);
}

void main() {
  tearDown(() => RemixMode.active = false);

  testWidgets('peserta: sembilan lawan reguler yang permainannya ada', (tester) async {
    final ids = RemixScreen.participants().map((l) => l.id).toList();
    expect(ids, ['fight', 'genius', 'maze', 'cooking', 'archery', 'gambler', 'rhythm', 'memory', 'runner']);
  });

  testWidgets('mode Remix menyala, game mulai di Step 3, dan penghitung menunjukkan 1/9', (tester) async {
    final (h, _) = await _pump(tester);
    expect(RemixMode.active, isTrue);
    expect(h.modeAtBuild.single, isTrue);
    expect(h.sessions.single.step, 3);
    expect(tester.widget<Text>(find.byKey(const ValueKey('remix_counter'))).data, AppText.remixTitle(1, 9));
  });

  testWidgets('sembilan remix berurutan, tiap minigame tepat sekali, lalu hasil 3 bintang', (tester) async {
    final (h, store) = await _pump(tester);
    for (var i = 0; i < 9; i++) {
      expect(h.built, hasLength(i + 1), reason: 'remix ${i + 1}');
      await _finishCurrent(tester, h, win: true);
    }

    expect(h.built.toSet(), RemixScreen.participants().map((l) => l.id).toSet());
    expect(h.built, hasLength(9));
    expect(find.byKey(const ValueKey('remix_result_title')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const ValueKey('remix_summary'))).data, AppText.remixSummary(9, 9));
    expect(store.getInt('stars_final'), 3);
  });

  testWidgets('gagal tetap lanjut: 4 lulus dari 9 = 2 bintang', (tester) async {
    final (h, store) = await _pump(tester);
    for (var i = 0; i < 9; i++) {
      await _finishCurrent(tester, h, win: i < 4);
    }
    expect(h.built, hasLength(9));
    expect(tester.widget<Text>(find.byKey(const ValueKey('remix_summary'))).data, AppText.remixSummary(4, 9));
    expect(store.getInt('stars_final'), 2);
    expect(tester.widget<Text>(find.byKey(const ValueKey('remix_message'))).data, contains(AppText.remixLines[2]));
  });

  testWidgets('semua gagal: 0 bintang dan tidak ada rekor tersimpan', (tester) async {
    final (h, store) = await _pump(tester);
    for (var i = 0; i < 9; i++) {
      await _finishCurrent(tester, h, win: false);
    }
    expect(tester.widget<Text>(find.byKey(const ValueKey('remix_summary'))).data, AppText.remixSummary(0, 9));
    expect(store.getInt('stars_final'), isNull);
  });

  testWidgets('jeda antar-remix menampilkan hasil remix dan lawan berikutnya', (tester) async {
    final (h, _) = await _pump(tester);
    h.sessions.last.winStep();
    await tester.pump(const Duration(milliseconds: 1));
    expect(tester.widget<Text>(find.byKey(const ValueKey('remix_between_result'))).data, AppText.remixPass);
    await _settle(tester);
    expect(find.byKey(const ValueKey('remix_between_result')), findsNothing);
    expect(h.built, hasLength(2));
  });

  testWidgets('Ulangi di hasil akhir memulai putaran baru dari remix 1', (tester) async {
    final (h, _) = await _pump(tester);
    for (var i = 0; i < 9; i++) {
      await _finishCurrent(tester, h, win: true);
    }
    await tester.tap(find.text(AppText.restart));
    await _settle(tester);

    expect(h.built, hasLength(10));
    expect(find.byKey(const ValueKey('remix_result_title')), findsNothing);
    expect(tester.widget<Text>(find.byKey(const ValueKey('remix_counter'))).data, AppText.remixTitle(1, 9));
  });

  testWidgets('penghitung Remix berupa pop up yang hilang setelah 5 detik', (tester) async {
    await _pump(tester);
    expect(find.byKey(const ValueKey('remix_counter')), findsOneWidget);
    await tester.pump(const Duration(seconds: RemixScreen.counterSeconds - 1));
    expect(find.byKey(const ValueKey('remix_counter')), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const ValueKey('remix_counter')), findsNothing);
  });

  testWidgets('hanya Remix 3 bintang yang memunculkan tombol Akhir cerita, dan tombol itu membuka ending', (tester) async {
    final (h, _) = await _pump(tester);
    for (var i = 0; i < 9; i++) {
      await _finishCurrent(tester, h, win: i < 7);
    }
    expect(find.byKey(const ValueKey('remix_ending')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('remix_ending')));
    await _settle(tester);
    expect(find.text('layar ending'), findsOneWidget);
  });

  testWidgets('di bawah 3 bintang tidak ada tombol Akhir cerita', (tester) async {
    final (h, _) = await _pump(tester);
    for (var i = 0; i < 9; i++) {
      await _finishCurrent(tester, h, win: i < 6);
    }
    expect(find.byKey(const ValueKey('remix_ending')), findsNothing);
  });

  testWidgets('Gambler dimainkan di Step 2 (Lempar Koin) dan selesai setelah satu kemenangan', (tester) async {
    final (h, _) = await _pump(tester);
    for (var i = 0; i < 9; i++) {
      final id = h.ids.last;
      final session = h.sessions.last;
      if (id == 'gambler') {
        expect(session.step, 2);
        expect(session.finalStep, 2);
      } else {
        expect(session.step, 3);
        expect(session.finalStep, 3);
      }
      await _finishCurrent(tester, h, win: true);
    }
  });

  testWidgets('DEV: devSkipToResult menampilkan hasil 9/9 (3 bintang) dengan tombol Akhir cerita, tanpa menyimpan',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final store = await SharedPreferences.getInstance();
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (context, state) => const RemixScreen(devSkipToResult: true)),
        GoRoute(path: '/levels', builder: (context, state) => const Text('peta')),
        GoRoute(path: '/ending', builder: (context, state) => const Text('layar ending')),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPrefsProvider.overrideWithValue(store)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await _settle(tester);

    expect(tester.widget<Text>(find.byKey(const ValueKey('remix_summary'))).data, AppText.remixSummary(9, 9));
    expect(find.byKey(const ValueKey('remix_ending')), findsOneWidget);
    expect(store.getInt('stars_final'), isNull);
    expect(RemixMode.active, isFalse);

    await tester.tap(find.byKey(const ValueKey('remix_ending')));
    await _settle(tester);
    expect(find.text('layar ending'), findsOneWidget);
  });

  testWidgets('menutup layar mematikan mode Remix', (tester) async {
    await _pump(tester);
    expect(RemixMode.active, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(RemixMode.active, isFalse);
  });
}
