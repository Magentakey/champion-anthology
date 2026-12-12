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

/// Level Ancestor (mode tanpa batas) per jalur: id lawan (atau 'final' untuk jalur Remix) -> level yang sedang
/// dimainkan, minimal 1. Naik tiap level lulus; gagal tidak menurunkannya. Angka ini sekaligus "level tertinggi".
final ancestorLevelProvider =
    NotifierProvider<AncestorLevelNotifier, Map<String, int>>(AncestorLevelNotifier.new);

class AncestorLevelNotifier extends Notifier<Map<String, int>> {
  static String _key(String trackId) => 'ancestor_$trackId';

  @override
  Map<String, int> build() {
    final prefs = ref.read(sharedPrefsProvider);
    return {
      for (final level in levelRegistry) level.id: (prefs.getInt(_key(level.id)) ?? 1).clamp(1, 1 << 30).toInt(),
    };
  }

  int levelOf(String trackId) => state[trackId] ?? 1;

  /// Simpan hanya jika lebih tinggi dari yang tersimpan.
  Future<void> submitLevel(String trackId, int level) async {
    if (level <= levelOf(trackId)) return;
    state = {...state, trackId: level};
    await ref.read(sharedPrefsProvider).setInt(_key(trackId), level);
  }
}

/// Berapa kali tiap lawan sudah dimainkan di Remix (id lawan -> hitungan). Data tersembunyi: tidak ditampilkan,
/// dipakai undian Remix tanpa batas agar lawan yang jarang dimainkan lebih sering muncul (`RemixDraw`).
final remixPlaysProvider =
    NotifierProvider<RemixPlaysNotifier, Map<String, int>>(RemixPlaysNotifier.new);

class RemixPlaysNotifier extends Notifier<Map<String, int>> {
  static String _key(String levelId) => 'remix_plays_$levelId';

  @override
  Map<String, int> build() {
    final prefs = ref.read(sharedPrefsProvider);
    return {
      for (final level in levelRegistry) level.id: (prefs.getInt(_key(level.id)) ?? 0).clamp(0, 1 << 30).toInt(),
    };
  }

  /// Catat bahwa lawan [levelId] baru saja dimainkan di Remix.
  Future<void> increment(String levelId) async {
    final next = (state[levelId] ?? 0) + 1;
    state = {...state, levelId: next};
    await ref.read(sharedPrefsProvider).setInt(_key(levelId), next);
  }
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
