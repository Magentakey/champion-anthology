import 'package:champion_anthology/app/strings.dart';
import 'package:champion_anthology/screens/credits_data.dart';
import 'package:champion_anthology/screens/credits_screen.dart';
import 'package:champion_anthology/screens/story_data.dart';
import 'package:champion_anthology/screens/storyboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

Future<void> _pumpRouter(WidgetTester tester, {required Widget home}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (context, state) => home),
      GoRoute(path: '/menu', builder: (context, state) => const Text('menu')),
      GoRoute(path: '/credits', builder: (context, state) => const Text('layar kredit')),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(MaterialApp.router(routerConfig: router));
  await tester.pump();
}

/// Navigasi go_router butuh beberapa frame (rebuild router lalu transisi halaman) sebelum rute baru terlihat.
Future<void> _advance(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  group('Data kredit', () {
    test('semua teks ASCII agar tampil di font pixel', () {
      for (final section in credits) {
        expect(section.title.codeUnits.every((c) => c < 128), isTrue, reason: section.title);
        for (final line in section.lines) {
          expect(line.codeUnits.every((c) => c < 128), isTrue, reason: line);
        }
      }
      for (final line in creditTeam) {
        expect(line.codeUnits.every((c) => c < 128), isTrue, reason: line);
      }
    });

    test('bagian wajib ada: judul game, proyek, most contributing member, teknologi, terima kasih', () {
      final titles = credits.map((s) => s.title).toList();
      expect(titles, containsAll(['CHAMPION ANTHOLOGY', 'PROYEK', 'SPECIAL THANKS', 'TEKNOLOGI', 'TERIMA KASIH']));
    });

    test('urutan: PROYEK, lalu TIM (nama tiap anggota), lalu SPECIAL THANKS paling akhir sebelum teknologi', () {
      final titles = credits.map((s) => s.title).toList();
      expect(titles.indexOf('PROYEK'), lessThan(titles.indexOf('TIM')));
      expect(titles.indexOf('TIM'), titles.indexOf('SPECIAL THANKS') - 1);
    });

    test('TIM memuat ketiga anggota dengan NIM dan peran Developer', () {
      final tim = credits.firstWhere((s) => s.title == 'TIM').lines;
      expect(tim, containsAll(['RAMDHANY SUNARTO', 'GILANG PUTRA WARDANA', 'MUHAMMAD ANDI RIZKY MAULANA IBRAHIM']));
      expect(tim, containsAll(['1152800005 - Developer', '1152800013 - Developer', '1152800022 - Developer']));
    });

    test('proyek memuat mata kuliah, program studi, dan kampus; kontributor utama adalah Claude', () {
      final proyek = credits.firstWhere((s) => s.title == 'PROYEK').lines.join(' ');
      expect(proyek, contains('Kewirausahaan Lanjut'));
      expect(proyek, contains('Informatika'));
      expect(proyek, contains('Institut Teknologi Indonesia'));
      expect(credits.firstWhere((s) => s.title == 'SPECIAL THANKS').lines, ['Claude']);
      expect(credits.any((s) => s.title == 'DIBANTU'), isFalse);
    });
  });

  group('CreditsScreen', () {
    testWidgets('menampilkan bagian yang punya isi dan menyembunyikan bagian kosong', (tester) async {
      await _pumpRouter(
        tester,
        home: const CreditsScreen(
          backRoute: '/menu',
          scrollSeconds: 1,
          sections: [
            CreditSection('ATAS', ['baris satu']),
            CreditSection('KOSONG', []),
          ],
        ),
      );
      expect(find.byKey(const ValueKey('credit_title_ATAS')), findsOneWidget);
      expect(find.byKey(const ValueKey('credit_title_KOSONG')), findsNothing);
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('gulir otomatis menyala lagi setelah pengguna menggulir sendiri', (tester) async {
      await _pumpRouter(
        tester,
        home: CreditsScreen(backRoute: '/menu', scrollSeconds: 20, sections: [
          CreditSection('ATAS', [for (var i = 0; i < 60; i++) 'baris $i']),
        ]),
      );
      ScrollController ctrl() => tester.widget<SingleChildScrollView>(find.byKey(const ValueKey('credits_scroll'))).controller!;
      await tester.pump(const Duration(seconds: 1));
      final auto = ctrl().offset;
      expect(auto, greaterThan(0));

      await tester.drag(find.byKey(const ValueKey('credits_scroll')), const Offset(0, -200));
      await tester.pump(const Duration(milliseconds: 600)); // fling selesai
      final afterDrag = ctrl().offset;
      await tester.pump(const Duration(milliseconds: 500));
      expect(ctrl().offset, afterDrag, reason: 'selama jeda tidak bergulir sendiri');

      await tester.pump(const Duration(seconds: 2)); // lewat jeda: pewaktu menyalakan animasi gulir
      await tester.pump(const Duration(milliseconds: 100)); // frame pertama animasi hanya menetapkan waktu mulai
      await tester.pump(const Duration(seconds: 1));
      expect(ctrl().offset, greaterThan(afterDrag));
    });

    testWidgets('tombol Kembali menuju rute asal', (tester) async {
      await _pumpRouter(
        tester,
        home: const CreditsScreen(backRoute: '/menu', scrollSeconds: 1, sections: [
          CreditSection('ATAS', ['baris satu']),
        ]),
      );
      await tester.tap(find.text(AppText.creditsBack));
      await _advance(tester);
      expect(find.text('menu'), findsOneWidget);
    });
  });

  group('Akhir cerita (StoryboardScreen dengan endingPanels)', () {
    testWidgets('ketuk sampai semua panel muncul, lalu Lanjut membuka kredit', (tester) async {
      await _pumpRouter(tester, home: const StoryboardScreen(panels: endingPanels, nextRoute: '/credits'));
      expect(find.text(AppText.storyContinue), findsNothing);
      for (var i = 0; i < endingPanels.length - 1; i++) {
        await tester.tapAt(const Offset(100, 100));
        await tester.pump(const Duration(milliseconds: 500));
      }
      expect(find.text(AppText.storyContinue), findsOneWidget);
      await tester.tap(find.text(AppText.storyContinue));
      await _advance(tester);
      expect(find.text('layar kredit'), findsOneWidget);
    });

    testWidgets('Lewati langsung membuka kredit', (tester) async {
      await _pumpRouter(tester, home: const StoryboardScreen(panels: endingPanels, nextRoute: '/credits'));
      await tester.tap(find.text(AppText.storySkip));
      await _advance(tester);
      expect(find.text('layar kredit'), findsOneWidget);
    });
  });
}
