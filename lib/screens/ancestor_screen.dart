import 'dart:async';
import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../app/strings.dart';
import '../core/ads/ad_service.dart';
import '../core/audio/audio_service.dart';
import '../core/level/ancestor_mode.dart';
import '../core/level/level_definition.dart';
import '../core/level/level_game.dart';
import '../core/level/level_session.dart';
import '../core/level/remix_draw.dart';
import '../core/level/remix_mode.dart';
import '../core/level/star_calculator.dart';
import '../core/save/progress_repository.dart';
import '../levels/level_registry.dart';
import '../shared/widgets/counter_popup.dart';
import '../shared/widgets/level_overlays.dart';
import '../shared/widgets/pixel_ui.dart';
import 'remix_screen.dart';

/// Membuat game untuk satu level Ancestor. Bawaan: `level.createGame`. Tes memakai game tiruan.
typedef AncestorGameBuilder = LevelGame Function(LevelDefinition level, LevelSession session);

enum _Phase { playing, passed, failed }

/// Mode Ancestor (tanpa batas) untuk satu jalur: salah satu minigame lawan, atau Remix (`final`, tiap level satu
/// minigame acak dengan tuning Remix). Level naik terus; tiap level berisi satu step acak antara 2 dan 3 (jalur Remix
/// memakai tuning Remix). Tanpa nyawa: gagal berarti mengulang level yang sama, dan hanya level tertinggi yang
/// disimpan (`ancestorLevelProvider`).
///
/// Iklan tiruan: interstitial muncul di jeda alami (layar hasil) setelah [AdScheduler.intervalSeconds] detik bermain,
/// dan iklan berhadiah bisa dipakai melewati level setelah gagal [skipAfterFails] kali di level yang sama.
class AncestorScreen extends ConsumerStatefulWidget {
  const AncestorScreen({
    super.key,
    required this.trackId,
    this.random,
    this.gameBuilder,
    this.passMs = 1400,
  });

  /// Id lawan yang jadi jalur, atau `final` untuk jalur Remix.
  final String trackId;

  /// Pengacak step dan lawan Remix; tes memberi seed tetap.
  final math.Random? random;
  final AncestorGameBuilder? gameBuilder;

  /// Lama layar "Level lulus" sebelum level berikutnya mulai (ms).
  final int passMs;

  /// Banyak gagal beruntun di level yang sama sebelum tombol "Lewati (iklan)" muncul.
  static const skipAfterFails = 2;

  /// Lama pop up "Level n" tampil (detik).
  static const counterSeconds = 5;

  /// Step yang mungkin muncul di jalur satu game (step 1 tidak dipakai).
  static const steps = [2, 3];

  @override
  ConsumerState<AncestorScreen> createState() => _AncestorScreenState();
}

class _AncestorScreenState extends ConsumerState<AncestorScreen> {
  late final math.Random _rng = widget.random ?? math.Random();
  late int _level;
  int _step = 2;
  int _fails = 0;
  int _runId = 0;
  _Phase _phase = _Phase.playing;
  LevelDefinition? _active;
  LevelSession? _session;
  LevelGame? _game;
  bool _handled = false;
  Timer? _timer;
  Timer? _tick;
  bool _systemUiChanged = false;

  bool get _isRemixTrack => levelById(widget.trackId)?.isRemix ?? false;

