import 'dart:math';

import '../../core/level/remix_mode.dart';
import 'runner_config.dart';

/// Tuntutan sebuah jalur pada satu baris: bebas, harus melompat, harus merunduk, atau tertutup (tidak bisa dilewati).
enum RunnerNeed { none, jump, slide, blocked }

/// Satu baris rintangan. [lanes] adalah jalur yang terkena; jalur lain bebas. [beatsMs] berisi waktu (ms sejak lari
/// dimulai) saat rintangan melewati garis pemain: satu waktu, atau dua untuk Peti beruntun.
class RunnerRow {
  const RunnerRow({
    required this.index,
    required this.kind,
    required this.lanes,
    required this.laneCount,
    required this.beatsMs,
  });

  final int index;
  final RunnerKind kind;
  final List<int> lanes;
  final int laneCount;
  final List<int> beatsMs;

  int get firstMs => beatsMs.first;
  int get lastMs => beatsMs.last;

  /// Baris penuh: semua jalur terkena dan harus dilompati atau dirunduki.
  bool get isFull => kind == RunnerKind.fenceAll || kind == RunnerKind.barAll;

  /// Peti beruntun: dua ketukan berurutan di jalur yang sama.
  bool get isChain => kind == RunnerKind.crateChain;

  /// Tuntutan jalur [lane] pada baris ini.
  RunnerNeed need(int lane) {
    if (!lanes.contains(lane)) return RunnerNeed.none;
    switch (kind) {
      case RunnerKind.fenceOne:
      case RunnerKind.fenceAll:
        return RunnerNeed.jump;
      case RunnerKind.barOne:
      case RunnerKind.barAll:
        return RunnerNeed.slide;
      case RunnerKind.crateOne:
      case RunnerKind.crateTwo:
      case RunnerKind.crateChain:
        return RunnerNeed.blocked;
    }
  }

  /// Jalur yang bisa dilewati (bebas, atau dengan lompat atau merunduk).
  List<int> get passableLanes => [
        for (var lane = 0; lane < laneCount; lane++)
          if (need(lane) != RunnerNeed.blocked) lane,
      ];

  /// Tanda pola baris (jenis dan jalur) untuk aturan "tidak tiga pola sama berturut-turut".
  String get signature => '${kind.name}:${lanes.join(',')}';
}

/// Satu ketukan rintangan yang melewati garis pemain.
class RunnerBeat {
  const RunnerBeat({required this.row, required this.beat, required this.timeMs});

  /// Indeks baris dan indeks ketukan dalam baris itu.
  final int row;
  final int beat;
  final int timeMs;
}

/// Lintasan satu step: baris-baris rintangan dengan waktunya. Dibuat dengan [Random] yang disuntikkan, sehingga
/// tiap percobaan berbeda tetapi selalu memenuhi aturan keadilan (lihat [violations]).
class RunnerTrack {
  RunnerTrack(this.step, this.rows)
      : beats = [
          for (final row in rows)
            for (var b = 0; b < row.beatsMs.length; b++) RunnerBeat(row: row.index, beat: b, timeMs: row.beatsMs[b]),
        ]..sort((a, b) => a.timeMs.compareTo(b.timeMs));

  final int step;
  final List<RunnerRow> rows;

  /// Semua ketukan rintangan, urut waktu.
  final List<RunnerBeat> beats;

  int get laneCount => runnerLanesOf(step);

  /// Waktu (ms) garis finis dilewati: ketukan terakhir + [RunnerTuning.finishLeadMs].
  int get finishMs => (rows.isEmpty ? RunnerTuning.startDelayMs : rows.last.lastMs) + RunnerTuning.finishLeadMs;

  /// Kecepatan tampilan (satuan per detik) pada waktu [ms]: naik linear dari awal ke akhir lintasan.
  double speedAt(int ms) {
    final t = _fraction(ms);
    final v0 = runnerSpeedStartOf(step);
    final v1 = runnerSpeedEndOf(step);
    return v0 + (v1 - v0) * t;
  }

  /// Jarak tempuh (satuan) sampai waktu [ms] untuk kecepatan di atas.
  double distanceAt(int ms) {
    final seconds = ms.clamp(0, finishMs).toInt() / 1000;
    final total = finishMs / 1000;
    final v0 = runnerSpeedStartOf(step);
    final v1 = runnerSpeedEndOf(step);
    return v0 * seconds + (v1 - v0) * seconds * seconds / (2 * total);
  }

