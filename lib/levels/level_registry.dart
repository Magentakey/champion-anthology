import '../core/level/level_definition.dart';
import 'archery/archery_dialog.dart';
import 'archery/archery_game.dart';
import 'cooking/cooking_dialog.dart';
import 'cooking/cooking_game.dart';
import '../core/level/level_flags.dart';
import 'fight/fight_dialog.dart';
import 'fight/fight_game.dart';
import 'gambler/gambler_dialog.dart';
import 'gambler/gambler_game.dart';
import 'genius/genius_game.dart';
import 'maze/maze_dialog.dart';
import 'maze/maze_game.dart';
import 'memory/memory_dialog.dart';
import 'memory/memory_game.dart';
import 'reflex/reflex_dialog.dart';
import 'reflex/reflex_game.dart';
import 'rhythm/rhythm_dialog.dart';
import 'rhythm/rhythm_game.dart';
import 'runner/runner_dialog.dart';
import 'runner/runner_game.dart';

/// Menambah level baru = tambah satu entry di sini + satu folder di lib/levels/.
///
/// Slot Level 1 punya id 'fight' (tetap, agar bintang tersimpan dan jalur peta tidak berubah). Isinya Tap Refleks
/// (Tika the Tapper); Fight (Rock the Fighter) disimpan dan bisa dikembalikan lewat [kFightEnabled].
const levelRegistry = <LevelDefinition>[
  if (kFightEnabled)
    LevelDefinition(
      id: 'fight',
      number: 1,
      bossName: 'Rock the Fighter',
      introDialog: FightDialog.intro,
      tip: FightDialog.tip,
      bossImage: 'assets/images/fight/boss_idle.png',
      createGame: createFightGame,
      mapName: 'Rock',
      blurb: 'Pertarungan satu lawan satu',
      difficulty: LevelDifficulty.easy,
    )
  else
    LevelDefinition(
      id: 'fight',
      number: 1,
      bossName: 'Tika the Tapper',
      introDialog: ReflexDialog.intro,
      tip: ReflexDialog.tip,
      bossImage: 'assets/images/reflex/boss_idle.png',
      createGame: createReflexGame,
      mapName: 'Tika',
      blurb: 'Ketuk target sebelum hilang',
      difficulty: LevelDifficulty.easy,
    ),
  LevelDefinition(
    id: 'genius',
    number: 2,
    bossName: 'Bob the Genius',
    introDialog: 'Siapa kau?\nBerani menantangku?!\nTahu tempatmu!',
    bossImage: 'assets/images/genius/boss_idle.png',
    createGame: createGeniusGame,
    mapName: 'Bob',
    blurb: 'Jawab soal sebelum waktu habis',
    difficulty: LevelDifficulty.easy,
  ),
  LevelDefinition(
    id: 'maze',
    number: 3,
    bossName: 'Asep the Mazelogist',
    introDialog: 'Selamat datang...\nIngin merebut gelarku?\nIkuti aku...',
    tip: MazeDialog.tip,
    bossImage: 'assets/images/maze/boss_idle.png',
    createGame: createMazeGame,
    mapName: 'Asep',
    blurb: 'Cari jalan keluar labirin',
    difficulty: LevelDifficulty.medium,
  ),
  LevelDefinition(
    id: 'cooking',
    number: 4,
    bossName: 'Cooking Champion',
    introDialog: CookingDialog.intro,
    tip: CookingDialog.tip,
    bossImage: 'assets/images/cooking/boss_idle.png',
    createGame: createCookingGame,
    mapName: 'Chef',
    blurb: 'Masak sesuai pesanan',
    difficulty: LevelDifficulty.medium,
  ),
  LevelDefinition(
    id: 'archery',
    number: 5,
    bossName: 'Bima the Shooter',
    introDialog: ArcheryDialog.intro,
    tip: ArcheryDialog.tip,
    bossImage: 'assets/images/archery/boss_idle.png',
    createGame: createArcheryGame,
    mapName: 'Bima',
    blurb: 'Bidik dan lepaskan panah',
    difficulty: LevelDifficulty.hard,
  ),
  LevelDefinition(
    id: 'gambler',
    number: 6,
    bossName: 'Mr. Lexi the Gambler',
    introDialog: GamblerDialog.intro,
    tip: GamblerDialog.tip,
    bossImage: 'assets/images/gambler/boss_idle.png',
    createGame: createGamblerGame,
    mapName: 'Lexi',
    blurb: 'Tiga permainan peluang',
    difficulty: LevelDifficulty.medium,
  ),
  LevelDefinition(
    id: 'rhythm',
    number: 7,
    bossName: 'Rhea the Drummer',
    introDialog: RhythmDialog.intro,
    tip: RhythmDialog.tip,
    bossImage: 'assets/images/rhythm/boss_idle.png',
    createGame: createRhythmGame,
    mapName: 'Rhea',
    blurb: 'Ketuk pad tepat waktu',
    difficulty: LevelDifficulty.hard,
  ),
  LevelDefinition(
    id: 'memory',
    number: 8,
    bossName: 'Mira the Memory Keeper',
    introDialog: MemoryDialog.intro,
    tip: MemoryDialog.tip,
    bossImage: 'assets/images/memory/boss_idle.png',
    createGame: createMemoryGame,
    mapName: 'Mira',
    blurb: 'Ulangi urutan pad',
    difficulty: LevelDifficulty.medium,
  ),
  LevelDefinition(
    id: 'runner',
    number: 9,
    bossName: 'Dash the Sprinter',
    introDialog: RunnerDialog.intro,
    tip: RunnerDialog.tip,
    bossImage: 'assets/images/runner/boss_idle.png',
    createGame: createRunnerGame,
    mapName: 'Dash',
    blurb: 'Lari, hindari rintangan',
    difficulty: LevelDifficulty.medium,
  ),
  LevelDefinition(
    id: 'final',
    number: 10,
    bossName: 'Grandmaster',
    introDialog: 'Setiap juara sebelum dirimu\npernah menantangku.\nKini giliranmu merebut tahta ini.',
    tip: 'Sembilan remix acak, semuanya tingkat tersulit. Tiap tiga remix lulus = satu bintang. Grandmaster meminjam arena dan permainan para juara, jadi namanya tetap nama juara.',
    mapName: 'Master',
    blurb: 'Sembilan remix acak',
    difficulty: LevelDifficulty.hard,
    isFinal: true,
    isRemix: true,
  ),
];

LevelDefinition? levelById(String id) {
  for (final level in levelRegistry) {
    if (level.id == id) return level;
  }
  return null;
}
