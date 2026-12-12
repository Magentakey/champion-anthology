import 'dart:math';

import 'package:champion_anthology/core/level/remix_draw.dart';
import 'package:champion_anthology/core/save/progress_repository.dart';
import 'package:champion_anthology/screens/remix_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final pool = RemixScreen.participants();

  Map<String, int> tally(Map<String, int> plays, int draws, {int seed = 1}) {
    final rng = Random(seed);
    final counts = {for (final l in pool) l.id: 0};
    String? last;
    for (var i = 0; i < draws; i++) {
      final l = RemixDraw.pick(pool, plays, rng, avoidId: last);
      counts[l.id] = counts[l.id]! + 1;
      last = l.id;
    }
    return counts;
  }

  group('RemixDraw', () {
    test('bobot turun seiring jumlah main; yang belum pernah paling berat', () {
      expect(RemixDraw.weightFor(0), 1);
      expect(RemixDraw.weightFor(1), 0.5);
      expect(RemixDraw.weightFor(4), closeTo(0.2, 1e-9));
      expect(RemixDraw.weightFor(-3), 1);
    });

    test('tidak pernah dua kali berturut-turut', () {
      final rng = Random(5);
      String? last;
      for (var i = 0; i < 500; i++) {
        final l = RemixDraw.pick(pool, const {}, rng, avoidId: last);
        expect(l.id, isNot(last));
        last = l.id;
      }
    });

    test('dengan hitungan ikut bertambah, semua lawan pernah keluar dalam 50 undian (tidak ada yang absen)', () {
      for (var seed = 0; seed < 200; seed++) {
        final rng = Random(seed);
        final plays = {for (final l in pool) l.id: 0};
        String? last;
        for (var i = 0; i < 50; i++) {
          final l = RemixDraw.pick(pool, plays, rng, avoidId: last);
          plays[l.id] = plays[l.id]! + 1;
          last = l.id;
        }
        expect(plays.values.every((c) => c > 0), isTrue, reason: 'seed $seed: $plays');
      }
    });

    test('lawan yang sering dimainkan lebih jarang keluar; yang belum pernah paling sering', () {
      final plays = {for (final l in pool) l.id: 0};
      plays[pool[6].id] = 4; // seperti Rhythm 4 kali
      plays[pool[5].id] = 1; // seperti Gambler 1 kali
      final counts = tally(plays, 20000, seed: 3);
      final rhythm = counts[pool[6].id]!;
      final gambler = counts[pool[5].id]!;
      final fresh = counts[pool[0].id]!;
      expect(rhythm, lessThan(gambler));
      expect(gambler, lessThan(fresh));
    });

    test('jangka panjang mendekati seragam bila hitungan ikut bertambah', () {
      final rng = Random(9);
      final plays = {for (final l in pool) l.id: 0};
      String? last;
      for (var i = 0; i < 900; i++) {
        final l = RemixDraw.pick(pool, plays, rng, avoidId: last);
        plays[l.id] = plays[l.id]! + 1;
        last = l.id;
      }
      final values = plays.values.toList();
      final spread = values.reduce(max) - values.reduce(min);
      expect(spread, lessThan(45), reason: '$plays'); // rata-rata 100 per lawan
    });

    test('satu lawan saja: tetap dikembalikan walau dikecualikan', () {
      final one = [pool.first];
      expect(RemixDraw.pick(one, const {}, Random(1), avoidId: pool.first.id).id, pool.first.id);
    });
  });

  group('remixPlaysProvider', () {
    test('menyimpan hitungan per lawan dan memuatnya lagi', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final c1 = ProviderContainer(overrides: [sharedPrefsProvider.overrideWithValue(prefs)]);
      addTearDown(c1.dispose);
      expect(c1.read(remixPlaysProvider)['genius'], 0);
      await c1.read(remixPlaysProvider.notifier).increment('genius');
      await c1.read(remixPlaysProvider.notifier).increment('genius');
      await c1.read(remixPlaysProvider.notifier).increment('rhythm');
      expect(c1.read(remixPlaysProvider)['genius'], 2);
      expect(prefs.getInt('remix_plays_genius'), 2);

      final c2 = ProviderContainer(overrides: [sharedPrefsProvider.overrideWithValue(prefs)]);
      addTearDown(c2.dispose);
      expect(c2.read(remixPlaysProvider)['genius'], 2);
      expect(c2.read(remixPlaysProvider)['rhythm'], 1);
      expect(c2.read(remixPlaysProvider)['maze'], 0);
    });
  });
}
