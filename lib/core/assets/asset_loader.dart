import 'package:flame/cache.dart';

import '../level/remix_mode.dart';

/// Load aset hanya untuk level aktif, dan bersihkan saat level ditutup.
/// Path relatif terhadap assets/images/ (mis. 'genius/boss.png').
class AssetLoader {
  const AssetLoader._();

  static final RegExp _bossFile = RegExp(r'^[a-z]+/boss_(idle|shock|laugh|defeat)\.png$');

  /// Folder aset Grandmaster (Remix).
  static const remixFolder = 'remix';

  /// Di Remix semua lawan tampil sebagai Grandmaster: gambar boss tiap level dan lembar sprite Rock diganti.
  /// Mengembalikan [path] apa adanya bila bukan aset lawan. Hasilnya tetap dimuat dengan kunci [path] asli,
  /// sehingga kode game tidak perlu tahu bahwa gambarnya diganti.
  static String remixPathFor(String path) {
    final boss = _bossFile.firstMatch(path);
    if (boss != null) return '$remixFolder/boss_${boss.group(1)}.png';
    if (path == 'fight/rock_sheet.png') return '$remixFolder/master_sheet.png';
    return path;
  }

  static Future<void> load(Images images, List<String> paths) async {
    if (paths.isEmpty) return;
    if (!RemixMode.active) {
      await images.loadAll(paths);
      return;
    }
    for (final path in paths) {
      final source = remixPathFor(path);
      await images.load(source, key: path);
    }
  }

  static void unload(Images images) => images.clearCache();
}
