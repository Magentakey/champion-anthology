import 'dart:math';

import '../../core/level/level_session.dart';
import 'runner_config.dart';
import 'runner_track.dart';

/// Tahap satu step: banner, hitung mundur, lari, hitung mundur lanjut setelah jeda, hasil, dan jeda antar step.
enum RunnerPhase { idle, intro, countdown, running, resume, result, gap, done }

/// Hasil satu masukan gerakan: diabaikan atau diterima (termasuk disimpan di penyangga).
enum RunnerInput { ignored, accepted }

/// Gerakan vertikal pemain: tidak ada, melompat, atau merunduk.
enum RunnerAction { none, jump, slide }

/// Keterangan satu tabrakan.
class RunnerHit {
  const RunnerHit({required this.row, required this.beat, required this.lane, required this.livesLeft});

  final int row;
  final int beat;
  final int lane;

  /// Nyawa tersisa setelah tabrakan ini. Bila 0, step langsung gagal.
  final int livesLeft;
}

/// Mesin tahap Level 9 yang murni Dart (tanpa Flame, mudah dites): lintasan, gerakan, tabrakan, nyawa, dan pelaporan
/// ke [LevelSession]. [LevelSession.winStep] atau [LevelSession.loseStep] dipanggil tepat sekali per step.
///
/// Waktu simulasi maju dengan langkah tetap [RunnerTuning.fixedStepMs], sehingga hasil tidak bergantung pada laju
/// frame. Rintangan didefinisikan menurut waktu (ms), bukan jarak: waktu reaksi pemain tetap walau kecepatan naik.
/// Aturan inti: tabrakan = nyawa -1 dan kebal sebentar; nyawa habis = step gagal; melewati garis finis dengan
/// nyawa tersisa = step menang. Nyawa dipulihkan penuh di awal tiap step.
class RunnerRun {
  RunnerRun(this.session, {Random? random, RunnerTrack Function(int step, Random random)? trackFor})
      : _random = random ?? Random(),
        _trackFor = trackFor ?? RunnerTrack.generate;

  final LevelSession session;
  final Random _random;
  final RunnerTrack Function(int step, Random random) _trackFor;

  int _step = 1;
  int _lane = 0;
  int _lives = 0;
  int _timeMs = 0;
  double _accMs = 0;
  double _phaseMs = 0;
  int _cursor = 0;
  RunnerTrack? _track;
  RunnerPhase _phase = RunnerPhase.idle;
  RunnerAction _action = RunnerAction.none;
  int _actionStartMs = 0;
  int _actionEndMs = 0;
  RunnerAction _pending = RunnerAction.none;
  int _invulnerableUntilMs = -1;
  bool _gestureThisFrame = false;
  bool _passed = false;
  int _dodges = 0;

  /// Dipanggil saat tahap berganti (dari, ke).
  void Function(RunnerPhase from, RunnerPhase to)? onPhase;

  /// Dipanggil saat pemain pindah jalur (jalur baru) dan saat lompat atau merunduk dimulai.
  void Function(int lane)? onLane;
  void Function(RunnerAction action)? onAction;

  /// Dipanggil tiap tabrakan (nyawa sudah dikurangi), sebelum kebal atau hasil step.
  void Function(RunnerHit hit)? onHit;

  /// Dipanggil tiap ketukan rintangan yang dilewati tanpa luka ([need] = tuntutan jalur pemain pada ketukan itu).
  void Function(RunnerBeat beat, RunnerNeed need)? onDodge;

  /// Dipanggil saat hasil step sudah pasti (menang atau gagal), sebelum jeda hasil.
  void Function(bool passed)? onStepResult;

  /// Dipanggil tepat sebelum sesi dilapori; kalimat layar hasil harus siap di sini.
  void Function(bool won)? onBeforeCommit;

  int get step => _step;

  /// Jalur pemain (0 = paling kiri) dan jumlah jalur step ini.
  int get lane => _lane;
  int get lanes => runnerLanesOf(_step);
  int get lives => _lives;
  int get maxLives => runnerLivesOf(_step);
  RunnerPhase get phase => _phase;

  /// Lintasan step ini (null sebelum step dimulai).
  RunnerTrack? get track => _track;

  /// Waktu lari (ms) sejak hitung mundur selesai; berhenti saat jeda dan saat hasil.
  int get timeMs => _timeMs;

  /// Kemajuan menuju garis finis (0..1).
  double get progress {
    final t = _track;
    if (t == null) return 0;
    return (_timeMs / t.finishMs).clamp(0.0, 1.0).toDouble();
  }

