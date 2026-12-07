import 'dart:math' as math;

import '../../core/level/star_calculator.dart';
import '../../levels/level_registry.dart';
import 'map_config.dart';

/// Hitungan bintang total untuk peta (murni).
class MapProgress {
  const MapProgress._();

  /// Lawan reguler: sudah ada permainannya dan bukan node terakhir.
  static int regularCount() => levelRegistry.where((l) => !l.isFinal && l.available).length;

  static int maxStars() => regularCount() * StarCalculator.totalSteps;

  static int totalStars(Map<String, int> progress) {
    var sum = 0;
    for (final level in levelRegistry) {
      if (level.isFinal || !level.available) continue;
      sum += (progress[level.id] ?? 0).clamp(0, StarCalculator.totalSteps).toInt();
    }
    return sum;
  }

  /// Bintang bonus dari lawan terakhir (Remix Grandmaster), 0..3. Tidak ikut dalam [totalStars] dan
  /// tidak dihitung untuk syarat membuka node terakhir.
  static int bonusStars(Map<String, int> progress) {
    final level = levelById(MapConfig.finalId);
    if (level == null || !level.available) return 0;
    return (progress[level.id] ?? 0).clamp(0, StarCalculator.totalSteps).toInt();
  }

  /// Angka di bilah atas peta: bintang reguler ditambah bonus. Bisa melebihi [maxStars] (mis. 30/27).
  static int displayTotal(Map<String, int> progress) => totalStars(progress) + bonusStars(progress);

  static bool finalUnlocked(Map<String, int> progress) =>
      totalStars(progress) >= MapConfig.finalStarsRequired;

  /// Kekurangan bintang untuk membuka node terakhir (tidak pernah negatif).
  static int starsNeeded(Map<String, int> progress) =>
      math.max(0, MapConfig.finalStarsRequired - totalStars(progress));
}
