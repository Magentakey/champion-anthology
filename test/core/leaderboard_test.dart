import 'package:champion_anthology/core/leaderboard/leaderboard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Leaderboard.dummy', () {
    test('memuat 500 pemain tiruan ditambah diri sendiri, urut dan peringkatnya berurutan', () {
      final b = Leaderboard.dummy('runner', myScore: 10);
      expect(b.entries.length, Leaderboard.dummyCount + 1);
      for (var i = 0; i < b.entries.length; i++) {
        expect(b.entries[i].rank, i + 1);
        if (i > 0) expect(b.entries[i].score, lessThanOrEqualTo(b.entries[i - 1].score));
      }
      expect(b.entries.map((e) => e.name).toSet().length, b.entries.length, reason: 'nama unik');
    });

    test('deterministik per jalur dan berbeda antar jalur', () {
      final a1 = Leaderboard.dummy('runner', myScore: 0).top3.map((e) => e.name).toList();
      final a2 = Leaderboard.dummy('runner', myScore: 0).top3.map((e) => e.name).toList();
      final b = Leaderboard.dummy('genius', myScore: 0).top3.map((e) => e.name).toList();
      expect(a1, a2);
      expect(a1, isNot(b));
    });

    test('belum pernah main (skor 0) = peringkat terakhir', () {
      final b = Leaderboard.dummy('maze', myScore: 0);
      expect(b.me.isMe, isTrue);
      expect(b.me.rank, Leaderboard.dummyCount + 1);
      expect(b.entries.last.isMe, isTrue);
      expect(b.me.score, 0);
    });

    test('skor di atas semua pemain tiruan = peringkat 1 dan masuk tiga teratas', () {
      final b = Leaderboard.dummy('runner', myScore: 1000);
      expect(b.me.rank, 1);
      expect(b.top3.first.isMe, isTrue);
    });

    test('skor sama dengan pemain tiruan ditempatkan setelahnya', () {
      final base = Leaderboard.dummy('runner', myScore: 0);
      final tied = base.entries[99].score; // skor pemain peringkat 100
      final b = Leaderboard.dummy('runner', myScore: tied);
      final sameBefore = b.entries.takeWhile((e) => !e.isMe).where((e) => e.score == tied).length;
      expect(sameBefore, greaterThan(0));
      expect(b.entries.skipWhile((e) => !e.isMe).skip(1).every((e) => e.score <= tied), isTrue);
    });

    test('skor negatif dianggap 0', () {
      expect(Leaderboard.dummy('runner', myScore: -3).me.score, 0);
    });
  });

  group('Halaman', () {
    test('10 per halaman mulai dari peringkat 1; halaman terakhir berisi sisanya', () {
      final b = Leaderboard.dummy('runner', myScore: 5);
      expect(b.pageCount, 51); // 501 pemain
      expect(b.page(0).map((e) => e.rank), [for (var i = 1; i <= 10; i++) i]);
      expect(b.page(1).first.rank, 11);
      expect(b.page(50).length, 1);
      expect(b.page(50).single.rank, 501);
    });

    test('indeks halaman di luar rentang dijepit', () {
      final b = Leaderboard.dummy('runner', myScore: 5);
      expect(b.page(-4).first.rank, 1);
      expect(b.page(999).single.rank, 501);
    });
  });
}
