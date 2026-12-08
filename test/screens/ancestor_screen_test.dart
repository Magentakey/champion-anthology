import 'dart:math';

import 'package:champion_anthology/app/strings.dart';
import 'package:champion_anthology/core/ads/ad_service.dart';
import 'package:champion_anthology/core/level/ancestor_mode.dart';
import 'package:champion_anthology/core/level/level_definition.dart';
import 'package:champion_anthology/core/level/level_game.dart';
import 'package:champion_anthology/core/level/level_session.dart';
import 'package:champion_anthology/core/level/remix_mode.dart';
import 'package:champion_anthology/core/save/progress_repository.dart';
import 'package:champion_anthology/screens/ancestor_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubGame extends LevelGame {
  _StubGame(super.session);

  @override
  void startStep(int step) {}
}

class _Harness {
  final List<String> ids = [];
  final List<LevelSession> sessions = [];
  final List<bool> remixAtBuild = [];
  final List<bool> ancestorAtBuild = [];

  LevelGame build(LevelDefinition level, LevelSession session) {
    ids.add(level.id);
    sessions.add(session);
    remixAtBuild.add(RemixMode.active);
    ancestorAtBuild.add(AncestorMode.active);
    return _StubGame(session);
  }
}

Future<(_Harness, SharedPreferences)> _pump(
  WidgetTester tester, {
  String track = 'fight',
  Map<String, Object> prefs = const {},
  AdService ad = const FakeAdService(seconds: 1, skipAfterSeconds: 0),
  int adIntervalSeconds = 1 << 20,
  int seed = 3,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  SharedPreferences.setMockInitialValues(prefs);
  final store = await SharedPreferences.getInstance();
  final harness = _Harness();
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => AncestorScreen(
          trackId: track,
          random: Random(seed),
          gameBuilder: harness.build,
          passMs: 10,
        ),
      ),
      GoRoute(path: '/levels', builder: (context, state) => const Text('peta')),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(store),
        adServiceProvider.overrideWithValue(ad),
        adSchedulerProvider.overrideWithValue(AdScheduler(intervalSeconds: adIntervalSeconds)),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await _settle(tester);
  return (harness, store);
}

Future<void> _settle(WidgetTester tester, {int ms = 60}) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(Duration(milliseconds: ms));
  }
}

Future<void> _finish(WidgetTester tester, _Harness h, {required bool win}) async {
  final session = h.sessions.last;
  win ? session.winStep() : session.loseStep();
  await _settle(tester);
}

