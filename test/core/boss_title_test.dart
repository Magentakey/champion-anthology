import 'package:champion_anthology/levels/level_registry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('bossTitle membuang nama pribadi dan menyisakan gelar', () {
    expect(levelById('fight')!.bossTitle, 'Fighter');
    expect(levelById('genius')!.bossTitle, 'Genius');
    expect(levelById('maze')!.bossTitle, 'Mazelogist');
    expect(levelById('cooking')!.bossTitle, 'Cooking Champion');
    expect(levelById('gambler')!.bossTitle, 'Gambler');
    expect(levelById('rhythm')!.bossTitle, 'Drummer');
    expect(levelById('memory')!.bossTitle, 'Memory Keeper');
    expect(levelById('runner')!.bossTitle, 'Sprinter');
  });

  test('gelar tidak memuat nama pribadi juara (Remix: Grandmaster tanpa nama)', () {
    for (final l in levelRegistry.where((l) => !l.isFinal)) {
      final name = l.shortName;
      expect(l.bossTitle.contains(name), isFalse, reason: '${l.id}: ${l.bossTitle}');
    }
  });
}
