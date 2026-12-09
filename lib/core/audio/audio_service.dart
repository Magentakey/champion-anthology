import 'dart:async';

import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../level/level_flags.dart';

/// Daftar SFX. File ada di assets/audio/ (ganti dengan menimpa file bernama sama).
enum Sfx {
  correct('correct.wav'),
  wrong('wrong.wav'),
  tick('tick.wav'),
  stepUp('step_up.wav'),
  win('win.wav'),
  lose('lose.wav'),

  // Level Fight (dibuat oleh tools/audio/generate_fight_audio.py)
  punch('punch.wav'),
  kick('kick.wav'),
  heavy('heavy.wav'),
  block('block.wav'),
  hurt('hurt.wav'),
  ko('ko.wav'),
  whoosh('whoosh.wav'),
  knifeHit('knife_hit.wav'),
  bell('bell.wav'),
  crowd('crowd.wav'),
  warning('warning.wav'),
  finisher('finisher.wav'),

  // Level Cooking (dibuat oleh tools/audio/generate_cooking_audio.py)
  chop('chop.wav'),
  sizzle('sizzle.wav'),
  bubble('bubble.wav'),
  burn('burn.wav'),

  // Level Panahan (dibuat oleh tools/audio/generate_archery_audio.py)
  bowDraw('bow_draw.wav'),
  arrowShoot('arrow_shoot.wav'),
  arrowHit('arrow_hit.wav'),
  bullseye('bullseye.wav'),

  // Level Gambler (dibuat oleh tools/audio/generate_gambler_audio.py)
  cardFlip('card_flip.wav'),
  coinToss('coin_toss.wav'),
  cupSlide('cup_slide.wav'),
  winChime('win_chime.wav'),
  loseBuzz('lose_buzz.wav'),

  // Level Rhythm (dibuat oleh tools/audio/generate_rhythm_audio.py)
  rhythmHitPerfect('rhythm_hit_perfect.wav'),
  rhythmHitGood('rhythm_hit_good.wav'),
  rhythmMiss('rhythm_miss.wav'),
  rhythmCount('rhythm_count.wav'),

  // Level Memory (dibuat oleh tools/audio/generate_memory_audio.py)
  memoryNote0('memory_note_0.wav'),
  memoryNote1('memory_note_1.wav'),
  memoryNote2('memory_note_2.wav'),
  memoryNote3('memory_note_3.wav'),
  memoryNote4('memory_note_4.wav'),
  memoryNote5('memory_note_5.wav'),
  memoryNote6('memory_note_6.wav'),
  memoryNote7('memory_note_7.wav'),
  memoryNote8('memory_note_8.wav'),
  memoryWrong('memory_wrong.wav'),
  memoryClear('memory_clear.wav'),
  memoryWin('memory_win.wav'),
  memoryLose('memory_lose.wav'),

  // Level Runner (dibuat oleh tools/audio/generate_runner_audio.py)
  runnerJump('runner_jump.wav'),
  runnerSlide('runner_slide.wav'),
  runnerLane('runner_lane.wav'),
  runnerHit('runner_hit.wav'),
  runnerCount('runner_count.wav'),
  runnerClear('runner_clear.wav'),
  runnerWin('runner_win.wav'),
  runnerLose('runner_lose.wav');

  const Sfx(this.file);
  final String file;
}

/// Pemutar SFX berlatensi rendah (AudioPool) dengan tombol mute tersimpan.
/// Pool dibuat malas (saat SFX pertama kali diputar) dan dipakai ulang sesudahnya. Membuat semua pool sekaligus
/// saat aplikasi mulai melahirkan puluhan pemutar media native dan membuat HP kelas bawah macet atau menutup sendiri.
class AudioService {
  AudioService._();

  static final AudioService instance = AudioService._();
  static const _mutedKey = 'audio_muted';
  static const _musicVolumeKey = 'audio_music_volume';
  static const _sfxVolumeKey = 'audio_sfx_volume';