  @override
  void initState() {
    super.initState();
    _level = ref.read(ancestorLevelProvider.notifier).levelOf(widget.trackId);
    AncestorMode.active = true;
    if (!_exists) return;
    _startLevel(newDraw: true);
    // Hitung detik bermain untuk jadwal interstitial (hanya saat benar-benar bermain, bukan saat jeda atau hasil).
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _phase != _Phase.playing) return;
      if (_session?.isPlaying ?? false) ref.read(adSchedulerProvider).addSeconds(1);
    });
  }

  bool get _exists {
    final level = levelById(widget.trackId);
    return level != null && (level.createGame != null || level.isRemix);
  }

  // ---------------- alur ----------------
  void _draw() {
    _step = AncestorScreen.steps[_rng.nextInt(AncestorScreen.steps.length)];
    if (_isRemixTrack) {
      // Undian berbobot: lawan yang jarang dimainkan di Remix lebih sering keluar; tidak pernah dua kali berturut-turut.
      final next = RemixDraw.pick(RemixScreen.participants(), ref.read(remixPlaysProvider), _rng, avoidId: _active?.id);
      _active = next;
      // Ditunda ke microtask: initState tidak boleh mengubah provider saat widget tree sedang dibangun.
      final plays = ref.read(remixPlaysProvider.notifier);
      final playedId = next.id;
      unawaited(Future<void>.microtask(() => plays.increment(playedId)));
    } else {
      _active = levelById(widget.trackId);
    }
  }

  void _startLevel({required bool newDraw}) {
    if (newDraw) _draw();
    final level = _active!;
    RemixMode.active = _isRemixTrack;
    AncestorMode.active = true;
    final step = _isRemixTrack ? remixStepFor(level.id, StarCalculator.totalSteps) : _step;
    final session = LevelSession(startStep: step, finalStep: step)..addListener(_onSessionChanged);
    _session = session;
    _game = widget.gameBuilder != null ? widget.gameBuilder!(level, session) : level.createGame!(session);
    _handled = false;
    _phase = _Phase.playing;
    _runId++;
    _applyMusic(level);
    _applyOrientation();
  }

  /// Level yang punya musik sendiri (Fight, Rhythm, Runner) memakai musiknya; lainnya memakai musik Ancestor,
  /// yang tidak dimulai ulang tiap level.
  void _applyMusic(LevelDefinition level) {
    if (AudioService.levelsWithOwnMusic.contains(level.id)) {
      AudioService.instance.stopBgm();
    } else {
      AudioService.instance.ensureBgm(AudioService.ancestorBgm);
    }
  }

  /// Fight memakai layar landscape; lainnya potret.
  void _applyOrientation() {
    final orientations = _game?.orientations;
    if (orientations != null) {
      _systemUiChanged = true;
      SystemChrome.setPreferredOrientations(orientations);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else if (_systemUiChanged) {
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: SystemUiOverlay.values);
    }
  }

  void _onSessionChanged() {
    final session = _session;
    if (session == null || !session.isFinished || _handled) return;
    _handled = true;
    _game?.pauseEngine();
    unawaited(_finishLevel(session.stepsWon >= 1));
  }

  Future<void> _finishLevel(bool won) async {
    // Jeda alami: iklan interstitial bila sudah 3 menit waktu bermain sejak iklan terakhir.
    final scheduler = ref.read(adSchedulerProvider);
    if (scheduler.due) {
      scheduler.markShown();
      await ref.read(adServiceProvider).showInterstitial(context);
      if (!mounted) return;
    }
    if (won) {
      _advance();
      setState(() => _phase = _Phase.passed);
      _timer?.cancel();
      _timer = Timer(Duration(milliseconds: widget.passMs), _nextLevel);
    } else {
      _fails++;
      setState(() => _phase = _Phase.failed);
    }
  }

  /// Level lulus (menang atau dilewati lewat iklan): naik satu level dan simpan.
  void _advance() {
    _level++;
    _fails = 0;
    unawaited(ref.read(ancestorLevelProvider.notifier).submitLevel(widget.trackId, _level));
  }

  void _nextLevel() {
    if (!mounted) return;
    final oldGame = _game;
    final oldSession = _session;
    oldSession?.removeListener(_onSessionChanged);
    setState(() => _startLevel(newDraw: true));
    _release(oldGame, oldSession);
  }

  /// Ulangi level yang sama (step dan lawan tetap).
  void _retry() {
    _timer?.cancel();
    final oldGame = _game;
    final oldSession = _session;
    oldSession?.removeListener(_onSessionChanged);
    setState(() => _startLevel(newDraw: false));
    _release(oldGame, oldSession);
  }

  /// Iklan berhadiah: ditonton sampai habis = level dilewati. Dilewati di tengah = tanpa hadiah.
  Future<void> _skipWithAd() async {
    final rewarded = await ref.read(adServiceProvider).showRewarded(context);
    if (!mounted || !rewarded) return;
    ref.read(adSchedulerProvider).markShown();
    _advance();
    _nextLevel();
  }

  void _release(LevelGame? game, LevelSession? session) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      game?.disposeAssets();
      session?.dispose();
    });
  }

  void _pause() {
    final session = _session;
    if (_phase != _Phase.playing || session == null || !session.isPlaying) return;
    _game?.pauseEngine();
    session.pause();
  }

  void _resume() {
    _session?.resume();
    _game?.resumeEngine();
  }

  void _exit() => context.go('/levels');

  @override
  void dispose() {
    _timer?.cancel();
    _tick?.cancel();
    AncestorMode.active = false;
    RemixMode.active = false;
    AudioService.instance.stopGameBgm(); // musik Ancestor (tanpa pemilik) diganti musik peta oleh layar berikutnya
    if (_systemUiChanged) {
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: SystemUiOverlay.values);
    }
    _session?.removeListener(_onSessionChanged);
    _game?.disposeAssets();
    // Layar berikutnya (peta) bisa dipakai ulang oleh go_router tanpa initState baru, jadi musik peta dinyalakan di sini.
    AudioService.instance.ensureBgm(AudioService.menuBgm);
    _session?.dispose();
    super.dispose();
  }

  // ---------------- tampilan ----------------
  @override
  Widget build(BuildContext context) {
    final game = _game;
    final session = _session;
    if (game == null || session == null) {
      final u = PixelUi.overlayUnit(context);
      return Scaffold(
        backgroundColor: PixelUi.night,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(AppText.levelUnavailable, style: PixelUi.text(u)),
              SizedBox(height: 12 * u),
              PixelButton(label: AppText.backButton, onPressed: _exit, secondary: true, unit: u),
            ],
          ),
        ),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _pause();
      },
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: GameWidget(
                key: ValueKey(_runId),
                game: game,
                loadingBuilder: (_) => const Center(child: CircularProgressIndicator(color: PixelUi.cream)),
              ),
            ),
            Positioned.fill(child: game.buildHud(context)),
            Positioned.fill(
              child: SafeArea(
                child: Align(
                  alignment: game.pauseButtonAlignment,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 4, 8, 4),
                    child: ListenableBuilder(
                      listenable: session,
                      builder: (context, _) => session.isPlaying && _phase == _Phase.playing
                          ? PixelPauseButton(label: AppText.paused, onPressed: _pause)
                          : const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
            ),
            if (_phase == _Phase.playing)
              Positioned.fill(
                child: CounterPopup(
                  key: ValueKey('ancestor_counter_popup_${_runId}_$_level'),
                  textKey: const ValueKey('ancestor_counter'),
                  text: AppText.ancestorLevel(_level),
                  seconds: AncestorScreen.counterSeconds,
                ),
              ),
            Positioned.fill(child: _overlay(game, session)),
          ],
        ),
      ),
    );
  }

  Widget _overlay(LevelGame game, LevelSession session) {
    switch (_phase) {
      case _Phase.passed:
        // _level sudah naik; yang ditampilkan adalah level yang baru saja lulus.
        return AncestorEndOverlay(level: _level - 1, passed: true, onRetry: _retry, onExit: _exit);
      case _Phase.failed:
        return AncestorEndOverlay(
          level: _level,
          passed: false,
          onRetry: _retry,
          onExit: _exit,
          onSkipAd: _fails >= AncestorScreen.skipAfterFails ? _skipWithAd : null,
        );
      case _Phase.playing:
        return ListenableBuilder(
          listenable: session,
          builder: (context, _) => session.state == SessionState.paused
              ? PauseOverlay(
                  onResume: _resume,
                  onRestart: _retry,
                  onExit: _exit,
                  extra: game.buildPauseExtras(context),
                )
              : const SizedBox.shrink(),
        );
    }
  }
}
