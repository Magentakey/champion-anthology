import 'package:champion_anthology/app/strings.dart';
import 'package:champion_anthology/core/save/progress_repository.dart';
import 'package:champion_anthology/screens/map/map_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _regular = ['fight', 'genius', 'maze', 'cooking', 'archery', 'gambler', 'rhythm', 'memory', 'runner'];

/// Semua peta 3 bintang + Remix 3 bintang = Ancestor terbuka di semua jalur.
Map<String, Object> _allOpen() => {
      for (final id in _regular) 'stars_$id': 3,
      'stars_final': 3,
    };

Future<void> _pumpMap(WidgetTester tester, Map<String, Object> prefs) async {
  tester.view.physicalSize = const Size(360 * 3, 800 * 3);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues(prefs);
  final store = await SharedPreferences.getInstance();
  final router = GoRouter(
    initialLocation: '/levels',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const Text('menu')),
      GoRoute(path: '/levels', builder: (context, state) => const MapScreen()),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPrefsProvider.overrideWithValue(store)],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _panel(String id) => find.byKey(ValueKey('leaderboard_$id'));

Future<void> _openPopup(WidgetTester tester, String id) async {
  await tester.ensureVisible(_panel(id));
  await tester.pumpAndSettle();
  await tester.tap(_panel(id));
  await tester.pumpAndSettle();
}

String _text(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(ValueKey(key))).data!;

void main() {
  testWidgets('panel peringkat tidak ada sebelum Ancestor terbuka', (tester) async {
    await _pumpMap(tester, {for (final id in _regular) 'stars_$id': 3});
    expect(_panel('runner'), findsNothing);
    expect(_panel('final'), findsNothing);
  });

  testWidgets('Ancestor terbuka: setiap jalur punya panel peringkat dengan tiga teratas', (tester) async {
    await _pumpMap(tester, _allOpen());
    for (final id in [..._regular, 'final']) {
      await tester.ensureVisible(_panel(id));
      expect(_panel(id), findsOneWidget, reason: id);
      for (final rank in [1, 2, 3]) {
        expect(find.descendant(of: _panel(id), matching: find.byKey(ValueKey('lb_top_$rank'))), findsOneWidget, reason: '$id #$rank');
      }
    }
  });

  testWidgets('mengetuk panel membuka popup halaman 1 (peringkat 1-10) dan baris diri sendiri di bawah', (tester) async {
    await _pumpMap(tester, _allOpen());
    await _openPopup(tester, 'runner');
    expect(find.text(AppText.leaderboardTitle), findsWidgets);
    expect(_text(tester, 'lb_page'), '1/51');
    expect(find.byKey(const ValueKey('lb_row_1')), findsWidgets);
    expect(find.byKey(const ValueKey('lb_row_10')), findsWidgets);
    expect(find.byKey(const ValueKey('lb_row_11')), findsNothing);
    // Belum pernah main Ancestor: Level 0 dan peringkat terakhir (501).
    final me = find.byKey(const ValueKey('lb_me'));
    expect(find.descendant(of: me, matching: find.text('#501')), findsOneWidget);
    expect(find.descendant(of: me, matching: find.text(AppText.leaderboardYou)), findsOneWidget);
    expect(find.descendant(of: me, matching: find.text('0')), findsOneWidget);
  });

  testWidgets('halaman berikutnya dan sebelumnya; tombol mati di ujung', (tester) async {
    await _pumpMap(tester, _allOpen());
    await _openPopup(tester, 'runner');
    await tester.tap(find.byKey(const ValueKey('lb_next')));
    await tester.pumpAndSettle();
    expect(_text(tester, 'lb_page'), '2/51');
    expect(find.byKey(const ValueKey('lb_row_11')), findsWidgets);
    expect(find.byKey(const ValueKey('lb_row_1')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('lb_prev')));
    await tester.pumpAndSettle();
    expect(_text(tester, 'lb_page'), '1/51');
    // Di halaman pertama, Sebelumnya tidak berpengaruh.
    await tester.tap(find.byKey(const ValueKey('lb_prev')));
    await tester.pumpAndSettle();
    expect(_text(tester, 'lb_page'), '1/51');
  });

  testWidgets('level Ancestor tersimpan menentukan peringkat dan baris diri sendiri ikut berubah', (tester) async {
    // Tersimpan level 6 = sudah lulus 5 level.
    await _pumpMap(tester, {..._allOpen(), 'ancestor_runner': 6});
    await _openPopup(tester, 'runner');
    final me = find.byKey(const ValueKey('lb_me'));
    expect(find.descendant(of: me, matching: find.text('5')), findsOneWidget);
    expect(find.descendant(of: me, matching: find.text('#501')), findsNothing);
  });

  testWidgets('tombol Tutup menutup popup', (tester) async {
    await _pumpMap(tester, _allOpen());
    await _openPopup(tester, 'final');
    expect(find.byKey(const ValueKey('lb_title')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('lb_close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('lb_title')), findsNothing);
  });
}
