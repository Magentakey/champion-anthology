import 'dart:math';

import 'level_definition.dart';

/// Undian lawan untuk jalur Remix tanpa batas (Ancestor Remix): lawan yang jarang dimainkan lebih sering keluar.
///
/// Tiap lawan punya hitungan "sudah dimainkan di Remix" yang tersimpan (tidak pernah ditampilkan). Bobot undian
/// `1 / (1 + dimainkan)`: lawan yang belum pernah dimainkan bobotnya 1, yang sudah empat kali 0,2. Karena yang jarang
/// dimainkan selalu lebih berpeluang, frekuensi tiap lawan dalam jangka panjang mendekati sama. Lawan yang baru saja
/// keluar tidak ikut diundi, jadi tidak pernah muncul dua kali berturut-turut.
abstract final class RemixDraw {
  /// Bobot undian untuk lawan yang sudah dimainkan [plays] kali.
  static double weightFor(int plays) => 1 / (1 + max(0, plays));

  /// Pilih satu lawan dari [pool]. [plays] = hitungan per id lawan (id yang tak ada dianggap 0).
  /// [avoidId] dikecualikan bila masih ada pilihan lain.
  static LevelDefinition pick(List<LevelDefinition> pool, Map<String, int> plays, Random rng, {String? avoidId}) {
    assert(pool.isNotEmpty);
    var candidates = [for (final l in pool) if (l.id != avoidId) l];
    if (candidates.isEmpty) candidates = pool;
    final weights = [for (final l in candidates) weightFor(plays[l.id] ?? 0)];
    final total = weights.fold<double>(0, (a, b) => a + b);
    var roll = rng.nextDouble() * total;
    for (var i = 0; i < candidates.length; i++) {
      roll -= weights[i];
      if (roll < 0) return candidates[i];
    }
    return candidates.last;
  }
}
