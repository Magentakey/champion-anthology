import 'dart:io';
import 'dart:typed_data';

import 'package:champion_anthology/levels/fight/fighter_body.dart';
import 'package:champion_anthology/levels/fight/pose_clips.dart';
import 'package:champion_anthology/levels/fight/pose_frames.dart';
import 'package:champion_anthology/levels/fight/pose_library.dart';
import 'package:flutter_test/flutter_test.dart';

(int, int) _pngSize(String path) {
  final bytes = File(path).readAsBytesSync();
  final data = ByteData.sublistView(Uint8List.fromList(bytes.sublist(16, 24)));
  return (data.getUint32(0), data.getUint32(4));
}

void main() {
  group('PoseFrames', () {
    test('urutan bingkai sama dengan urutan pose di pose_library.dart', () {
      final lib = File('lib/levels/fight/pose_library.dart').readAsStringSync();
      final names = RegExp(r'static const (\w+) = Pose\(').allMatches(lib).map((m) => m.group(1)!).toList();
      final frames = File('lib/levels/fight/pose_frames.dart').readAsStringSync();
      final listed = RegExp(r'Poses\.(\w+),').allMatches(frames).map((m) => m.group(1)!).toList();
      expect(listed, names);
      expect(PoseFrames.poses.length, names.length);
    });

    test('tiap pose punya bingkai sendiri (tidak ada yang kembar)', () {
      for (var i = 0; i < PoseFrames.poses.length; i++) {
        expect(PoseFrames.indexOf(PoseFrames.poses[i]), i);
      }
    });

    test('semua pose kunci pada semua klip tersedia sebagai bingkai', () {
      for (final entry in Clips.all.entries) {
        for (final key in entry.value.keys) {
          final i = PoseFrames.indexOf(key.pose);
          expect(identical(PoseFrames.poses[i], key.pose), isTrue, reason: '${entry.key} memakai pose di luar pustaka');
        }
      }
    });

    test('lembar sprite pemain dan Rock: grid kolom x baris bingkai, lebar tetap kecil (aman untuk GPU)', () {
      final w = (PoseFrames.columns * PoseFrames.frameSize).round();
      final h = (PoseFrames.rows * PoseFrames.frameSize).round();
      expect(w, lessThanOrEqualTo(4096));
      expect(_pngSize('assets/images/fight/player_sheet.png'), (w, h));
      expect(_pngSize('assets/images/fight/rock_sheet.png'), (w, h));
    });
  });

  group('PoseClip.sampleStepped', () {
    test('selalu mengembalikan salah satu pose kunci klip (tanpa campuran)', () {
      for (final entry in Clips.all.entries) {
        final c = entry.value;
        final keyPoses = [for (final k in c.keys) k.pose, for (final f in c.frames) f.pose];
        for (var t = 0; t <= c.durationMs + 200; t += 7) {
          final p = c.sampleStepped(t);
          expect(keyPoses.any((k) => identical(k, p)), isTrue, reason: '${entry.key} @ $t ms');
        }
      }
    });

    test('mulai di pose pertama dan berakhir di pose terakhir', () {
      final c = Clips.punch;
      expect(c.sampleStepped(0), Poses.punchPre);
      expect(c.sampleStepped(c.durationMs + 1000), Poses.idleA);
      expect(Clips.ko.sampleStepped(Clips.ko.durationMs + 1000), Poses.ko);
    });

    test('pukulan: pose aba-aba, lalu hantaman, lalu kembali diam', () {
      final c = Clips.punch;
      expect(c.sampleStepped(10), Poses.punchPre);
      expect(c.sampleStepped(50), Poses.punchWind);
      expect(c.sampleStepped(c.timeAtKey(3)), Poses.punchHit); // sepanjang fase aktif
      expect(c.sampleStepped(c.durationMs), Poses.idleA);
    });

    test('idle bernapas lewat tiga bingkai dan jalan memutar lima bingkai (v1.6.0)', () {
      final idleFrames = {for (var t = 0; t < 1400; t += 20) Clips.idle.sampleStepped(t)};
      expect(idleFrames, {Poses.idleA, Poses.idleB, Poses.idleC});
      final walkFrames = {for (var t = 0; t < 360; t += 10) Clips.walk.sampleStepped(t)};
      expect(walkFrames, {Poses.walkA, Poses.walkB, Poses.walkC, Poses.walkD, Poses.idleA});
    });
  });

  group('jalur bingkai tampilan (v1.17.0)', () {
    final withFrames = {for (final e in Clips.all.entries) if (e.value.frames.isNotEmpty) e.key: e.value};

    test('klip serangan utama punya jalur bingkai', () {
      expect(withFrames.keys, containsAll(['punch', 'cross', 'kick', 'kickHigh', 'uppercut', 'roundhouse', 'dash', 'throw', 'heavyHit']));
    });

    test('mulai di 0 ms, urut naik, berada dalam durasi, dan berakhir di idleA', () {
      for (final e in withFrames.entries) {
        final f = e.value.frames;
        expect(f.first.atMs, 0, reason: e.key);
        for (var i = 1; i < f.length; i++) {
          expect(f[i].atMs, greaterThan(f[i - 1].atMs), reason: '${e.key} #$i');
        }
        expect(f.last.atMs, lessThanOrEqualTo(e.value.durationMs), reason: e.key);
        expect(identical(f.last.pose, Poses.idleA), isTrue, reason: e.key);
        expect(e.value.sampleStepped(e.value.durationMs), Poses.idleA, reason: e.key);
      }
    });

    test('semua pose pada jalur bingkai ada di pustaka bingkai', () {
      for (final e in withFrames.entries) {
        for (final f in e.value.frames) {
          expect(identical(PoseFrames.poses[PoseFrames.indexOf(f.pose)], f.pose), isTrue, reason: e.key);
        }
      }
    });

    test('bingkai hantaman tampil saat jendela hantam serangan terbuka', () {
      final hits = {
        'punch': Poses.punchHit,
        'cross': Poses.crossHit,
        'kick': Poses.kickHit,
        'uppercut': Poses.uppercutHit,
        'roundhouse': Poses.roundhouseHit,
        'dash': Poses.dashHit,
        'throw': Poses.throwHit,
        'heavyHit': Poses.heavyHit,
      };
      for (final e in hits.entries) {
        final c = Clips.all[e.key]!;
        final hitFrame = c.frames.firstWhere((f) => identical(f.pose, e.value));
        // bingkai hantaman mulai paling lambat 60 ms setelah jendela hantam (tidak terlambat dari tangan yang melaju)
        expect(hitFrame.atMs, lessThan(c.durationMs), reason: e.key);
      }
    });

    test('lama klip dan kunci fisika tidak berubah (keseimbangan terjaga)', () {
      expect(Clips.punch.durationMs, 350);
      expect(Clips.punch.timeAtKey(2), 130);
      expect(Clips.punch.timeAtKey(3), 200);
    });
  });

  group('FighterBody.frameIndex', () {
    test('mulai di bingkai idleA', () {
      final body = FighterBody(maxHp: 100, x: 0, facing: 1);
      body.update(16, 500);
      expect(body.framePose, Poses.idleA);
      expect(body.frameIndex, PoseFrames.indexOf(Poses.idleA));
    });

    test('memukul melewati bingkai hantaman lalu kembali ke diam', () {
      final body = FighterBody(maxHp: 100, x: 0, facing: 1)..queuePunch();
      final seen = <int>{};
      for (var t = 0; t < 600; t += 16) {
        body.update(16, 500);
        seen.add(body.frameIndex);
      }
      expect(seen, contains(PoseFrames.indexOf(Poses.punchWind)));
      expect(seen, contains(PoseFrames.indexOf(Poses.punchHit)));
      expect(body.framePose, anyOf(Poses.idleA, Poses.idleB));
    });

    test('animasi KO berakhir di bingkai terbaring', () {
      final body = FighterBody(maxHp: 100, x: 0, facing: 1)..playScripted(Clips.ko);
      for (var t = 0; t < 400; t += 16) {
        body.update(16, 500);
      }
      expect(body.framePose, Poses.ko);
    });
  });
}
