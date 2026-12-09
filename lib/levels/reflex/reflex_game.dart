import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:flutter/material.dart' show BuildContext, Widget;

import '../../core/audio/audio_service.dart';
import '../../core/level/boss_sprite.dart';
import '../../core/level/cover_background.dart';
import '../../core/level/level_game.dart';
import '../../core/level/level_session.dart';
import '../../core/level/star_calculator.dart';
import 'reflex_config.dart';
import 'reflex_dialog.dart';
import 'reflex_hud.dart';
import 'reflex_round.dart';

LevelGame createReflexGame(LevelSession session) => ReflexGame(session);

/// Kemajuan step untuk HUD: (target terketuk, target yang dibutuhkan, nyawa, nyawa maksimum).
typedef ReflexProgress = ({int hits, int target, int lives, int maxLives});

/// Level 1: Tika the Tapper - Tap Refleks. Ketuk target sebelum hilang; nyawa habis = kalah.
/// Logika aturan ada di [ReflexRound]; kelas ini mengurus waktu, boss, suara, dan pergantian step.
class ReflexGame extends LevelGame {
  ReflexGame(super.session, {Random? random}) : _rng = random ?? Random();

  final Random _rng;

  // State yang dibaca HUD Flutter.
  /// Bertambah tiap frame berjalan; HUD membangun ulang target dari [round] saat ini berubah.
  final ValueNotifier<int> frame = ValueNotifier(0);
  final ValueNotifier<ReflexProgress> progress = ValueNotifier((hits: 0, target: 0, lives: 0, maxLives: 0));
  final ValueNotifier<bool> bannerVisible = ValueNotifier(true);

  /// Bertambah tiap target lolos atau bom terketuk; memicu getar + kilat di HUD.
  final ValueNotifier<int> wrongCount = ValueNotifier(0);

  /// Kalimat Tika di gelembung ucapan (null = sembunyi).
  final ValueNotifier<String?> bossSay = ValueNotifier(null);

  /// Lama banner step tampil sebelum target pertama dihitung (detik).
  static const double bannerSeconds = 1.0;

  ReflexRound? round;
  double _holdLeft = 0;
  int _sayToken = 0;
  String? _lastLine;
  String? _resultLine;
  bool _ready = false;

  late final CoverBackground _background;
  BossSprite? _boss;

  @override
  List<String> get assetPaths => const [
        'reflex/boss_idle.png',
        'reflex/boss_shock.png',
        'reflex/boss_laugh.png',
        'reflex/boss_defeat.png',
        'ui/bg_night.png',
      ];

  @override
  Color backgroundColor() => const Color(0xFF161228);

  @override
  Widget buildHud(BuildContext context) => ReflexHud(game: this);

  @override
  String? resultMessage() => _resultLine;

  @override
  Future<void> onLoad() async {
    await loadAssets();
    Sprite spriteOf(String file) => Sprite(levelImages.fromCache('reflex/$file.png'));
    _background = CoverBackground(levelImages.fromCache('ui/bg_night.png'));
    _boss = BossSprite(
      sprites: {
        BossExpression.idle: spriteOf('boss_idle'),
        BossExpression.shock: spriteOf('boss_shock'),
        BossExpression.laugh: spriteOf('boss_laugh'),
        BossExpression.defeat: spriteOf('boss_defeat'),
      },
    );
    final boss = _boss!;
    await addAll([_background, boss]);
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
    final side = min(s.x * 0.5, s.y * ReflexLayout.bossHeight);
    _boss?.size = Vector2.all(side);
    _boss?.position = Vector2(s.x * ReflexLayout.bossCenterX, s.y * ReflexLayout.bossCenterY);
  }

  @override
  void startStep(int step) {
    final config = reflexStepConfig(step);
    round = ReflexRound(config, random: _rng);
    _holdLeft = bannerSeconds;
    bannerVisible.value = true;
    _boss?.setExpression(BossExpression.idle);
    _publishProgress();
    _say(ReflexDialog.stepIntro[(step - 1).clamp(0, ReflexDialog.stepIntro.length - 1).toInt()], seconds: 2.4);
    frame.value++;
  }

  void _publishProgress() {
    final r = round;
    if (r == null) return;
    progress.value = (hits: r.hits, target: r.config.hits, lives: r.lives, maxLives: r.config.lives);
  }

  @override
  void update(double dt) {
    super.update(dt);
    final r = round;
    if (r == null || r.finished || !session.isPlaying) return;
    if (_holdLeft > 0) {
      _holdLeft -= dt;
      if (_holdLeft <= 0) bannerVisible.value = false;
      return;
    }
    final events = r.update(dt * 1000);
    for (final e in events) {
      _onEvent(e);
    }
    frame.value++;
    _checkFinished();
  }

  /// Dipanggil HUD saat pemain mengetuk target [id].
  void tap(int id) {
    final r = round;
    if (r == null || _holdLeft > 0 || !session.isPlaying) return;
    final event = r.tap(id);
    if (event == null) return;
    _onEvent(event);
    frame.value++;
    _checkFinished();
  }

  void _onEvent(ReflexEvent e) {
    switch (e.kind) {
      case ReflexEventKind.hit:
        _boss?.flinch();
        _boss?.setExpression(BossExpression.shock, revertAfter: 0.4);
        _say(_pick(ReflexDialog.hit), seconds: 1.0);
        AudioService.instance.play(Sfx.correct);
      case ReflexEventKind.miss:
      case ReflexEventKind.decoyHit:
        _boss?.laugh();
        _boss?.setExpression(BossExpression.laugh, revertAfter: 0.6);
        _say(_pick(e.kind == ReflexEventKind.miss ? ReflexDialog.miss : ReflexDialog.decoy), seconds: 1.2);
        wrongCount.value++;
        AudioService.instance.play(Sfx.wrong);
    }
    _publishProgress();
  }

  void _checkFinished() {
    final r = round;
    if (r == null || !r.finished) return;
    _finishStep(won: r.won);
  }

  void _say(String line, {double seconds = 1.6}) {
    final token = ++_sayToken;
    bossSay.value = line;
    add(TimerComponent(
      period: seconds,
      removeOnFinish: true,
      onTick: () {
        if (token == _sayToken) bossSay.value = null;
      },
    ));
  }

  /// Pilih kalimat acak, hindari mengulang kalimat yang sama berturut-turut.
  String _pick(List<String> lines) {
    if (lines.length == 1) return lines.first;
    String line;
    do {
      line = lines[_rng.nextInt(lines.length)];
    } while (line == _lastLine);
    _lastLine = line;
    return line;
  }

  void _finishStep({required bool won}) {
    round = null;
    _sayToken++;
    bossSay.value = null;

    // Kalimat hasil harus siap SEBELUM session berubah (listener layar membacanya).
    if (!won) {
      _resultLine = _pick(ReflexDialog.resultByStars[session.stepsWon]);
      _boss?.setExpression(BossExpression.laugh);
      AudioService.instance.play(Sfx.lose);
      session.loseStep();
      frame.value++;
      return;
    }
    if (session.step >= StarCalculator.totalSteps || session.step >= session.finalStep) {
      _resultLine = _pick(ReflexDialog.resultByStars[StarCalculator.totalSteps]);
      _boss?.setExpression(BossExpression.defeat);
    }
    session.winStep();
    AudioService.instance.play(session.isPlaying ? Sfx.stepUp : Sfx.win);
    if (session.isPlaying) {
      bannerVisible.value = true;
      add(TimerComponent(
        period: 1.2,
        removeOnFinish: true,
        onTick: () => startStep(session.step),
      ));
    }
    frame.value++;
  }
}