void main() {
  tearDown(() {
    RemixMode.active = false;
    AncestorMode.active = false;
  });

  testWidgets('mulai di level tersimpan; mode Ancestor menyala; step acak 2 atau 3 (bukan 1)', (tester) async {
    final (h, _) = await _pump(tester, prefs: {'ancestor_fight': 5});
    expect(AncestorMode.active, isTrue);
    expect(RemixMode.active, isFalse);
    expect(h.ancestorAtBuild.single, isTrue);
    expect(tester.widget<Text>(find.byKey(const ValueKey('ancestor_counter'))).data, AppText.ancestorLevel(5));
    expect(AncestorScreen.steps, [2, 3]);
    expect([2, 3], contains(h.sessions.single.step));
  });

  testWidgets('tanpa data tersimpan mulai dari level 1', (tester) async {
    await _pump(tester);
    expect(tester.widget<Text>(find.byKey(const ValueKey('ancestor_counter'))).data, AppText.ancestorLevel(1));
  });

  testWidgets('menang: level naik, disimpan, dan level berikutnya dimulai otomatis', (tester) async {
    final (h, store) = await _pump(tester, prefs: {'ancestor_fight': 5});
    await _finish(tester, h, win: true);
    expect(store.getInt('ancestor_fight'), 6);
    expect(h.ids, hasLength(2));
    expect(tester.widget<Text>(find.byKey(const ValueKey('ancestor_counter'))).data, AppText.ancestorLevel(6));
  });

  testWidgets('gagal: ulang level yang sama, level tersimpan tidak turun, lewati-iklan baru muncul setelah 2 gagal', (tester) async {
    final (h, store) = await _pump(tester, prefs: {'ancestor_fight': 7});
    await _finish(tester, h, win: false);
    expect(find.byKey(const ValueKey('ancestor_end_result')), findsOneWidget);
    expect(find.byKey(const ValueKey('ancestor_skip_ad')), findsNothing);
    final step = h.sessions.first.step;

    await tester.tap(find.byKey(const ValueKey('ancestor_retry')));
    await _settle(tester);
    expect(h.ids, hasLength(2));
    expect(h.sessions.last.step, step);
    expect(tester.widget<Text>(find.byKey(const ValueKey('ancestor_counter'))).data, AppText.ancestorLevel(7));

    await _finish(tester, h, win: false);
    expect(find.byKey(const ValueKey('ancestor_skip_ad')), findsOneWidget);
    expect(store.getInt('ancestor_fight'), 7);
  });

  testWidgets('lewati level lewat iklan berhadiah ditonton habis: level naik', (tester) async {
    final (h, store) = await _pump(tester, prefs: {'ancestor_fight': 7}, ad: const FakeAdService(seconds: 1, skipAfterSeconds: 5));
    await _finish(tester, h, win: false);
    await tester.tap(find.byKey(const ValueKey('ancestor_retry')));
    await _settle(tester);
    await _finish(tester, h, win: false);
    await tester.tap(find.byKey(const ValueKey('ancestor_skip_ad')));
    await tester.pump();
    expect(find.byKey(const ValueKey('ad_title')), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await _settle(tester);
    expect(store.getInt('ancestor_fight'), 8);
    expect(tester.widget<Text>(find.byKey(const ValueKey('ancestor_counter'))).data, AppText.ancestorLevel(8));
  });

  testWidgets('iklan berhadiah dilewati di tengah: tanpa hadiah, level tidak naik', (tester) async {
    final (h, store) = await _pump(tester, prefs: {'ancestor_fight': 7}, ad: const FakeAdService(seconds: 5, skipAfterSeconds: 0));
    await _finish(tester, h, win: false);
    await tester.tap(find.byKey(const ValueKey('ancestor_retry')));
    await _settle(tester);
    await _finish(tester, h, win: false);
    await tester.tap(find.byKey(const ValueKey('ancestor_skip_ad')));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(const ValueKey('ad_skip')));
    await _settle(tester);
    expect(store.getInt('ancestor_fight'), 7);
    expect(find.byKey(const ValueKey('ancestor_end_result')), findsOneWidget);
  });

  testWidgets('interstitial muncul di jeda hasil bila jadwal 3 menit sudah lewat, dan bisa dilewati', (tester) async {
    final (h, _) = await _pump(tester, adIntervalSeconds: 0, ad: const FakeAdService(seconds: 5, skipAfterSeconds: 0));
    await _finish(tester, h, win: true);
    expect(find.byKey(const ValueKey('ad_title')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('ad_skip')));
    await _settle(tester);
    expect(find.byKey(const ValueKey('ad_title')), findsNothing);
    expect(h.ids, hasLength(2)); // level berikutnya jalan setelah iklan
  });

  testWidgets('tanpa jadwal jatuh tempo tidak ada iklan di jeda hasil', (tester) async {
    final (h, _) = await _pump(tester);
    await _finish(tester, h, win: true);
    expect(find.byKey(const ValueKey('ad_title')), findsNothing);
  });

  testWidgets('detik bermain dihitung untuk jadwal iklan', (tester) async {
    final (h, _) = await _pump(tester, adIntervalSeconds: 3, ad: const FakeAdService(seconds: 5, skipAfterSeconds: 0));
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await _finish(tester, h, win: true);
    expect(find.byKey(const ValueKey('ad_title')), findsOneWidget);
  });

  testWidgets('jalur Remix: tiap level satu lawan acak dengan tuning Remix dan kulit Ancestor', (tester) async {
    final (h, store) = await _pump(tester, track: 'final', seed: 11);
    expect(h.remixAtBuild.single, isTrue);
    expect(h.ancestorAtBuild.single, isTrue);
    expect(h.sessions.single.step, 3);
    for (var i = 0; i < 4; i++) {
      await _finish(tester, h, win: true);
    }
    expect(store.getInt('ancestor_final'), 5);
    expect(h.ids.toSet().length, greaterThan(1));
    expect(h.ids.every((id) => id != 'final'), isTrue);
  });

  testWidgets('menutup layar mematikan mode Ancestor dan Remix', (tester) async {
    await _pump(tester, track: 'final');
    await tester.pumpWidget(const SizedBox());
    expect(AncestorMode.active, isFalse);
    expect(RemixMode.active, isFalse);
  });
}