  /// Musik latar Level Fight (berulang).
  static const fightBgm = 'fight_bgm.ogg';

  /// Musik latar Level Runner (berulang mulus; panjang pas kelipatan bar).
  static const runnerBgm = 'runner_bgm.ogg';

  /// Musik latar menu utama dan peta (tenang), dan mode Ancestor (gelap). Berulang mulus.
  static const menuBgm = 'menu_bgm.ogg';
  static const ancestorBgm = 'ancestor_bgm.ogg';

  /// Level yang punya musik latar sendiri; mode Ancestor tidak menimpanya dengan musik Ancestor.
  static const levelsWithOwnMusic = {if (kFightEnabled) 'fight', 'rhythm', 'runner'};

  final ValueNotifier<bool> muted = ValueNotifier(false);

  /// Pengali volume musik latar dan efek suara, 0..1 (tersimpan). Di pengaturan peta.
  final ValueNotifier<double> musicVolume = ValueNotifier(1.0);
  final ValueNotifier<double> sfxVolume = ValueNotifier(1.0);
  final Map<Sfx, Future<Future<void> Function()?>> _starters = {};
  final Map<Sfx, Future<void> Function()> _disposers = {};

  /// Batas pool SFX yang hidup bersamaan. Tiap pool memegang pemutar media native; setelah Remix (sembilan game
  /// berbeda) jumlahnya bisa menumpuk dan membuat HP kelas bawah menutup sendiri. Yang paling lama tak dipakai dilepas.
  static const maxLivePools = 12;
  SharedPreferences? _prefs;

  String? _bgmFile;
  double _bgmVolume = 0.35;
  bool _bgmPaused = false;
  Object? _bgmOwner;

  Future<void> init(SharedPreferences prefs) async {
    _prefs = prefs;
    muted.value = prefs.getBool(_mutedKey) ?? false;
    musicVolume.value = (prefs.getDouble(_musicVolumeKey) ?? 1.0).clamp(0.0, 1.0);
    sfxVolume.value = (prefs.getDouble(_sfxVolumeKey) ?? 1.0).clamp(0.0, 1.0);
    // otomatis menjeda musik saat aplikasi masuk latar belakang
    FlameAudio.bgm.initialize();

    // Hangatkan hanya SFX umum, tanpa menunda mulai aplikasi.
    unawaited(preload(const [Sfx.correct, Sfx.wrong, Sfx.tick, Sfx.stepUp, Sfx.win, Sfx.lose]));
  }

  /// Membuat pool [sfxList] lebih awal agar bunyi pertamanya tidak terlambat.
  Future<void> preload(Iterable<Sfx> sfxList) async {
    for (final sfx in sfxList) {
      await _starterOf(sfx);
    }
  }

  Future<Future<void> Function()?> _starterOf(Sfx sfx) {
    final existing = _starters.remove(sfx);
    if (existing != null) {
      _starters[sfx] = existing; // pindah ke ujung = paling baru dipakai
      return existing;
    }
    final created = _createStarter(sfx);
    _starters[sfx] = created;
    _evictOldPools(keep: sfx);
    return created;
  }

  Future<Future<void> Function()?> _createStarter(Sfx sfx) async {
    try {
      final pool = await FlameAudio.createPool(sfx.file, minPlayers: 1, maxPlayers: 2);
      _disposers[sfx] = () => pool.dispose();
      return () async {
        await pool.start(volume: sfxVolume.value);
      };
    } catch (e) {
      debugPrint('Gagal membuat pool SFX ${sfx.file}: $e');
      return null;
    }
  }

  void _evictOldPools({required Sfx keep}) {
    while (_starters.length > maxLivePools) {
      final oldest = _starters.keys.firstWhere((k) => k != keep);
      _starters.remove(oldest);
      final dispose = _disposers.remove(oldest);
      if (dispose != null) unawaited(_safeStart(dispose));
    }
  }