  /// Jarak tempuh (satuan jarak) dan kecepatan sekarang, untuk menggulirkan lintasan.
  double get distance => _track?.distanceAt(_timeMs) ?? 0;
  double get speed => _track?.speedAt(_timeMs) ?? 0;

  RunnerAction get action => _action;
  bool get isJumping => _action == RunnerAction.jump;
  bool get isSliding => _action == RunnerAction.slide;

  /// Kemajuan gerakan lompat atau merunduk yang sedang berjalan (0..1); 0 bila tidak ada.
  double get actionProgress {
    if (_action == RunnerAction.none) return 0;
    final total = _actionEndMs - _actionStartMs;
    return ((_timeMs - _actionStartMs) / total).clamp(0.0, 1.0).toDouble();
  }

  /// Kebal setelah tabrakan.
  bool get invulnerable => _timeMs < _invulnerableUntilMs;

  /// Sisa masa kebal (ms); 0 bila tidak kebal.
  int get invulnerableLeftMs => max(0, _invulnerableUntilMs - _timeMs);

  /// Jumlah ketukan rintangan yang dilewati tanpa luka pada step ini.
  int get dodges => _dodges;

  /// Tabrakan pada step ini.
  int get hits => maxLives - _lives;

  /// Angka hitung mundur yang tampil (3, 2, 1); 0 di luar hitung mundur.
  int get countdownNumber {
    if (_phase != RunnerPhase.countdown && _phase != RunnerPhase.resume) return 0;
    final n = RunnerTuning.countdownSteps - _phaseMs ~/ RunnerTuning.countdownStepMs;
    return n.clamp(1, RunnerTuning.countdownSteps).toInt();
  }

  /// Hasil step yang sedang atau baru selesai (menang bila true).
  bool get passed => _passed;

  /// Masukan hanya diterima saat lari dan saat sesi berjalan.
  bool get acceptsInput => _phase == RunnerPhase.running && session.isPlaying;

  /// Memulai step [step] (1..3): membuat lintasan baru, mengisi nyawa penuh, lalu menampilkan banner.
  void beginStep(int step) {
    _step = step.clamp(1, runnerLanes.length).toInt();
    _track = _trackFor(_step, _random);
    _lane = lanes ~/ 2;
    _lives = runnerLivesOf(_step);
    _timeMs = 0;
    _accMs = 0;
    _phaseMs = 0;
    _cursor = 0;
    _action = RunnerAction.none;
    _pending = RunnerAction.none;
    _invulnerableUntilMs = -1;
    _passed = false;
    _dodges = 0;
    _setPhase(RunnerPhase.intro);
  }

  /// Dipanggil setelah jeda berakhir: lari dilanjutkan lewat hitung mundur 3-2-1 (waktu simulasi tetap beku selama
  /// itu, jadi pemain tidak bisa tertabrak). Tahap lain tidak berubah.
  void resumeFromPause() {
    if (_phase != RunnerPhase.running) return;
    _phaseMs = 0;
    _accMs = 0;
    _setPhase(RunnerPhase.resume);
  }

  /// Pindah satu jalur ke kiri atau ke kanan; ditolak di tepi.
  RunnerInput moveLeft() => _move(-1);
  RunnerInput moveRight() => _move(1);

  /// Melompat (melewati Pagar) atau merunduk (melewati Palang).
  RunnerInput jump() => _act(RunnerAction.jump);
  RunnerInput slide() => _act(RunnerAction.slide);

  RunnerInput _move(int delta) {
    if (!acceptsInput || _gestureThisFrame) return RunnerInput.ignored;
    final next = _lane + delta;
    if (next < 0 || next >= lanes) return RunnerInput.ignored;
    _gestureThisFrame = true;
    _lane = next;
    onLane?.call(next);
    return RunnerInput.accepted;
  }

  RunnerInput _act(RunnerAction wanted) {
    if (!acceptsInput || _gestureThisFrame) return RunnerInput.ignored;
    if (_action != RunnerAction.none) {
      // Gerakan sebelumnya masih berjalan: simpan di penyangga bila hampir selesai, selain itu tolak.
      if (_actionEndMs - _timeMs <= RunnerTuning.bufferMs) {
        _gestureThisFrame = true;
        _pending = wanted;
        return RunnerInput.accepted;
      }
      return RunnerInput.ignored;
    }
    _gestureThisFrame = true;
    _startAction(wanted);
    return RunnerInput.accepted;
  }

