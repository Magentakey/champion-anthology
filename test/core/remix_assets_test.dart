import 'dart:io';

import 'package:champion_anthology/core/assets/asset_loader.dart';
import 'package:champion_anthology/core/level/ancestor_mode.dart';
import 'package:champion_anthology/core/level/remix_mode.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() {
    RemixMode.active = false;
    AncestorMode.active = false;
  });

  group('aset Grandmaster di Remix', () {
    test('empat ekspresi boss tiap level diganti gambar Grandmaster', () {
      for (final level in ['genius', 'maze', 'cooking', 'archery', 'gambler', 'rhythm', 'memory', 'runner']) {
        for (final e in ['idle', 'shock', 'laugh', 'defeat']) {
          expect(AssetLoader.remixPathFor('$level/boss_$e.png'), 'remix/boss_$e.png');
        }
      }
    });

    test('lembar sprite Rock diganti, aset lain tidak diubah', () {
      expect(AssetLoader.remixPathFor('fight/rock_sheet.png'), 'remix/master_sheet.png');
      expect(AssetLoader.remixPathFor('fight/player_sheet.png'), 'fight/player_sheet.png');
      expect(AssetLoader.remixPathFor('runner/stage.png'), 'runner/stage.png');
      expect(AssetLoader.remixPathFor('ui/bg_night.png'), 'ui/bg_night.png');
    });

    test('kulit Ancestor memakai folder ancestor dan lembar sprite sendiri', () {
      expect(AssetLoader.skinPathFor('ancestor', 'runner/boss_shock.png'), 'ancestor/boss_shock.png');
      expect(AssetLoader.skinPathFor('ancestor', 'fight/rock_sheet.png'), 'ancestor/ancestor_sheet.png');
      expect(AssetLoader.skinPathFor('ancestor', 'fight/player_sheet.png'), 'fight/player_sheet.png');
    });

    test('Ancestor mengalahkan Remix; tanpa keduanya lawan asli', () {
      expect(AssetLoader.skinFolder, isNull);
      RemixMode.active = true;
      expect(AssetLoader.skinFolder, 'remix');
      AncestorMode.active = true;
      expect(AssetLoader.skinFolder, 'ancestor');
      AncestorMode.active = false;
      RemixMode.active = false;
      expect(AssetLoader.skinFolder, isNull);
    });

    test('file aset Ancestor ada dan folder terdaftar di pubspec', () {
      for (final f in ['boss_idle', 'boss_shock', 'boss_laugh', 'boss_defeat', 'ancestor_sheet', 'portrait_ancestor']) {
        expect(File('assets/images/ancestor/$f.png').existsSync(), isTrue, reason: f);
      }
      expect(File('pubspec.yaml').readAsStringSync(), contains('assets/images/ancestor/'));
    });

    test('file aset Remix ada dan folder terdaftar di pubspec', () {
      for (final f in ['boss_idle', 'boss_shock', 'boss_laugh', 'boss_defeat', 'master_sheet', 'portrait_master']) {
        expect(File('assets/images/remix/$f.png').existsSync(), isTrue, reason: f);
      }
      expect(File('pubspec.yaml').readAsStringSync(), contains('assets/images/remix/'));
    });
  });
}
