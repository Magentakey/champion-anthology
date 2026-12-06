import 'dart:async';
import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/input.dart' show KeyboardEvents;
import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:flutter/material.dart' show BuildContext, KeyEventResult, Widget;
import 'package:flutter/services.dart' show HapticFeedback, KeyDownEvent, KeyEvent, LogicalKeyboardKey;

import '../../core/audio/audio_service.dart';
import '../../core/level/boss_sprite.dart';
import '../../core/level/cover_background.dart';
import '../../core/level/level_game.dart';
import '../../core/level/level_session.dart';
import '../../core/level/star_calculator.dart';
import 'runner_config.dart';
import 'runner_dialog.dart';
import 'runner_hud.dart';
import 'runner_run.dart';
import 'runner_stage.dart';
import 'runner_swipe.dart';
import 'runner_track.dart';

LevelGame createRunnerGame(LevelSession session) => RunnerGame(session);

/// Level 9: Dash the Sprinter. Lari otomatis tampak atas di 3/4/5 jalur. Geser kiri/kanan pindah jalur, geser atas
/// melompat (Pagar), geser bawah merunduk (Palang); Peti hanya bisa dihindari lewat pindah jalur. Tabrakan =
/// nyawa -1 dan kebal sebentar; nyawa habis = step gagal; sampai garis finis = step menang. Murni keterampilan:
/// tanpa kesulitan dinamis. Lintasan diacak baru tiap percobaan lewat [Random] yang bisa disuntikkan.
class RunnerGame extends LevelGame with KeyboardEvents {
  RunnerGame(
    super.session, {
    Random? random,
    RunnerTrack Function(int step, Random random)? trackFor,
    Random? visualRandom,
  })  : run = RunnerRun(session, random: random, trackFor: trackFor),
        _visual = visualRandom ?? Random(),
        displayStep = ValueNotifier(session.step),
        lives = ValueNotifier(runnerLivesOf(session.step)) {
    run
      ..onPhase = _onPhase
      ..onLane = _onLane
      ..onAction = _onAction
      ..onHit = _onHit
      ..onDodge = _onDodge
      ..onStepResult = _onStepResult
      ..onBeforeCommit = _onBeforeCommit;
  }

  /// Mesin tahap (murni Dart).
  final RunnerRun run;

  /// Pengacak khusus tampilan (pemilihan kalimat); tidak memengaruhi permainan.
  final Random _visual;

  // State yang dibaca HUD Flutter.
  final ValueNotifier<String?> bossSay = ValueNotifier(null);
  final ValueNotifier<RunnerPhase> phase = ValueNotifier(RunnerPhase.idle);
  final ValueNotifier<bool> showBanner = ValueNotifier(false);
  final ValueNotifier<String?> countText = ValueNotifier(null);
  final ValueNotifier<String?> resultText = ValueNotifier(null);
  final ValueNotifier<double> progress = ValueNotifier(0);

  /// Nomor step di bilah atas, banner, jumlah nyawa, dan label. Berganti saat banner baru muncul.
  final ValueNotifier<int> displayStep;

  /// Nyawa tersisa.
  final ValueNotifier<int> lives;

  late final CoverBackground _background;
  late final BossSprite _boss;
  late final RunnerStage _stage;
  bool _ready = false;

  int _sayToken = 0;
  int _goToken = 0;
  int _lastCount = 0;
  int _streak = 0;
  String? _lastLine;
  String? _resultLine;

  @override
  List<String> get assetPaths => const [
        'runner/boss_idle.png',
        'runner/boss_shock.png',
        'runner/boss_laugh.png',
        'runner/boss_defeat.png',
        'runner/stage.png',
        'runner/track_tile.png',
        'runner/player_run.png',
        'runner/player_jump.png',
        'runner/player_slide.png',
        'runner/player_hit.png',
        'runner/obstacle_fence.png',
        'runner/obstacle_crate.png',
        'runner/obstacle_bar.png',
        'runner/finish.png',
      ];

  @override
  Color backgroundColor() => const Color(0xFF1C1A30);

  @override
  String get stepLabel => 'Ronde';

  @override
  Widget buildHud(BuildContext context) => RunnerHud(game: this);

  @override
  String? resultMessage() => _resultLine;

