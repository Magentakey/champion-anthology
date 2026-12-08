import 'package:champion_anthology/app/strings.dart';
import 'package:champion_anthology/core/ads/ad_service.dart';
import 'package:champion_anthology/shared/widgets/fake_ad.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AdScheduler', () {
    test('bawaan tiap 3 menit (180 detik) waktu bermain', () {
      expect(AdScheduler.defaultIntervalSeconds, 180);
      final s = AdScheduler();
      s.addSeconds(179);
      expect(s.due, isFalse);
      s.addSeconds(1);
      expect(s.due, isTrue);
    });

    test('hitungan mulai dari nol setelah iklan tampil', () {
      final s = AdScheduler(intervalSeconds: 10)..addSeconds(25);
      expect(s.due, isTrue);
      s.markShown();
      expect(s.playedSeconds, 0);
      expect(s.due, isFalse);
      s.addSeconds(10);
      expect(s.due, isTrue);
    });
  });

  group('iklan tiruan', () {
    Future<void> openAd(WidgetTester tester, {required bool rewarded, int seconds = 5, int skipAfter = 3}) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showFakeAd(context, rewarded: rewarded, seconds: seconds, skipAfterSeconds: skipAfter),
              child: const Text('buka'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('buka'));
      await tester.pump();
    }

    testWidgets('tombol lewati baru muncul setelah beberapa detik', (tester) async {
      await openAd(tester, rewarded: false);
      expect(find.byKey(const ValueKey('ad_skip')), findsNothing);
      await tester.pump(const Duration(seconds: 3));
      expect(find.byKey(const ValueKey('ad_skip')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('ad_skip')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const ValueKey('ad_title')), findsNothing);
    });

    testWidgets('iklan habis sendiri setelah hitung mundur', (tester) async {
      await openAd(tester, rewarded: false, seconds: 2, skipAfter: 1);
      expect(find.byKey(const ValueKey('ad_title')), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const ValueKey('ad_title')), findsNothing);
    });

    testWidgets('iklan berhadiah: label lewati menyebut tanpa hadiah', (tester) async {
      await openAd(tester, rewarded: true, skipAfter: 0);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(AppText.adSkipNoReward), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('ad_skip')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    });
  });
}
