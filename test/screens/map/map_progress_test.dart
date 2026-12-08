import 'package:champion_anthology/screens/map/map_config.dart';
import 'package:champion_anthology/screens/map/map_progress.dart';
import 'package:flutter_test/flutter_test.dart';

const _regular = ['fight', 'genius', 'maze', 'cooking', 'archery', 'gambler', 'rhythm', 'memory', 'runner'];

/// Bagi [total] bintang ke lawan reguler (maksimal 3 per lawan, dari lawan pertama).
Map<String, int> _progressWith(int total) {
  final map = <String, int>{};
  var left = total;
  for (final id in _regular) {
    final give = left.clamp(0, 3).toInt();
    map[id] = give;
    left -= give;
  }
  return map;
}

void main() {
  test('bintang maksimum = 9 lawan x 3', () {
    expect(MapProgress.regularCount(), 9);
    expect(MapProgress.maxStars(), 27);
  });

  test('totalStars menjumlah bintang semua lawan reguler', () {
    expect(MapProgress.totalStars(const {}), 0);
    expect(MapProgress.totalStars({'fight': 3, 'genius': 2, 'runner': 1}), 6);
    expect(MapProgress.totalStars(_progressWith(27)), 27);
  });

  test('bintang node terakhir dan id tak dikenal tidak dihitung; nilai di luar 0..3 dijepit', () {
    expect(MapProgress.totalStars({'fight': 2, MapConfig.finalId: 3, 'tidak_ada': 3}), 2);
    expect(MapProgress.totalStars({'fight': 9, 'genius': -4}), 3);
  });

  test('lawan terakhir terbuka tepat di 27 bintang (semua minigame 3 bintang)', () {
    expect(MapProgress.finalUnlocked(_progressWith(19)), isFalse);
    expect(MapProgress.finalUnlocked(_progressWith(26)), isFalse);
    expect(MapProgress.finalUnlocked(_progressWith(27)), isTrue);
    expect(MapProgress.finalUnlocked(const {}), isFalse);
  });

  test('starsNeeded tidak pernah negatif', () {
    expect(MapProgress.starsNeeded(const {}), 27);
    expect(MapProgress.starsNeeded(_progressWith(26)), 1);
    expect(MapProgress.starsNeeded(_progressWith(27)), 0);
    expect(MapProgress.starsNeeded(_progressWith(27)), 0);
  });

  test('contoh ambang: delapan lawan 3 bintang belum membuka, sembilan membuka', () {
    final eight = {for (var i = 0; i < 8; i++) _regular[i]: 3};
    final nine = {for (final id in _regular) id: 3};
    expect(MapProgress.totalStars(eight), 24);
    expect(MapProgress.finalUnlocked(eight), isFalse);
    expect(MapProgress.finalUnlocked(nine), isTrue);
  });

  test('mode Ancestor terbuka hanya saat bonus Remix 3 bintang', () {
    expect(MapProgress.ancestorUnlocked(const {}), isFalse);
    expect(MapProgress.ancestorUnlocked({MapConfig.finalId: 2}), isFalse);
    expect(MapProgress.ancestorUnlocked({MapConfig.finalId: 3}), isTrue);
  });

  test('Ancestor per peta butuh Remix 3 bintang dan peta itu sendiri 3 bintang', () {
    expect(MapProgress.ancestorOpenFor({MapConfig.finalId: 3, 'fight': 1}, 'fight'), isFalse);
    expect(MapProgress.ancestorOpenFor({MapConfig.finalId: 3, 'fight': 3}, 'fight'), isTrue);
    expect(MapProgress.ancestorOpenFor({MapConfig.finalId: 2, 'fight': 3}, 'fight'), isFalse);
    expect(MapProgress.ancestorOpenFor({MapConfig.finalId: 3}, MapConfig.finalId), isTrue);
    expect(MapProgress.creditsUnlocked({MapConfig.finalId: 3}), isTrue);
    expect(MapProgress.creditsUnlocked({MapConfig.finalId: 2}), isFalse);
  });

  group('Bintang bonus Grandmaster', () {
    test('bonus dibaca dari bintang lawan terakhir dan dipotong ke 0..3', () {
      expect(MapProgress.bonusStars(const {}), 0);
      expect(MapProgress.bonusStars({MapConfig.finalId: 2}), 2);
      expect(MapProgress.bonusStars({MapConfig.finalId: 9}), 3);
      expect(MapProgress.bonusStars({MapConfig.finalId: -1}), 0);
    });

    test('bonus tidak masuk totalStars dan tidak membuka node terakhir', () {
      final progress = {..._progressWith(10), MapConfig.finalId: 3};
      expect(MapProgress.totalStars(progress), 10);
      expect(MapProgress.finalUnlocked(progress), isFalse);
      expect(MapProgress.starsNeeded(progress), 17); // 27 - 10
    });

    test('displayTotal menambahkan bonus dan bisa melebihi maksimum (30/27)', () {
      expect(MapProgress.displayTotal({..._progressWith(27), MapConfig.finalId: 3}), 30);
      expect(MapProgress.displayTotal({..._progressWith(27), MapConfig.finalId: 3}), greaterThan(MapProgress.maxStars()));
      expect(MapProgress.displayTotal(_progressWith(12)), 12);
    });
  });
}