  @override
  Future<void> onLoad() async {
    await loadAssets();
    Image img(String file) => levelImages.fromCache('runner/$file.png');
    Sprite spriteOf(String file) => Sprite(img(file));
    _background = CoverBackground(img('stage'), alignY: 1.0);
    _boss = BossSprite(
      sprites: {
        BossExpression.idle: spriteOf('boss_idle'),
        BossExpression.shock: spriteOf('boss_shock'),
        BossExpression.laugh: spriteOf('boss_laugh'),
        BossExpression.defeat: spriteOf('boss_defeat'),
      },
    );
    _stage = RunnerStage(
      run: run,
      images: {
        'tile': img('track_tile'),
        'player_run': img('player_run'),
        'player_jump': img('player_jump'),
        'player_slide': img('player_slide'),
        'player_hit': img('player_hit'),
        'fence': img('obstacle_fence'),
        'crate': img('obstacle_crate'),
        'bar': img('obstacle_bar'),
        'finish': img('finish'),
      },
    );
    await addAll([_background, _stage, _boss]);
    _ready = true;
    _layout(size);
    startStep(session.step);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (_ready) _layout(size);
  }

  void _layout(Vector2 s) {
    _background.size = s;
    _stage.size = s;
    _stage.position = Vector2.zero();
    final side = min(s.x * 0.5, s.y * RunnerLayout.bossHeight);
    _boss.size = Vector2.all(side);
    _boss.position = Vector2(s.x * RunnerLayout.bossCenterX, s.y * RunnerLayout.bossCenterY);
  }

  @override
  void disposeAssets() {
    AudioService.instance.stopBgm(owner: this);
    super.disposeAssets();
  }

  // ---------------- alur step ----------------
  @override
  void startStep(int step) => run.beginStep(step);

  void _onPhase(RunnerPhase from, RunnerPhase to) {
    phase.value = to;
    switch (to) {
      case RunnerPhase.intro:
        displayStep.value = run.step;
        lives.value = run.lives;
        progress.value = 0;
        countText.value = null;
        resultText.value = null;
        showBanner.value = true;
        _streak = 0;
        _lastCount = 0;
        if (_ready) {
          _stage.reset();
          _boss.setExpression(BossExpression.idle);
        }
        _say(RunnerDialog.stepIntro[run.step - 1], seconds: 2.4);
      case RunnerPhase.countdown:
        showBanner.value = false;
      case RunnerPhase.running:
        countText.value = null;
        if (from == RunnerPhase.countdown) {
          unawaited(AudioService.instance.playBgm(AudioService.runnerBgm, volume: 0.5, owner: this));
          _showGo();
        } else if (from == RunnerPhase.resume) {
          AudioService.instance.resumeBgm(owner: this);
        }
      case RunnerPhase.result:
        countText.value = null;
        AudioService.instance.stopBgm(owner: this);
      case RunnerPhase.idle:
      case RunnerPhase.resume:
      case RunnerPhase.gap:
      case RunnerPhase.done:
        break;
    }
  }

  /// Menampilkan "LARI!" sebentar saat lari dimulai.
  void _showGo() {
    final token = ++_goToken;
    countText.value = RunnerDialog.go;
    if (!_ready) return;
    add(TimerComponent(
      period: 0.6,
      removeOnFinish: true,
      onTick: () {
        if (token == _goToken && countText.value == RunnerDialog.go) countText.value = null;
      },
    ));
  }

  /// Getar ringan; kegagalan (mis. di emulator atau saat tes) diabaikan.
  void _haptic(Future<void> Function() feedback) {
    unawaited(feedback().catchError((Object _) {}));
  }

  void _onLane(int lane) {
    AudioService.instance.play(Sfx.runnerLane);
  }

  void _onAction(RunnerAction action) {
    AudioService.instance.play(action == RunnerAction.jump ? Sfx.runnerJump : Sfx.runnerSlide);
  }

  void _onHit(RunnerHit hit) {
    lives.value = hit.livesLeft;
    _streak = 0;
    AudioService.instance.play(Sfx.runnerHit);
    _haptic(HapticFeedback.lightImpact);
    if (_ready) {
      _stage.startFlash();
      _stage.smashed.add(RunnerStage.beatKey(hit.row, hit.beat));
    }
    if (hit.livesLeft > 0) {
      _react(BossExpression.laugh, hit.livesLeft == 1 ? RunnerDialog.lastLifeReact : RunnerDialog.hitReact);
    }
  }

  /// Ketukan yang dilewati. Hanya rintangan yang benar-benar dihindari dalam jalur pemain yang dihitung beruntun.
  void _onDodge(RunnerBeat beat, RunnerNeed need) {
    if (need == RunnerNeed.none) return;
    _streak++;
    if (_streak % 5 == 0) {
      _react(BossExpression.shock, RunnerDialog.dodgeReact);
    }
  }

