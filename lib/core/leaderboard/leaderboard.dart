import 'dart:math' as math;

/// Satu baris papan peringkat.
class LeaderboardEntry {
  const LeaderboardEntry({required this.rank, required this.name, required this.score, this.isMe = false});

  /// Urutan mulai 1.
  final int rank;
  final String name;

  /// Jumlah level Ancestor yang sudah dilewati.
  final int score;
  final bool isMe;
}

/// Papan peringkat Ancestor satu jalur (satu minigame, atau Remix). Sementara berisi pemain tiruan (dummy) yang
/// dibuat deterministik dari id jalur, ditambah data pemain sendiri. Nanti bisa diganti data server tanpa mengubah UI.
class Leaderboard {
  Leaderboard._(this.entries, this.me);

  /// Jumlah pemain tiruan per papan.
  static const int dummyCount = 500;
  static const int pageSize = 10;
  static const String myName = 'KAMU';

  /// Semua pemain (termasuk diri sendiri) urut dari peringkat 1.
  final List<LeaderboardEntry> entries;

  /// Baris diri sendiri.
  final LeaderboardEntry me;

  List<LeaderboardEntry> get top3 => entries.take(3).toList();

  int get pageCount => (entries.length / pageSize).ceil();

  /// Isi halaman [index] (mulai 0), maksimal [pageSize] baris. Indeks di luar rentang dijepit.
  List<LeaderboardEntry> page(int index) {
    final i = index.clamp(0, pageCount - 1).toInt();
    return entries.sublist(i * pageSize, math.min(entries.length, (i + 1) * pageSize));
  }

  /// Papan tiruan untuk jalur [trackId]. [myScore] = level Ancestor yang sudah dilewati pemain (0 = belum pernah).
  /// Pemain dengan skor sama dengan dummy ditempatkan setelahnya; skor 0 selalu di urutan paling bawah.
  factory Leaderboard.dummy(String trackId, {required int myScore}) {
    final dummies = _generate(trackId);
    final score = math.max(0, myScore);
    final ahead = dummies.where((d) => d.score >= score).length;
    final rows = <LeaderboardEntry>[];
    LeaderboardEntry? me;
    var rank = 1;
    for (var i = 0; i <= dummies.length; i++) {
      if (i == ahead) {
        me = LeaderboardEntry(rank: rank++, name: myName, score: score, isMe: true);
        rows.add(me);
      }
      if (i < dummies.length) {
        final d = dummies[i];
        rows.add(LeaderboardEntry(rank: rank++, name: d.name, score: d.score));
      }
    }
    return Leaderboard._(List.unmodifiable(rows), me!);
  }

  static const _first = [
    'KO', 'RA', 'MI', 'TA', 'NO', 'SA', 'BE', 'LU', 'DI', 'FA', 'GO', 'HA', 'JI', 'KE', 'MO', 'NA', 'PO', 'RI', 'SU', 'YU',
    'ZE', 'AR', 'BO', 'CA', 'DE', 'EL',
  ];
  static const _second = ['KAN', 'RUS', 'MAR', 'TEN', 'LIX', 'DOR', 'VAN', 'NIK', 'ZAR', 'POL', 'BIT', 'GAN', 'SEN', 'TOR'];
  static const _tail = ['', '', '', 'X', 'YT', 'PRO', '99', '07', 'GG'];

  /// Stabil di semua platform (String.hashCode tidak dijamin sama antar-eksekusi).
  static int _seed(String s) {
    var h = 17;
    for (final c in s.codeUnits) {
      h = (h * 31 + c) & 0x7fffffff;
    }
    return h;
  }

  static List<({String name, int score})> _generate(String trackId) {
    final seed = _seed(trackId);
    final rng = math.Random(seed);
    final top = 70 + seed % 50; // skor juara 1 antar jalur sedikit berbeda
    final used = <String>{myName};
    final out = <({String name, int score})>[];
    var prev = 1 << 30;
    for (var r = 1; r <= dummyCount; r++) {
      var score = (top * math.pow(r, -0.55)).round() + rng.nextInt(2);
      score = math.max(1, math.min(score, prev));
      prev = score;
      var name = '${_first[rng.nextInt(_first.length)]}${_second[rng.nextInt(_second.length)]}'
          '${_tail[rng.nextInt(_tail.length)]}';
      if (!used.add(name)) {
        name = 'P$r${_first[rng.nextInt(_first.length)]}';
        used.add(name);
      }
      out.add((name: name, score: score));
    }
    return out;
  }
}