  double _fraction(int ms) => (ms / finishMs).clamp(0.0, 1.0).toDouble();

  /// Membuat lintasan baru untuk [step] memakai [random].
  factory RunnerTrack.generate(int step, Random random) {
    final s = step.clamp(1, runnerLanes.length).toInt();
    final lanes = runnerLanesOf(s);
    final count = runnerRowsOf(s);
    final minGap = runnerMinGapMsOf(s);
    final maxShift = runnerMaxShiftOf(s);
    final weights = runnerWeightsOf(s);

    final rows = <RunnerRow>[];
    var prevPassable = [for (var i = 0; i < lanes; i++) i];

    for (var i = 0; i < count; i++) {
      RunnerRow? chosen;
      for (var attempt = 0; attempt < 80 && chosen == null; attempt++) {
        final kind = _drawKind(weights, random);
        final candidate = _build(i, kind, _drawLanes(kind, lanes, random), lanes);
        if (_acceptable(candidate, rows, prevPassable, maxShift)) chosen = candidate;
      }
      chosen ??= _fallback(i, lanes, rows, prevPassable, maxShift, random);

      final previous = rows.isEmpty ? null : rows.last;
      final timed = _withTiming(chosen, previous, minGap, random);
      rows.add(timed);
      prevPassable = timed.passableLanes;
    }
    return RunnerTrack(s, rows);
  }

  static RunnerKind _drawKind(List<int> weights, Random random) {
    var total = 0;
    for (final w in weights) {
      total += w;
    }
    var roll = random.nextInt(total);
    for (var i = 0; i < weights.length; i++) {
      if (roll < weights[i]) return RunnerKind.values[i];
      roll -= weights[i];
    }
    return RunnerKind.values.first;
  }

  /// Jalur yang terkena untuk [kind]: semua (baris penuh), dua bersebelahan, atau satu jalur acak.
  static List<int> _drawLanes(RunnerKind kind, int lanes, Random random) {
    if (RemixMode.active) return _drawRemixLanes(kind, lanes, random);
    switch (kind) {
      case RunnerKind.fenceAll:
      case RunnerKind.barAll:
        return [for (var i = 0; i < lanes; i++) i];
      case RunnerKind.crateTwo:
        final first = random.nextInt(lanes - 1);
        return [first, first + 1];
      case RunnerKind.fenceOne:
      case RunnerKind.crateOne:
      case RunnerKind.barOne:
      case RunnerKind.crateChain:
        return [random.nextInt(lanes)];
    }
  }

  /// Remix: baris jauh lebih rapat. Jenis "satu jalur" menutup beberapa jalur bersebelahan (lihat konstanta
  /// `runnerRemix*` di konfigurasi) sehingga hanya tersisa satu atau dua celah.
  static List<int> _drawRemixLanes(RunnerKind kind, int lanes, Random random) {
    final int width;
    switch (kind) {
      case RunnerKind.fenceAll:
      case RunnerKind.barAll:
        width = lanes;
      case RunnerKind.fenceOne:
      case RunnerKind.barOne:
        width = lanes - runnerRemixFreePerFenceBar;
      case RunnerKind.crateOne:
        width = lanes - runnerRemixFreePerCrate;
      case RunnerKind.crateTwo:
        width = lanes - runnerRemixFreePerCrateTwo;
      case RunnerKind.crateChain:
        width = runnerRemixChainWidth;
    }
    final first = random.nextInt(lanes - width + 1);
    return [for (var i = 0; i < width; i++) first + i];
  }

  static RunnerRow _build(int index, RunnerKind kind, List<int> lanes, int laneCount) =>
      RunnerRow(index: index, kind: kind, lanes: lanes, laneCount: laneCount, beatsMs: const [0]);

  /// Aturan baris: ada jalur yang bisa dilewati, dapat dicapai dari baris sebelumnya, dan bukan pola yang sama tiga kali.
  static bool _acceptable(RunnerRow row, List<RunnerRow> before, List<int> prevPassable, int maxShift) {
    final passable = row.passableLanes;
    if (passable.isEmpty) return false;
    if (!_reachable(prevPassable, passable, maxShift)) return false;
    if (before.length >= 2 &&
        before[before.length - 1].signature == row.signature &&
        before[before.length - 2].signature == row.signature) {
      return false;
    }
    return true;
  }

