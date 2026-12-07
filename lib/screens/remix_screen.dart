import 'dart:async';
import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../app/strings.dart';
import '../core/audio/audio_service.dart';
import '../core/level/level_definition.dart';
import '../core/level/level_game.dart';
import '../core/level/level_session.dart';
import '../core/level/remix_mode.dart';
import '../core/level/star_calculator.dart';
import '../core/save/progress_repository.dart';
import '../levels/level_registry.dart';
import '../shared/widgets/level_overlays.dart';
import '../shared/widgets/pixel_ui.dart';

/// Membuat game untuk satu remix. Bawaan: `level.createGame`. Tes memakai game tiruan.
typedef RemixGameBuilder = LevelGame Function(LevelDefinition level, LevelSession session);

enum _RemixPhase { playing, between, done }

/// Layar lawan terakhir (Grandmaster): semua minigame lawan reguler dimainkan satu per satu dalam urutan acak,
/// masing-masing singkat dan di tingkat Step 3. Lulus = menang Step 3 versi remix. Gagal tetap lanjut ke remix
/// berikutnya. Bintang bonus = tiap kelipatan tiga remix yang lulus ([RemixScore]).
class RemixScreen extends ConsumerStatefulWidget {
  const RemixScreen({
    super.key,
    this.random,
    this.gameBuilder,
    this.betweenMs = 1400,
    this.devSkipToResult = false, // DEV-UNLOCK
  });

  /// DEV-UNLOCK: langsung tampilkan hasil Remix 9/9 (3 bintang) tanpa bermain dan tanpa menyimpan bintang.
  final bool devSkipToResult;

  /// Pengacak urutan remix; tes memberi seed tetap.
  final math.Random? random;
  final RemixGameBuilder? gameBuilder;

  /// Lama jeda hasil antar-remix (ms).
  final int betweenMs;

  /// Lama pop up "Remix n/9" tampil.
  static const counterSeconds = 5;

  /// Lawan yang masuk remix: semua lawan reguler yang permainannya sudah ada.
  static List<LevelDefinition> participants() =>
      [for (final l in levelRegistry) if (!l.isFinal && l.createGame != null) l];

  @override
  ConsumerState<RemixScreen> createState() => _RemixScreenState();
}

class _RemixScreenState extends ConsumerState<RemixScreen> {
  late final math.Random _rng = widget.random ?? math.Random();
  List<LevelDefinition> _order = const [];
  final List<bool> _results = [];
  int _index = 0;
  int _runId = 0;
  _RemixPhase _phase = _RemixPhase.playing;
  LevelSession? _session;
  LevelGame? _game;
  bool _roundHandled = false;
  Timer? _timer;
  bool _systemUiChanged = false;

  int get _total => _order.length;
  int get _clears => _results.where((r) => r).length;

  @override
  void initState() {
    super.initState();
    if (widget.devSkipToResult) {
      // DEV-UNLOCK: tanpa game; hasil palsu 9/9.
      _order = RemixScreen.participants();
      _results
        ..clear()
        ..addAll(List.filled(_order.length, true));
      _phase = _RemixPhase.done;
      return;
    }
    _startRun();
  }

  // ---------------- alur ----------------
  void _startRun() {
    _timer?.cancel();
    _order = RemixScreen.participants()..shuffle(_rng);
    _results.clear();
    _index = 0;
    _phase = _RemixPhase.playing;
    _startRemix();
  }

  void _startRemix() {
    final level = _order[_index];
    RemixMode.active = true;
    final step = remixStepFor(level.id, StarCalculator.totalSteps);
    final session = LevelSession(startStep: step, finalStep: step)..addListener(_onSessionChanged);
    _session = session;
    _game = widget.gameBuilder != null ? widget.gameBuilder!(level, session) : level.createGame!(session);
    _roundHandled = false;
    _runId++;
    _applyOrientation();
  }

