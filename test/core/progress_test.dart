import 'package:champion_anthology/core/save/progress_repository.dart';
import 'package:champion_anthology/levels/level_registry.dart';
import 'package:champion_anthology/screens/map/map_config.dart';
import 'package:champion_anthology/screens/map/map_progress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<(ProviderContainer, SharedPreferences)> makeContainer([
  Map<String, Object> initial = const {},
]) async {
  SharedPreferences.setMockInitialValues(initial);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  return (container, prefs);
}

void main() {
  test('bintang hanya naik, tidak pernah turun, dan tersimpan', () async {
    final (container, prefs) = await makeContainer();
    final notifier = container.read(progressProvider.notifier);

    await notifier.submitStars('genius', 2);
    await notifier.submitStars('genius', 1); // hasil lebih buruk: diabaikan

    expect(container.read(progressProvider)['genius'], 2);
    expect(prefs.getInt('stars_genius'), 2);
  });

  test('bintang dibatasi 0..3', () async {
    final (container, _) = await makeContainer();
    await container.read(progressProvider.notifier).submitStars('genius', 9);
    expect(container.read(progressProvider)['genius'], 3);
  });

  test('progres dimuat dari penyimpanan saat aplikasi dibuka', () async {
    final (container, _) = await makeContainer({'stars_genius': 3});
    expect(container.read(progressProvider)['genius'], 3);
    expect(container.read(progressProvider)['maze'], 0);
  });

  test('semua lawan reguler terbuka sejak awal tanpa bintang sama sekali', () async {
    final (container, _) = await makeContainer();
    final notifier = container.read(progressProvider.notifier);

    for (final level in levelRegistry.where((l) => !l.isFinal)) {
      expect(notifier.isUnlocked(level), isTrue, reason: level.id);
    }
  });

  test('node terakhir (Grandmaster) punya permainan Remix sehingga tersedia', () async {
    final (container, _) = await makeContainer({for (final l in levelRegistry) 'stars_${l.id}': 3});
    final notifier = container.read(progressProvider.notifier);

    final level = levelById(MapConfig.finalId)!;
    expect(level.available, isTrue);
    expect(level.isRemix, isTrue);
    expect(level.createGame, isNull);
    expect(notifier.isUnlocked(level), isTrue);
  });

  test('progres lama (kunci stars_<id>) tetap terbaca sesudah kunci berantai dihapus', () async {
    final (container, _) = await makeContainer({'stars_fight': 3, 'stars_memory': 2, 'stars_runner': 1});
    final state = container.read(progressProvider);

    expect(state['fight'], 3);
    expect(state['memory'], 2);
    expect(state['runner'], 1);
    expect(MapProgress.totalStars(state), 6);
  });

  group('lastPlayedProvider', () {
    test('null saat belum pernah main', () async {
      final (container, _) = await makeContainer();
      expect(container.read(lastPlayedProvider), isNull);
    });

    test('set menyimpan id dan dibaca lagi dari penyimpanan', () async {
      final (container, prefs) = await makeContainer();
      await container.read(lastPlayedProvider.notifier).set('runner');

      expect(container.read(lastPlayedProvider), 'runner');
      expect(prefs.getString('last_level'), 'runner');

      final (second, _) = await makeContainer({'last_level': 'runner'});
      expect(second.read(lastPlayedProvider), 'runner');
    });

    test('id tidak dikenal diabaikan saat set dan saat dimuat', () async {
      final (container, prefs) = await makeContainer({'last_level': 'hilang'});
      expect(container.read(lastPlayedProvider), isNull);

      await container.read(lastPlayedProvider.notifier).set('tidak_ada');
      expect(container.read(lastPlayedProvider), isNull);
      expect(prefs.getString('last_level'), 'hilang'); // tidak ditimpa
    });
  });

  group('versi skema simpanan', () {
    test('ditulis 2 saat belum ada dan tidak ditimpa sesudahnya', () async {
      final (_, prefs) = await makeContainer({'stars_fight': 2});
      expect(prefs.getInt('save_version'), isNull);

      await ensureSaveVersion(prefs);
      expect(prefs.getInt('save_version'), 2);
      expect(prefs.getInt('stars_fight'), 2); // data bintang tidak berubah

      await prefs.setInt('save_version', 3);
      await ensureSaveVersion(prefs);
      expect(prefs.getInt('save_version'), 3);
    });
  });

  test('level Ancestor: mulai di 1, hanya naik, dan tersimpan per jalur', () async {
    final (container, prefs) = await makeContainer({'ancestor_fight': 4});
    final notifier = container.read(ancestorLevelProvider.notifier);

    expect(notifier.levelOf('fight'), 4);
    expect(notifier.levelOf('genius'), 1);
    expect(notifier.levelOf('final'), 1);

    await notifier.submitLevel('fight', 3); // lebih rendah: diabaikan
    expect(notifier.levelOf('fight'), 4);
    await notifier.submitLevel('fight', 333);
    expect(notifier.levelOf('fight'), 333);
    expect(prefs.getInt('ancestor_fight'), 333);
    expect(prefs.getInt('ancestor_genius'), isNull);
  });
}
