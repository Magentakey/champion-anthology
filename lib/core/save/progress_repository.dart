import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../levels/level_registry.dart';
import '../level/level_definition.dart';

/// Di-override di main.dart dengan instance SharedPreferences asli.
final sharedPrefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override sharedPrefsProvider di main()'),
);

/// State: peta levelId -> bintang terbaik (0..3).
final progressProvider =
    NotifierProvider<ProgressNotifier, Map<String, int>>(ProgressNotifier.new);

class ProgressNotifier extends Notifier<Map<String, int>> {
  static String _key(String levelId) => 'stars_$levelId';

  @override
  Map<String, int> build() {
    final prefs = ref.read(sharedPrefsProvider);
    return {
      for (final level in levelRegistry) level.id: prefs.getInt(_key(level.id)) ?? 0,
    };
  }

  /// Simpan hanya jika lebih tinggi dari rekor sebelumnya.
  Future<void> submitStars(String levelId, int stars) async {
    final value = stars.clamp(0, 3).toInt();
    final best = state[levelId] ?? 0;
    if (value <= best) return;
    state = {...state, levelId: value};
    await ref.read(sharedPrefsProvider).setInt(_key(levelId), value);
  }

  /// Lawan terbuka selama permainannya sudah tersedia (kunci berantai dihapus sejak peta pilih lawan).
  bool isUnlocked(LevelDefinition level) => level.available;
}

/// Id lawan yang terakhir dimainkan (null = belum pernah); dipakai untuk posisi gulir awal peta.
final lastPlayedProvider = NotifierProvider<LastPlayedNotifier, String?>(LastPlayedNotifier.new);

class LastPlayedNotifier extends Notifier<String?> {
  static const key = 'last_level';

  @override
  String? build() {
    final id = ref.read(sharedPrefsProvider).getString(key);
    return id != null && levelById(id) != null ? id : null;
  }

  Future<void> set(String id) async {
    if (levelById(id) == null) return;
    state = id;
    await ref.read(sharedPrefsProvider).setString(key, id);
  }
}

/// Versi skema data simpanan. Kunci `stars_<id>` tidak berubah di versi 2, jadi tidak ada transformasi;
/// angka ini hanya fondasi untuk perubahan skema di masa depan.
const int saveVersion = 2;
const String saveVersionKey = 'save_version';

Future<void> ensureSaveVersion(SharedPreferences prefs) async {
  if (prefs.getInt(saveVersionKey) == null) {
    await prefs.setInt(saveVersionKey, saveVersion);
  }
}