  static bool _reachable(List<int> from, List<int> to, int maxShift) {
    for (final a in from) {
      for (final b in to) {
        if ((a - b).abs() <= maxShift) return true;
      }
    }
    return false;
  }

  /// Bila undian berulang gagal: Pagar satu jalur (semua jalur bisa dilewati), jalur dicoba berurutan acak.
  static RunnerRow _fallback(
    int index,
    int lanes,
    List<RunnerRow> before,
    List<int> prevPassable,
    int maxShift,
    Random random,
  ) {
    if (RemixMode.active) {
      // Pagar lebar: semua jalur tetap bisa dilewati (lompat), jadi selalu sah dan terjangkau.
      return _build(index, RunnerKind.fenceOne, _drawRemixLanes(RunnerKind.fenceOne, lanes, random), lanes);
    }
    final order = [for (var i = 0; i < lanes; i++) i]..shuffle(random);
    for (final lane in order) {
      final candidate = _build(index, RunnerKind.fenceOne, [lane], lanes);
      if (_acceptable(candidate, before, prevPassable, maxShift)) return candidate;
    }
    return _build(index, RunnerKind.fenceOne, [order.first], lanes);
  }

  static RunnerRow _withTiming(RunnerRow row, RunnerRow? previous, int minGap, Random random) {
    var start = RunnerTuning.startDelayMs;
    if (previous != null) {
      var gap = minGap + random.nextInt(RunnerTuning.jitterSteps) * RunnerTuning.jitterUnitMs;
      if (previous.isFull && row.isFull && previous.kind != row.kind) {
        gap = max(gap, minGap + RunnerTuning.fullRowExtraGapMs);
      }
      start = previous.lastMs + gap;
    }
    return RunnerRow(
      index: row.index,
      kind: row.kind,
      lanes: row.lanes,
      laneCount: row.laneCount,
      beatsMs: row.isChain ? [start, start + RunnerTuning.chainGapMs] : [start],
    );
  }

  /// Daftar pelanggaran aturan keadilan pada lintasan ini (kosong = sah). Dipakai tes untuk ratusan seed.
  static List<String> violations(RunnerTrack track) {
    final problems = <String>[];
    final step = track.step;
    final minGap = runnerMinGapMsOf(step);
    final maxShift = runnerMaxShiftOf(step);
    final weights = runnerWeightsOf(step);
    final rows = track.rows;

    if (rows.length != runnerRowsOf(step)) problems.add('jumlah baris ${rows.length}');
    if (rows.isNotEmpty && rows.first.firstMs < RunnerTuning.startDelayMs) problems.add('baris pertama terlalu awal');

    for (var i = 0; i < rows.length; i++) {
      final row = rows[i];
      if (row.index != i) problems.add('indeks baris $i');
      if (row.laneCount != runnerLanesOf(step)) problems.add('jumlah jalur baris $i');
      for (final lane in row.lanes) {
        if (lane < 0 || lane >= row.laneCount) problems.add('jalur di luar kisi pada baris $i');
      }
      if (weights[row.kind.index] == 0) problems.add('jenis ${row.kind.name} tidak boleh muncul di step $step (baris $i)');
      if (row.passableLanes.isEmpty) problems.add('baris $i tertutup semua jalur');
      if (row.isChain) {
        if (row.beatsMs.length != 2 || row.beatsMs[1] - row.beatsMs[0] != RunnerTuning.chainGapMs) {
          problems.add('jarak Peti beruntun baris $i');
        }
      } else if (row.beatsMs.length != 1) {
        problems.add('jumlah ketukan baris $i');
      }
      if (i == 0) continue;

      final previous = rows[i - 1];
      final gap = row.firstMs - previous.lastMs;
      if (gap < minGap) problems.add('jarak $gap ms antar baris ${i - 1} dan $i kurang dari $minGap');
      if (previous.isFull && row.isFull && previous.kind != row.kind && gap < minGap + RunnerTuning.fullRowExtraGapMs) {
        problems.add('dua baris penuh berbeda jenis terlalu rapat pada baris $i');
      }
      if (!_reachable(previous.passableLanes, row.passableLanes, maxShift)) {
        problems.add('jalur baris $i tidak terjangkau dari baris ${i - 1}');
      }
      if (i >= 2 && rows[i - 2].signature == row.signature && previous.signature == row.signature) {
        problems.add('tiga pola sama berturut-turut berakhir di baris $i');
      }
    }
    return problems;
  }
}