  void _startAction(RunnerAction a) {
    _action = a;
    _actionStartMs = _timeMs;
    _actionEndMs = _timeMs + (a == RunnerAction.jump ? RunnerTuning.jumpMs : RunnerTuning.slideMs);
    onAction?.call(a);
  }

  /// Memajukan permainan sebesar [dt] detik. Tidak berbuat apa-apa saat sesi dijeda atau selesai.
  void update(double dt) {
    _gestureThisFrame = false;
    if (!session.isPlaying) return;
    // Lonjakan frame (mis. setelah jeda) dibatasi agar pemain tidak "loncat" melewati rintangan.
    final ms = min(dt * 1000, 100.0);
    switch (_phase) {
      case RunnerPhase.idle:
      case RunnerPhase.done:
        return;
      case RunnerPhase.intro:
        _phaseMs += ms;
        if (_phaseMs >= RunnerTuning.introMs) {
          _phaseMs = 0;
          _setPhase(RunnerPhase.countdown);
        }
      case RunnerPhase.countdown:
        _phaseMs += ms;
        if (_phaseMs >= RunnerTuning.countdownSteps * RunnerTuning.countdownStepMs) {
          _phaseMs = 0;
          _accMs = 0;
          _setPhase(RunnerPhase.running);
        }
      case RunnerPhase.resume:
        _phaseMs += ms;
        if (_phaseMs >= RunnerTuning.countdownSteps * RunnerTuning.countdownStepMs) {
          _phaseMs = 0;
          _accMs = 0;
          _setPhase(RunnerPhase.running);
        }
      case RunnerPhase.running:
        _accMs += ms;
        while (_accMs >= RunnerTuning.fixedStepMs && _phase == RunnerPhase.running) {
          _accMs -= RunnerTuning.fixedStepMs;
          _tick();
        }
      case RunnerPhase.result:
        _phaseMs += ms;
        if (_phaseMs >= RunnerTuning.resultMs) _commit();
      case RunnerPhase.gap:
        _phaseMs += ms;
        if (_phaseMs >= RunnerTuning.stepGapMs) beginStep(session.step);
    }
  }

  void _tick() {
    final track = _track!;
    _timeMs += RunnerTuning.fixedStepMs;

    if (_action != RunnerAction.none && _timeMs >= _actionEndMs) {
      _action = RunnerAction.none;
      if (_pending != RunnerAction.none) {
        final next = _pending;
        _pending = RunnerAction.none;
        _startAction(next);
      }
    }

    while (_cursor < track.beats.length && track.beats[_cursor].timeMs <= _timeMs) {
      _resolve(track, track.beats[_cursor]);
      _cursor++;
      if (_lives <= 0) {
        _finish(false);
        return;
      }
    }

    if (_timeMs >= track.finishMs) _finish(true);
  }

  /// Menilai satu ketukan rintangan terhadap jalur dan gerakan pemain saat itu.
  void _resolve(RunnerTrack track, RunnerBeat beat) {
    final row = track.rows[beat.row];
    final need = row.need(_lane);
    final safe = switch (need) {
      RunnerNeed.none => true,
      RunnerNeed.jump => _action == RunnerAction.jump,
      RunnerNeed.slide => _action == RunnerAction.slide,
      RunnerNeed.blocked => false,
    };
    if (safe || invulnerable) {
      _dodges++;
      onDodge?.call(beat, need);
      return;
    }
    _lives--;
    _invulnerableUntilMs = _timeMs + RunnerTuning.invulnerableMs;
    onHit?.call(RunnerHit(row: beat.row, beat: beat.beat, lane: _lane, livesLeft: _lives));
  }

  void _finish(bool passed) {
    _passed = passed;
    _phaseMs = 0;
    _setPhase(RunnerPhase.result);
    onStepResult?.call(passed);
  }

  /// Lapor ke sesi tepat sekali: tahap keluar dari [RunnerPhase.result] sebelum sesi diubah.
  void _commit() {
    final won = _passed;
    _phaseMs = 0;
    _setPhase(RunnerPhase.gap);
    onBeforeCommit?.call(won);
    if (won) {
      session.winStep();
    } else {
      session.loseStep();
    }
    if (!session.isPlaying) _setPhase(RunnerPhase.done);
  }

  void _setPhase(RunnerPhase to) {
    final from = _phase;
    _phase = to;
    onPhase?.call(from, to);
  }
}
