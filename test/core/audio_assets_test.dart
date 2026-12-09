import 'dart:io';

import 'package:champion_anthology/core/audio/audio_service.dart';
import 'package:champion_anthology/core/level/level_flags.dart';
import 'package:champion_anthology/levels/rhythm/rhythm_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('semua file SFX dan BGM terdaftar ada di assets/audio dan tidak kosong', () {
    for (final sfx in Sfx.values) {
      final file = File('assets/audio/${sfx.file}');
      expect(file.existsSync(), isTrue, reason: 'hilang: ${sfx.file}');
      expect(file.lengthSync(), greaterThan(1000), reason: 'terlalu kecil: ${sfx.file}');
    }
    final bgm = File('assets/audio/${AudioService.fightBgm}');
    expect(bgm.existsSync(), isTrue);
    expect(bgm.lengthSync(), greaterThan(20000));
  });

  test('sembilan nada pad dan empat SFX Level 8 ada di assets/audio', () {
    final memory = Sfx.values.where((s) => s.name.startsWith('memory')).toList();
    expect(memory, hasLength(13));
    for (final sfx in memory) {
      final file = File('assets/audio/${sfx.file}');
      expect(file.existsSync(), isTrue, reason: 'hilang: ${sfx.file}');
      expect(file.lengthSync(), greaterThan(1000), reason: 'terlalu kecil: ${sfx.file}');
    }
  });

  test('delapan SFX dan BGM Level 9 ada di assets/audio', () {
    final runner = Sfx.values.where((s) => s.name.startsWith('runner')).toList();
    expect(runner, hasLength(8));
    for (final sfx in runner) {
      final file = File('assets/audio/${sfx.file}');
      expect(file.existsSync(), isTrue, reason: 'hilang: ${sfx.file}');
      expect(file.lengthSync(), greaterThan(1000), reason: 'terlalu kecil: ${sfx.file}');
    }
    final bgm = File('assets/audio/${AudioService.runnerBgm}');
    expect(bgm.existsSync(), isTrue);
    expect(bgm.lengthSync(), greaterThan(20000));
  });

  test('musik menu/peta dan Ancestor ada, berformat OGG, dan musik latar tidak lagi WAV mentah', () {
    final names = [
      AudioService.menuBgm,
      AudioService.ancestorBgm,
      AudioService.fightBgm,
      AudioService.runnerBgm,
      ...rhythmSongFiles,
    ];
    for (final name in names) {
      expect(name, endsWith('.ogg'));
      final file = File('assets/audio/$name');
      expect(file.existsSync(), isTrue, reason: 'hilang: $name');
      // OGG Vorbis diawali tanda "OggS".
      expect(String.fromCharCodes(file.readAsBytesSync().sublist(0, 4)), 'OggS', reason: name);
      expect(File('assets/audio/${name.replaceAll('.ogg', '.wav')}').existsSync(), isFalse, reason: 'WAV tersisa: $name');
    }
    expect(AudioService.levelsWithOwnMusic, {if (kFightEnabled) 'fight', 'rhythm', 'runner'});
  });

  test('tiga lagu Level 7 ada di assets/audio dan berukuran wajar', () {
    for (final name in rhythmSongFiles) {
      final file = File('assets/audio/$name');
      expect(file.existsSync(), isTrue, reason: 'hilang: $name');
      expect(file.lengthSync(), greaterThan(20000), reason: 'terlalu kecil: $name');
    }
  });
}