  void _react(BossExpression expression, List<String> lines) {
    if (_ready) {
      _boss.setExpression(expression, revertAfter: RunnerTuning.reactionMs / 1000);
    }
    _say(_pick(lines), seconds: 1.6);
  }

  void _onStepResult(bool passed) {
    resultText.value = passed ? RunnerDialog.passed : RunnerDialog.failed;
    final index = run.step - 1;
    final last = run.step >= StarCalculator.totalSteps;
    if (passed) {
      AudioService.instance.play(last ? Sfx.runnerWin : Sfx.runnerClear);
      _haptic(HapticFeedback.mediumImpact);
      if (_ready) {
        _boss.flinch();
        _boss.setExpression(BossExpression.shock, revertAfter: RunnerTuning.reactionMs / 1000);
      }
      _say(_pick(run.hits == 0 ? RunnerDialog.cleanReact : RunnerDialog.win[index]), seconds: 1.8);
    } else {
      AudioService.instance.play(Sfx.runnerLose);
      if (_ready) {
        _boss.laugh();
        _boss.setExpression(BossExpression.laugh, revertAfter: RunnerTuning.reactionMs / 1000);
      }
      _say(_pick(RunnerDialog.lose[index]), seconds: 1.8);
    }
  }

  /// Kalimat layar hasil harus siap SEBELUM sesi berubah, karena layar hasil membacanya saat sesi selesai.
  void _onBeforeCommit(bool won) {
    if (!won) {
      _resultLine = _pick(RunnerDialog.resultByStars[session.stepsWon]);
      return;
    }
    if (run.step >= StarCalculator.totalSteps) {
      _resultLine = _pick(RunnerDialog.resultByStars[StarCalculator.totalSteps]);
      if (_ready) _boss.setExpression(BossExpression.defeat);
    }
  }

  void _say(String line, {double seconds = 2.2}) {
    final token = ++_sayToken;
    bossSay.value = line;
    if (!_ready) return;
    add(TimerComponent(
      period: seconds,
      removeOnFinish: true,
      onTick: () {
        if (token == _sayToken) bossSay.value = null;
      },
    ));
  }

  String _pick(List<String> lines) {
    if (lines.length == 1) return lines.first;
    String line;
    do {
      line = lines[_visual.nextInt(lines.length)];
    } while (line == _lastLine);
    _lastLine = line;
    return line;
  }

  // ---------------- input ----------------
  /// Satu geseran di lintasan: diteruskan ke mesin tahap sebagai pindah jalur, lompat, atau merunduk.
  RunnerInput swipe(RunnerSwipe direction) {
    switch (direction) {
      case RunnerSwipe.left:
        return run.moveLeft();
      case RunnerSwipe.right:
        return run.moveRight();
      case RunnerSwipe.up:
        return run.jump();
      case RunnerSwipe.down:
        return run.slide();
    }
  }

  /// Papan ketik untuk uji di emulator: panah atau WASD.
  @override
  KeyEventResult onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft || key == LogicalKeyboardKey.keyA) {
      swipe(RunnerSwipe.left);
    } else if (key == LogicalKeyboardKey.arrowRight || key == LogicalKeyboardKey.keyD) {
      swipe(RunnerSwipe.right);
    } else if (key == LogicalKeyboardKey.arrowUp || key == LogicalKeyboardKey.keyW) {
      swipe(RunnerSwipe.up);
    } else if (key == LogicalKeyboardKey.arrowDown || key == LogicalKeyboardKey.keyS) {
      swipe(RunnerSwipe.down);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  // ---------------- jeda ----------------
  /// Jeda membekukan simulasi dan musik bersama.
  @override
  void pauseEngine() {
    AudioService.instance.pauseBgm(owner: this);
    super.pauseEngine();
  }

  /// Lanjut dengan hitung mundur 3-2-1; musik menyusul saat hitungan selesai.
  @override
  void resumeEngine() {
    super.resumeEngine();
    run.resumeFromPause();
  }

  // ---------------- siklus frame ----------------
  @override
  void update(double dt) {
    super.update(dt);
    if (!_ready) return;
    run.update(dt);
    progress.value = run.progress;

    final n = run.countdownNumber;
    if (n != _lastCount) {
      _lastCount = n;
      if (n > 0) {
        countText.value = '$n';
        AudioService.instance.play(Sfx.runnerCount);
      } else if (countText.value != null && countText.value != RunnerDialog.go) {
        countText.value = null;
      }
    }
  }
}