  Future<void> setMuted(bool value) async {
    muted.value = value;
    await _prefs?.setBool(_mutedKey, value);
    final file = _bgmFile;
    if (value) {
      if (file != null) unawaited(_safeStart(() => FlameAudio.bgm.pause()));
    } else if (file != null && !_bgmPaused) {
      unawaited(_safeStart(() => FlameAudio.bgm.play(file, volume: _bgmGain)));
    }
  }

  /// Volume akhir musik: volume lagu (per level) dikali pengaturan pemain.
  double get _bgmGain => (_bgmVolume * musicVolume.value).clamp(0.0, 1.0);

  /// Mengatur volume musik latar (0..1); berlaku langsung pada lagu yang sedang diputar.
  Future<void> setMusicVolume(double value) async {
    musicVolume.value = value.clamp(0.0, 1.0);
    await _prefs?.setDouble(_musicVolumeKey, musicVolume.value);
    if (_bgmFile != null && !muted.value) {
      unawaited(_safeStart(() => FlameAudio.bgm.audioPlayer.setVolume(_bgmGain)));
    }
  }

  /// Mengatur volume efek suara (0..1); berlaku pada efek berikutnya.
  Future<void> setSfxVolume(double value) async {
    sfxVolume.value = value.clamp(0.0, 1.0);
    await _prefs?.setDouble(_sfxVolumeKey, sfxVolume.value);
  }

  /// Memutar musik latar berulang. [owner] dipakai agar level lama yang dibuang tidak
  /// menghentikan musik milik level baru (mis. saat main ulang).
  Future<void> playBgm(String file, {double volume = 0.35, Object? owner}) async {
    _bgmFile = file;
    _bgmVolume = volume;
    _bgmPaused = false;
    _bgmOwner = owner;
    if (muted.value) return;
    await _safeStart(() => FlameAudio.bgm.play(file, volume: _bgmGain));
  }

  /// Memutar musik latar tanpa pemilik bila belum diputar (menu, peta, dan Ancestor berpindah-pindah layar tanpa
  /// memulai ulang lagu). Hanya [stopBgm] tanpa pemilik yang menghentikannya. Tidak aktif di tes (belum init).
  void ensureBgm(String file, {double volume = 0.35}) {
    if (_prefs == null) return;
    if (_bgmFile == file && !_bgmPaused) return;
    unawaited(playBgm(file, volume: volume));
  }

  /// Menghentikan hanya musik milik sebuah game (berpemilik). Musik menu/peta/Ancestor (tanpa pemilik) dibiarkan,
  /// sehingga layar yang baru dibuka tidak dibisukan oleh layar lama yang baru dibuang.
  void stopGameBgm() {
    final owner = _bgmOwner;
    if (owner != null) stopBgm(owner: owner);
  }

  void pauseBgm({Object? owner}) {
    if (_bgmFile == null || (owner != null && !identical(owner, _bgmOwner))) return;
    _bgmPaused = true;
    unawaited(_safeStart(() => FlameAudio.bgm.pause()));
  }

  void resumeBgm({Object? owner}) {
    if (_bgmFile == null || (owner != null && !identical(owner, _bgmOwner))) return;
    _bgmPaused = false;
    if (muted.value) return;
    unawaited(_safeStart(() => FlameAudio.bgm.resume()));
  }

  void stopBgm({Object? owner}) {
    if (owner != null && !identical(owner, _bgmOwner)) return;
    _bgmFile = null;
    _bgmOwner = null;
    unawaited(_safeStart(() => FlameAudio.bgm.stop()));
  }

  void play(Sfx sfx) {
    if (muted.value || sfxVolume.value <= 0 || _prefs == null) return; // _prefs null = belum init (mis. di tes)
    unawaited(_safeStart(() async {
      final start = await _starterOf(sfx);
      await start?.call();
    }));
  }

  Future<void> _safeStart(Future<void> Function() start) async {
    try {
      await start();
    } catch (e) {
      debugPrint('SFX gagal diputar: $e');
    }
  }
}
