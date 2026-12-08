import 'package:flame/cache.dart';

import '../level/ancestor_mode.dart';
import '../level/remix_mode.dart';

/// Load aset hanya untuk level aktif, dan bersihkan saat level ditutup.
/// Path relatif terhadap assets/images/ (mis. 'genius/boss.png').
class AssetLoader {
  const AssetLoader._();

  static final RegExp _bossFile = RegExp(r'^[a-z]+/boss_(idle|shock|laugh|defeat)\.png$');

  /// Folder aset Grandmaster (Remix) dan Ancestor (mode tanpa batas).
  static const remixFolder = 'remix';
  static const ancestorFolder = 'ancestor';

  /// Folder kulit lawan yang berlaku sekarang: Ancestor mengalahkan Remix (jalur Ancestor-Remix memakai keduanya,
  /// yaitu tuning Remix dengan tampilan Ancestor). null = lawan asli.
  static String? get skinFolder => AncestorMode.active
      ? ancestorFolder
      : RemixMode.active
          ? remixFolder
          : null;

  /// Mengganti aset lawan dengan kulit [folder]: gambar boss tiap level dan lembar sprite Rock di Level Fight.
  /// Mengembalikan [path] apa adanya bila bukan aset lawan.
  static String skinPathFor(String folder, String path) {
    final boss = _bossFile.firstMatch(path);
    if (boss != null) return '$folder/boss_${boss.group(1)}.png';
    if (path == 'fight/rock_sheet.png') return folder == remixFolder ? '$folder/master_sheet.png' : '$folder/ancestor_sheet.png';
    return path;
  }

  /// Kulit Grandmaster (Remix); dipertahankan untuk tes dan kode lama.
  static String remixPathFor(String path) => skinPathFor(remixFolder, path);

  /// Potret dan nama lawan di HUD Level Fight untuk kulit yang berlaku: (path aset, nama).
  static (String, String) fightOpponentHud() => switch (skinFolder) {
        ancestorFolder => ('assets/images/ancestor/portrait_ancestor.png', 'ANCESTOR'),
        remixFolder => ('assets/images/remix/portrait_master.png', 'MASTER'),
        _ => ('assets/images/fight/portrait_rock.png', 'ROCK'),
      };

  /// Gambar dimuat dengan kunci [path] asli, sehingga kode game tidak perlu tahu bahwa gambarnya diganti.
  static Future<void> load(Images images, List<String> paths) async {
    if (paths.isEmpty) return;
    final folder = skinFolder;
    if (folder == null) {
      await images.loadAll(paths);
      return;
    }
    for (final path in paths) {
      await images.load(skinPathFor(folder, path), key: path);
    }
  }

  static void unload(Images images) => images.clearCache();
}
