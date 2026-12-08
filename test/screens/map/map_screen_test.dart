import 'package:champion_anthology/app/strings.dart';
import 'package:champion_anthology/core/ads/ad_service.dart';
import 'package:champion_anthology/core/save/progress_repository.dart';
import 'package:champion_anthology/levels/level_registry.dart';
import 'package:champion_anthology/screens/map/map_config.dart';
import 'package:champion_anthology/screens/map/map_layout.dart';
import 'package:champion_anthology/screens/map/map_screen.dart';
import 'package:champion_anthology/shared/widgets/fake_ad.dart';
import 'package:champion_anthology/shared/widgets/pixel_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _regular = ['fight', 'genius', 'maze', 'cooking', 'archery', 'gambler', 'rhythm', 'memory', 'runner'];

/// Bagi [total] bintang ke lawan reguler sebagai isi penyimpanan.
Map<String, Object> _stars(int total) {
  final map = <String, Object>{};
  var left = total;
  for (final id in _regular) {
    final give = left.clamp(0, 3).toInt();
    if (give > 0) map['stars_$id'] = give;
    left -= give;
  }
  return map;
}

Future<SharedPreferences> _pumpMap(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
  Size size = const Size(360, 800),
}) async {
  tester.view.physicalSize = Size(size.width * 3, size.height * 3);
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
  return store;
}

Finder _node(String id) => find.byKey(ValueKey('node_$id'));

Finder _filledStarsIn(Finder node) =>
    find.descendant(of: node, matching: find.byWidgetPredicate((w) => w is PixelStar && w.filled));

String _text(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(ValueKey(key))).data!;

Future<void> _openCard(WidgetTester tester, String id) async {
  await tester.ensureVisible(_node(id));
  await tester.pumpAndSettle();
  await tester.tap(_node(id));
  await tester.pumpAndSettle();
}

