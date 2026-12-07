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

  static bool finalUnlocked(Map<String, int> progress) =>
      totalStars(progress) >= MapConfig.finalStarsRequired;

  /// Kekurangan bintang untuk membuka node terakhir (tidak pernah negatif).
  static int starsNeeded(Map<String, int> progress) =>
      math.max(0, MapConfig.finalStarsRequired - totalStars(progress));
}
