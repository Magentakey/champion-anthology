import 'package:champion_anthology/levels/runner/runner_swipe.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  SwipeDetector make() => SwipeDetector(threshold: 24);

  test('arah geser: kiri, kanan, atas, bawah', () {
    final cases = <Offset, RunnerSwipe>{
      const Offset(-30, 2): RunnerSwipe.left,
      const Offset(30, -3): RunnerSwipe.right,
      const Offset(4, -40): RunnerSwipe.up,
      const Offset(-5, 40): RunnerSwipe.down,
    };
    cases.forEach((delta, expected) {
      final d = make();
      d.down(1, const Offset(100, 100));
      expect(d.move(1, const Offset(100, 100) + delta), expected, reason: '$delta');
    });
  });

  test('geser di bawah ambang diabaikan, tepat di ambang dihitung', () {
    final d = make();
    d.down(1, const Offset(100, 100));
    expect(d.move(1, const Offset(110, 100)), isNull);
    expect(d.move(1, const Offset(100, 85)), isNull);
    expect(d.move(1, const Offset(123, 100)), isNull); // 23 < 24
    expect(d.move(1, const Offset(124, 100)), RunnerSwipe.right); // tepat 24
  });

  test('satu gestur menghasilkan satu arah saja; jari lanjut bergeser tidak memicu lagi', () {
    final d = make();
    d.down(1, const Offset(100, 100));
    expect(d.move(1, const Offset(60, 100)), RunnerSwipe.left);
    expect(d.move(1, const Offset(20, 100)), isNull);
    expect(d.move(1, const Offset(100, 200)), isNull);
    d.end(1);
    d.down(1, const Offset(100, 100));
    expect(d.move(1, const Offset(100, 60)), RunnerSwipe.up);
  });

  test('geser diagonal ditentukan sumbu yang lebih besar, sama besar dihitung mendatar', () {
    final a = make()..down(1, Offset.zero);
    expect(a.move(1, const Offset(20, -30)), RunnerSwipe.up);
    final b = make()..down(1, Offset.zero);
    expect(b.move(1, const Offset(-30, 20)), RunnerSwipe.left);
    final c = make()..down(1, Offset.zero);
    expect(c.move(1, const Offset(25, 25)), RunnerSwipe.right);
  });

  test('hanya pointer pertama yang dilacak', () {
    final d = make();
    d.down(1, const Offset(100, 100));
    d.down(2, const Offset(300, 300));
    expect(d.activePointer, 1);
    expect(d.move(2, const Offset(300, 200)), isNull);
    d.end(2); // pointer lain tidak mengakhiri gestur pointer pertama
    expect(d.activePointer, 1);
    expect(d.move(1, const Offset(100, 140)), RunnerSwipe.down);
  });

  test('gerak tanpa sentuh atau setelah jari diangkat diabaikan', () {
    final d = make();
    expect(d.move(1, const Offset(500, 500)), isNull);
    d.down(1, const Offset(0, 0));
    d.end(1);
    expect(d.activePointer, isNull);
    expect(d.move(1, const Offset(100, 0)), isNull);
  });

  test('setelah selesai, gestur baru memakai titik awal yang baru', () {
    final d = make();
    d.down(1, const Offset(0, 0));
    expect(d.move(1, const Offset(0, 30)), RunnerSwipe.down);
    d.end(1);
    d.down(2, const Offset(200, 200));
    expect(d.move(2, const Offset(210, 200)), isNull);
    expect(d.move(2, const Offset(170, 200)), RunnerSwipe.left);
  });
}