void main() {
  group('Isi peta', () {
    testWidgets('sepuluh node, judul, dan total bintang awal', (tester) async {
      await _pumpMap(tester);
      for (final id in MapConfig.order) {
        expect(_node(id), findsOneWidget, reason: id);
      }
      expect(find.text(AppText.mapTitle), findsOneWidget);
      expect(_text(tester, 'total_stars'), '0/27');
      expect(find.text(AppText.back), findsOneWidget);
    });

    testWidgets('nama pendek tiap lawan tampil di pil node', (tester) async {
      await _pumpMap(tester);
      for (final id in MapConfig.order) {
        expect(find.descendant(of: _node(id), matching: find.text(levelById(id)!.shortName)), findsOneWidget, reason: id);
      }
    });

    testWidgets('bintang tiap node mengikuti penyimpanan dan total bintang dijumlah', (tester) async {
      await _pumpMap(tester, prefs: {'stars_runner': 2, 'stars_fight': 3, 'stars_memory': 1});
      expect(_filledStarsIn(_node('runner')), findsNWidgets(2));
      expect(_filledStarsIn(_node('fight')), findsNWidgets(3));
      expect(_filledStarsIn(_node('memory')), findsNWidgets(1));
      expect(_filledStarsIn(_node('genius')), findsNothing);
      expect(_text(tester, 'total_stars'), '6/27');
    });

    testWidgets('cincin berdenyut hanya di lawan reguler yang belum berbintang', (tester) async {
      await _pumpMap(tester, prefs: {'stars_runner': 1});
      Finder ring(String id) => find.descendant(of: _node(id), matching: find.byKey(const ValueKey('pulse_ring')));
      expect(ring('fight'), findsOneWidget);
      expect(ring('genius'), findsOneWidget);
      expect(ring('runner'), findsNothing);
      expect(ring(MapConfig.finalId), findsNothing);
    });

    testWidgets('cincin berhenti berdenyut sendiri (animasi tidak berjalan terus)', (tester) async {
      await _pumpMap(tester);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('Lawan terakhir', () {
    testWidgets('terkunci di 26 bintang: gembok dan penghitung 26/27', (tester) async {
      await _pumpMap(tester, prefs: _stars(26));
      expect(find.descendant(of: _node(MapConfig.finalId), matching: find.byType(PixelLock)), findsOneWidget);
      expect(_text(tester, 'final_progress'), '26/27');
    });

    testWidgets('terbuka di 27 bintang: tanpa gembok dan tanpa penghitung', (tester) async {
      await _pumpMap(tester, prefs: _stars(27));
      expect(find.descendant(of: _node(MapConfig.finalId), matching: find.byType(PixelLock)), findsNothing);
      expect(find.byKey(const ValueKey('final_progress')), findsNothing);
    });

    testWidgets('kartu terkunci menampilkan kebutuhan bintang tanpa tombol Mulai', (tester) async {
      await _pumpMap(tester, prefs: _stars(7));
      await _openCard(tester, MapConfig.finalId);
      expect(_text(tester, 'card_locked_text'), AppText.needStars(27, 7));
      expect(find.byKey(const ValueKey('card_start')), findsNothing);
    });

    testWidgets('kartu terbuka: Grandmaster dengan tombol Mulai (Remix), tanpa teks terkunci atau segera hadir',
        (tester) async {
      await _pumpMap(tester, prefs: _stars(27));
      await _openCard(tester, MapConfig.finalId);
      expect(_text(tester, 'card_name'), 'Grandmaster');
      expect(find.byKey(const ValueKey('card_start')), findsOneWidget);
      expect(find.byKey(const ValueKey('card_soon_text')), findsNothing);
      expect(find.byKey(const ValueKey('card_locked_text')), findsNothing);
    });

    testWidgets('bintang bonus Grandmaster menambah total di bilah atas dan berwarna neon bila melebihi maksimum',
        (tester) async {
      await _pumpMap(tester, prefs: {..._stars(27), 'stars_final': 3});
      expect(_text(tester, 'total_stars'), '30/27');
      final style = tester.widget<Text>(find.byKey(const ValueKey('total_stars'))).style!;
      expect(style.color, MapScreen.neon);
    });

    testWidgets('total yang belum melebihi maksimum tetap berwarna krem', (tester) async {
      await _pumpMap(tester, prefs: {..._stars(20), 'stars_final': 2});
      expect(_text(tester, 'total_stars'), '22/27');
      final style = tester.widget<Text>(find.byKey(const ValueKey('total_stars'))).style!;
      expect(style.color, PixelUi.cream);
    });
  });

  group('Kartu lawan', () {
    testWidgets('ketuk node membuka kartu lawan; ketuk gelap menutupnya', (tester) async {
      await _pumpMap(tester);
      expect(find.byKey(const ValueKey('card_name')), findsNothing);
      await _openCard(tester, 'fight');
      expect(_text(tester, 'card_name'), 'Rock the Fighter');
      expect(find.byKey(const ValueKey('card_start')), findsOneWidget);

      await tester.tapAt(const Offset(180, 120)); // area gelap di atas kartu
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('card_name')), findsNothing);
    });

    testWidgets('tombol Tutup menutup kartu dan tombol Kembali sistem menutup kartu lebih dulu', (tester) async {
      await _pumpMap(tester);
      await _openCard(tester, 'genius');
      await tester.tap(find.byKey(const ValueKey('card_close')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('card_name')), findsNothing);

      await _openCard(tester, 'maze');
      expect(find.byKey(const ValueKey('card_name')), findsOneWidget);
      await tester.state<NavigatorState>(find.byType(Navigator).first).maybePop();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('card_name')), findsNothing);
      expect(find.byKey(const ValueKey('map_title')), findsOneWidget); // masih di peta
    });

    testWidgets('mengetuk node lain saat kartu terbuka hanya mungkin setelah kartu ditutup', (tester) async {
      await _pumpMap(tester);
      await _openCard(tester, 'fight');
      await tester.tapAt(const Offset(180, 120));
      await tester.pumpAndSettle();
      await _openCard(tester, 'genius');
      expect(_text(tester, 'card_name'), 'Bob the Genius');
    });

    testWidgets('Mulai menyimpan lawan terakhir dimainkan dan membuka permainan', (tester) async {
      final store = await _pumpMap(tester);
      await _openCard(tester, 'runner');
      await tester.tap(find.byKey(const ValueKey('card_start')));
      await tester.pumpAndSettle();

      expect(store.getString('last_level'), 'runner');
      expect(find.text('play runner'), findsOneWidget);
    });
  });

  group('Gulir dan navigasi', () {
    testWidgets('tanpa lawan terakhir dimainkan, peta mulai dari atas', (tester) async {
      await _pumpMap(tester);
      final position = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
      expect(position.pixels, 0);
    });

    testWidgets('peta mulai dari node lawan yang terakhir dimainkan', (tester) async {
      await _pumpMap(tester, prefs: {'last_level': 'maze'});
      final position = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
      const u = 1.5; // 360 dp lebar
      const banner = kShowBannerAds ? FakeAdConfig.bannerHeight : 0.0;
      const viewport = 800 - MapConfig.barHeight * u - banner;
      final expected = MapLayout.initialOffset(viewportHeight: viewport, u: u, id: 'maze');
      expect(expected, greaterThan(0));
      expect(position.pixels, closeTo(expected, 1));
    });

    testWidgets('node dekat ujung bawah dijepit pada batas gulir', (tester) async {
      await _pumpMap(tester, prefs: {'last_level': 'runner'});
      final position = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
      expect(position.pixels, closeTo(position.maxScrollExtent, 1));
    });

    testWidgets('tombol Kembali menuju menu utama', (tester) async {
      await _pumpMap(tester);
      await tester.tap(find.text(AppText.back));
      await tester.pumpAndSettle();
      expect(find.text('menu'), findsOneWidget);
    });
  });

  group('Ukuran layar', () {
    for (final size in const [Size(320, 568), Size(360, 640), Size(411, 891)]) {
      testWidgets('semua node bisa diketuk (>= 48 dp) dan tanpa overflow di ${size.width.toInt()}x${size.height.toInt()}',
          (tester) async {
        await _pumpMap(tester, size: size);
        for (final id in MapConfig.order) {
          await tester.ensureVisible(_node(id));
          await tester.pumpAndSettle();
          final box = tester.getSize(_node(id));
          expect(box.width, greaterThanOrEqualTo(48), reason: id);
          expect(box.height, greaterThanOrEqualTo(48), reason: id);
          expect(_node(id).hitTestable(), findsOneWidget, reason: id);
        }
        expect(tester.takeException(), isNull);
      });

      testWidgets('kartu semua lawan muat tanpa overflow di ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
        await _pumpMap(tester, size: size);
        for (final id in MapConfig.order) {
          await _openCard(tester, id);
          expect(find.byKey(const ValueKey('card_name')), findsOneWidget, reason: id);
          expect(tester.takeException(), isNull, reason: id);
          await tester.tapAt(Offset(size.width / 2, 60));
          await tester.pumpAndSettle();
        }
      });
    }
  });
}