  /// Fight memakai layar landscape; lainnya potret. Dipasang ulang tiap remix.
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
    if (session == null || !session.isFinished || _roundHandled) return;
    _roundHandled = true;
    _game?.pauseEngine();
    _results.add(session.stepsWon >= 1);
    final last = _index + 1 >= _total;
    if (last) {
      _finishRun();
    } else {
      setState(() => _phase = _RemixPhase.between);
      _timer?.cancel();
      _timer = Timer(Duration(milliseconds: widget.betweenMs), _nextRemix);
    }
  }

  void _nextRemix() {
    if (!mounted) return;
    final oldGame = _game;
    final oldSession = _session;
    oldSession?.removeListener(_onSessionChanged);
    setState(() {
      _index++;
      _phase = _RemixPhase.playing;
      _startRemix();
    });
    _release(oldGame, oldSession);
  }

  /// Mode Remix sengaja tetap menyala sampai layar ditutup: game terakhir masih tampil di balik hasil dan HUD-nya
  /// membaca angka tuning yang sama.
  void _finishRun() {
    ref.read(progressProvider.notifier).submitStars('final', RemixScore.starsFor(_clears));
    setState(() => _phase = _RemixPhase.done);
  }

  void _restart() {
    final oldGame = _game;
    final oldSession = _session;
    oldSession?.removeListener(_onSessionChanged);
    AudioService.instance.stopBgm(); // musik game sebelumnya (mis. Runner/Fight) tidak boleh tersisa
    setState(_startRun);
    _release(oldGame, oldSession);
  }

  void _release(LevelGame? game, LevelSession? session) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      game?.disposeAssets();
      session?.dispose();
    });
  }

  void _pause() {
    final session = _session;
    if (_phase != _RemixPhase.playing || session == null || !session.isPlaying) return;
    _game?.pauseEngine();
    session.pause();
  }

  void _resume() {
    _session?.resume();
    _game?.resumeEngine();
  }

  void _exit() => context.go('/levels');

  void _openEnding() => context.go('/ending');

  @override
  void dispose() {
    _timer?.cancel();
    RemixMode.active = false;
    AudioService.instance.stopBgm();
    if (_systemUiChanged) {
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: SystemUiOverlay.values);
    }
    _session?.removeListener(_onSessionChanged);
    _game?.disposeAssets();
    _session?.dispose();
    super.dispose();
  }

  // ---------------- tampilan ----------------
  @override
  Widget build(BuildContext context) {
    final game = _game;
    final session = _session;
    if (widget.devSkipToResult) return _devResult(); // DEV-UNLOCK
    if (game == null || session == null || _order.isEmpty) {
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
                      builder: (context, _) => session.isPlaying && _phase == _RemixPhase.playing
                          ? PixelPauseButton(label: AppText.paused, onPressed: _pause)
                          : const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
            ),
            if (_phase == _RemixPhase.playing) _counter(context),
            Positioned.fill(child: _overlay(game, session)),
          ],
        ),
      ),
    );
  }

  /// DEV-UNLOCK: hasil Remix 9/9 tanpa bermain.
  Widget _devResult() {
    final stars = RemixScore.starsFor(_clears);
    return Scaffold(
      backgroundColor: PixelUi.night,
      body: RemixResultOverlay(
        stars: stars,
        clears: _clears,
        total: _total,
        results: List.unmodifiable(_results),
        message: AppText.remixLines[stars.clamp(0, AppText.remixLines.length - 1).toInt()],
        onRestart: _exit,
        onExit: _exit,
        onEnding: _openEnding,
      ),
    );
  }

  /// Pop up kecil "Remix n/9" di tengah atas layar; hilang sendiri setelah [counterSeconds] detik agar tidak menghalangi.
  Widget _counter(BuildContext context) => Positioned.fill(
        child: _RemixCounterPopup(
          key: ValueKey('remix_counter_popup_$_index'),
          text: AppText.remixTitle(_index + 1, _total),
          seconds: RemixScreen.counterSeconds,
        ),
      );

  Widget _overlay(LevelGame game, LevelSession session) {
    switch (_phase) {
      case _RemixPhase.between:
        return RemixBetweenOverlay(
          index: _index + 1,
          total: _total,
          passed: _results.isNotEmpty && _results.last,
          results: List.unmodifiable(_results),
          nextName: _index + 1 < _total ? _order[_index + 1].bossTitle : null,
        );
      case _RemixPhase.done:
        final stars = RemixScore.starsFor(_clears);
        return RemixResultOverlay(
          stars: stars,
          clears: _clears,
          total: _total,
          results: List.unmodifiable(_results),
          message: AppText.remixLines[stars.clamp(0, AppText.remixLines.length - 1).toInt()],
          onRestart: _restart,
          onExit: _exit,
          onEnding: stars >= RemixScore.maxStars ? _openEnding : null,
        );
      case _RemixPhase.playing:
        return ListenableBuilder(
          listenable: session,
          builder: (context, _) => session.state == SessionState.paused
              ? PauseOverlay(
                  onResume: _resume,
                  onRestart: _restart,
                  onExit: _exit,
                  extra: game.buildPauseExtras(context),
                )
              : const SizedBox.shrink(),
        );
    }
  }
}

/// Pop up penghitung Remix: tampil [seconds] detik lalu hilang (tidak menangkap sentuhan).
class _RemixCounterPopup extends StatefulWidget {
  const _RemixCounterPopup({super.key, required this.text, required this.seconds});

  final String text;
  final int seconds;

  @override
  State<_RemixCounterPopup> createState() => _RemixCounterPopupState();
}

class _RemixCounterPopupState extends State<_RemixCounterPopup> {
  Timer? _timer;
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    _timer = Timer(Duration(seconds: widget.seconds), () {
      if (mounted) setState(() => _visible = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();
    final u = PixelUi.overlayUnit(context);
    return IgnorePointer(
      child: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: EdgeInsets.only(top: 4 * u),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 4 * u, vertical: 2 * u),
              color: const Color(0x99181228),
              child: Text(
                widget.text,
                key: const ValueKey('remix_counter'),
                style: PixelUi.text(u, color: PixelUi.gold),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
