import 'package:champion_anthology/app/strings.dart';
import 'package:champion_anthology/core/save/progress_repository.dart';
import 'package:champion_anthology/screens/map/map_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _all27 = {
  'stars_fight': 3,
  'stars_genius': 3,
  'stars_maze': 3,
  'stars_cooking': 3,
  'stars_archery': 3,
  'stars_gambler': 3,
  'stars_rhythm': 3,
  'stars_memory': 3,
  'stars_runner': 3,
};

Future<void> _pumpMap(WidgetTester tester, Map<String, Object> prefs) async {
  tester.view.physicalSize = const Size(1080, 2400);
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
      GoRoute(path: '/play/:id', builder: (context, state) => Text('play ${state.pathParameters['id']}')),
      GoRoute(path: '/credits', builder: (context, state) => const Text('layar kredit')),
      GoRoute(path: '/ancestor/:id', builder: (context, state) => Text('ancestor ${state.pathParameters['id']}')),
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

Future<void> _openCard(WidgetTester tester, String id) async {
  final node = find.byKey(ValueKey('node_$id'));
  await tester.ensureVisible(node);
  await tester.pumpAndSettle();
  await tester.tap(node);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('sebelum Remix 3 bintang kartu tidak punya slide Ancestor', (tester) async {
    await _pumpMap(tester, {..._all27, 'stars_final': 2});
    await _openCard(tester, 'fight');
    expect(find.byKey(const ValueKey('card_name')), findsOneWidget);
    expect(find.byKey(const ValueKey('ancestor_card_name')), findsNothing);
    expect(find.byKey(const ValueKey('slide_next')), findsNothing);
  });

  testWidgets('setelah Remix 3 bintang slide utama adalah Ancestor, juara asli di slide kedua', (tester) async {
    await _pumpMap(tester, {..._all27, 'stars_final': 3, 'ancestor_fight': 12});
    await _openCard(tester, 'fight');
    expect(tester.widget<Text>(find.byKey(const ValueKey('ancestor_card_name'))).data, AppText.ancestorName);
    expect(tester.widget<Text>(find.byKey(const ValueKey('ancestor_card_best'))).data, AppText.ancestorBest(12));
    expect(find.byKey(const ValueKey('card_name')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('slide_next')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('card_name')), findsOneWidget);
    expect(find.byKey(const ValueKey('ancestor_card_name')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('slide_prev')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ancestor_card_name')), findsOneWidget);
  });

  testWidgets('usapan horizontal menggeser slide', (tester) async {
    await _pumpMap(tester, {..._all27, 'stars_final': 3});
    await _openCard(tester, 'genius');
    await tester.fling(find.byKey(const ValueKey('ancestor_card_name')), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('card_name')), findsOneWidget);
  });

  testWidgets('Mulai di slide Ancestor membuka jalur Ancestor lawan itu', (tester) async {
    await _pumpMap(tester, {..._all27, 'stars_final': 3});
    await _openCard(tester, 'runner');
    await tester.tap(find.byKey(const ValueKey('ancestor_start')));
    await tester.pumpAndSettle();
    expect(find.text('ancestor runner'), findsOneWidget);
  });

  testWidgets('Mulai di slide juara tetap membuka level biasa', (tester) async {
    await _pumpMap(tester, {..._all27, 'stars_final': 3});
    await _openCard(tester, 'runner');
    await tester.tap(find.byKey(const ValueKey('slide_next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('card_start')));
    await tester.pumpAndSettle();
    expect(find.text('play runner'), findsOneWidget);
  });

  testWidgets('kartu Grandmaster punya slide Ancestor Remix', (tester) async {
    await _pumpMap(tester, {..._all27, 'stars_final': 3});
    await _openCard(tester, 'final');
    expect(tester.widget<Text>(find.byKey(const ValueKey('ancestor_card_name'))).data, AppText.ancestorRemixName);
    await tester.tap(find.byKey(const ValueKey('ancestor_start')));
    await tester.pumpAndSettle();
    expect(find.text('ancestor final'), findsOneWidget);
  });

  testWidgets('Remix 3 bintang tapi peta itu baru 1 bintang: belum ada slide Ancestor', (tester) async {
    await _pumpMap(tester, {..._all27, 'stars_final': 3, 'stars_runner': 1});
    await _openCard(tester, 'runner');
    expect(find.byKey(const ValueKey('card_name')), findsOneWidget);
    expect(find.byKey(const ValueKey('ancestor_card_name')), findsNothing);
    expect(find.byKey(const ValueKey('slide_next')), findsNothing);
    expect(find.byKey(const ValueKey('card_credits')), findsNothing);
  });

  testWidgets('Remix 3 bintang: peta lain yang sudah 3 bintang tetap punya slide Ancestor', (tester) async {
    await _pumpMap(tester, {..._all27, 'stars_final': 3, 'stars_runner': 1});
    await _openCard(tester, 'fight');
    expect(find.byKey(const ValueKey('ancestor_card_name')), findsOneWidget);
  });

  testWidgets('tombol Kredit di kartu Grandmaster hanya setelah 3 bintang, membuka layar kredit', (tester) async {
    await _pumpMap(tester, {..._all27, 'stars_final': 2});
    await _openCard(tester, 'final');
    expect(find.byKey(const ValueKey('card_credits')), findsNothing);
  });

  testWidgets('Kredit tampil di kedua slide Grandmaster dan membuka /credits', (tester) async {
    await _pumpMap(tester, {..._all27, 'stars_final': 3});
    await _openCard(tester, 'final');
    expect(find.byKey(const ValueKey('card_credits')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('slide_next')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('card_credits')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('card_credits')));
    await tester.pumpAndSettle();
    expect(find.text('layar kredit'), findsOneWidget);
  });

  testWidgets('tombol Atur di peta membuka pengaturan suara', (tester) async {
    await _pumpMap(tester, _all27);
    await tester.tap(find.byKey(const ValueKey('map_settings')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('settings_title')), findsOneWidget);
    expect(find.byKey(const ValueKey('volume_music')), findsOneWidget);
    expect(find.byKey(const ValueKey('volume_sfx')), findsOneWidget);
  });

  testWidgets('banner iklan tiruan tampil di peta', (tester) async {
    await _pumpMap(tester, const {});
    expect(find.byKey(const ValueKey('banner_ad')), findsOneWidget);
  });
}
