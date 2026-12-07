import 'level_game.dart';
import 'level_session.dart';

typedef LevelGameFactory = LevelGame Function(LevelSession session);

/// Label kesulitan untuk peta (hanya saran, bukan kunci).
enum LevelDifficulty { easy, medium, hard }

/// Data statis satu level. Logika gameplay-nya hidup di folder `lib/levels/<id>/`.
class LevelDefinition {
  final String id;
  final int number;
  final String bossName;
  final String introDialog;

  /// null = level belum dibuat (tampil terkunci / "segera hadir").
  final LevelGameFactory? createGame;

  /// Gambar boss untuk kartu lawan (path aset penuh). null = ikon placeholder.
  final String? bossImage;

  /// Petunjuk singkat di kartu lawan (mis. kontrol). null = tidak ada.
  final String? tip;

  /// Nama pendek di pil node peta. null = memakai [bossName].
  final String? mapName;

  /// Satu baris cara main bila [tip] kosong.
  final String? blurb;

  /// Saran kesulitan di kartu lawan.
  final LevelDifficulty difficulty;

  /// Node lawan terakhir: terbuka lewat total bintang, tidak dihitung dalam bintang maksimum.
  final bool isFinal;

  /// Lawan Remix (Grandmaster): permainannya dirangkai dari minigame lain oleh layar Remix, bukan satu [createGame].
  final bool isRemix;

  const LevelDefinition({
    required this.id,
    required this.number,
    required this.bossName,
    required this.introDialog,
    this.createGame,
    this.bossImage,
    this.tip,
    this.mapName,
    this.blurb,
    this.difficulty = LevelDifficulty.medium,
    this.isFinal = false,
    this.isRemix = false,
  });

  bool get available => createGame != null || isRemix;

  /// Nama untuk pil node di peta.
  String get shortName => mapName ?? bossName;

  /// Gelar lawan tanpa nama pribadi ("Rock the Fighter" -> "Fighter"). Dipakai Remix, karena di sana semua lawan
  /// adalah Grandmaster yang tanpa nama. Tanpa " the " (mis. "Cooking Champion") dipakai utuh.
  String get bossTitle {
    const marker = ' the ';
    final i = bossName.indexOf(marker);
    return i < 0 ? bossName : bossName.substring(i + marker.length);
  }
}
