import 'package:champion_anthology/app/strings.dart';
import 'package:champion_anthology/core/level/level_definition.dart';
import 'package:champion_anthology/levels/level_registry.dart';
import 'package:champion_anthology/screens/map/opponent_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pumpCard(
  WidgetTester tester,
  LevelDefinition level, {
  int stars = 0,
  String? lockedText,
  VoidCallback? onStart,
  VoidCallback? onClose,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: OpponentCard(
            level: level,
            unit: 1.5,
            stars: stars,
            finalLockedText: lockedText,
            onStart: onStart ?? () {},
            onClose: onClose ?? () {},
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

String _text(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(ValueKey(key))).data!;

void main() {
  group('Label kesulitan', () {
    test('tiga tingkat punya label dan jumlah titik berbeda', () {
      expect(OpponentCard.difficultyLabel(LevelDifficulty.easy), AppText.difficultyEasy);
      expect(OpponentCard.difficultyLabel(LevelDifficulty.medium), AppText.difficultyMedium);
      expect(OpponentCard.difficultyLabel(LevelDifficulty.hard), AppText.difficultyHard);
      expect(OpponentCard.difficultyPips(LevelDifficulty.easy), 1);
      expect(OpponentCard.difficultyPips(LevelDifficulty.medium), 2);
      expect(OpponentCard.difficultyPips(LevelDifficulty.hard), 3);
    });
  });

  group('Isi kartu per lawan', () {
    for (final level in levelRegistry.where((l) => !l.isFinal)) {
      testWidgets('${level.id}: nama, kesulitan, cara main, dan tombol Mulai', (tester) async {
        await _pumpCard(tester, level, stars: 2);
        expect(_text(tester, 'card_name'), level.bossName);
        expect(_text(tester, 'difficulty_label'), OpponentCard.difficultyLabel(level.difficulty));
        expect(_text(tester, 'card_tip'), level.tip ?? level.blurb);
        expect(find.byKey(const ValueKey('card_start')), findsOneWidget);
        expect(find.byKey(const ValueKey('card_close')), findsOneWidget);
        expect(find.byKey(const ValueKey('card_locked_text')), findsNothing);
        expect(find.byKey(const ValueKey('card_soon_text')), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Aksi', () {
    testWidgets('tombol Mulai dan Tutup memanggil callback masing-masing', (tester) async {
      var started = 0;
      var closed = 0;
      await _pumpCard(tester, levelById('runner')!, onStart: () => started++, onClose: () => closed++);
      await tester.tap(find.byKey(const ValueKey('card_start')));
      await tester.pump();
      expect([started, closed], [1, 0]);
      await tester.tap(find.byKey(const ValueKey('card_close')));
      await tester.pump();
      expect([started, closed], [1, 1]);
    });
  });

  group('Lawan terakhir', () {
    testWidgets('terkunci: teks kebutuhan bintang, tanpa Mulai', (tester) async {
      await _pumpCard(tester, levelById(_finalId)!, lockedText: AppText.needStars(20, 5));
      expect(_text(tester, 'card_locked_text'), AppText.needStars(20, 5));
      expect(find.byKey(const ValueKey('card_start')), findsNothing);
      expect(find.byKey(const ValueKey('card_soon_text')), findsNothing);
    });

    testWidgets('terbuka: kartu Grandmaster punya dialog, cara main, dan tombol Mulai', (tester) async {
      await _pumpCard(tester, levelById(_finalId)!);
      expect(_text(tester, 'card_name'), 'Grandmaster');
      expect(find.byKey(const ValueKey('card_dialog')), findsOneWidget);
      expect(find.byKey(const ValueKey('card_tip')), findsOneWidget);
      expect(find.byKey(const ValueKey('card_start')), findsOneWidget);
      expect(find.byKey(const ValueKey('card_soon_text')), findsNothing);
      expect(find.byKey(const ValueKey('card_locked_text')), findsNothing);
    });
  });

  group('Teks', () {
    test('semua teks peta hanya berisi ASCII (font piksel tidak punya aksen)', () {
      final strings = <String>[
        AppText.mapTitle,
        AppText.close,
        AppText.howToPlay,
        AppText.difficultyEasy,
        AppText.difficultyMedium,
        AppText.difficultyHard,
        AppText.needStars(20, 5),
        AppText.comingSoon,
        AppText.levelUnavailable,
        for (final l in levelRegistry) ...[l.shortName, l.bossName, l.blurb ?? '', l.introDialog],
      ];
      for (final s in strings) {
        expect(s.runes.every((r) => r < 128), isTrue, reason: s);
      }
    });
  });
}

const _finalId = 'final';
