import 'package:champion_anthology/app/strings.dart';
import 'package:champion_anthology/core/audio/audio_service.dart';
import 'package:champion_anthology/shared/widgets/settings_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _open(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(onPressed: () => showSettingsDialog(context), child: const Text('buka')),
      ),
    ),
  );
  await tester.tap(find.text('buka'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  final audio = AudioService.instance;
  void reset() {
    audio.muted.value = false;
    audio.musicVolume.value = 1.0;
    audio.sfxVolume.value = 1.0;
  }

  setUp(reset);
  tearDown(reset);

  testWidgets('pengaturan menampilkan slider musik dan efek dengan persen', (tester) async {
    await _open(tester);
    expect(find.byKey(const ValueKey('settings_title')), findsOneWidget);
    expect(find.byKey(const ValueKey('volume_music')), findsOneWidget);
    expect(find.byKey(const ValueKey('volume_sfx')), findsOneWidget);
    expect(find.text('100%'), findsNWidgets(2));
  });

  testWidgets('menggeser slider mengubah volume musik dan efek terpisah', (tester) async {
    await _open(tester);
    final music = tester.getRect(find.byKey(const ValueKey('volume_music')));
    await tester.tapAt(Offset(music.left + music.width * 0.3, music.center.dy));
    await tester.pump();
    expect(audio.musicVolume.value, closeTo(0.3, 0.11));
    expect(audio.sfxVolume.value, 1.0);

    final sfx = tester.getRect(find.byKey(const ValueKey('volume_sfx')));
    await tester.tapAt(Offset(sfx.left + sfx.width * 0.6, sfx.center.dy));
    await tester.pump();
    expect(audio.sfxVolume.value, closeTo(0.6, 0.11));
    expect(find.byKey(const ValueKey('volume_music_pct')), findsOneWidget);
  });

  testWidgets('tombol suara di pengaturan dan tombol tutup', (tester) async {
    await _open(tester);
    expect(find.text(AppText.soundOn), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('settings_mute')));
    await tester.pump();
    expect(audio.muted.value, isTrue);
    expect(find.text(AppText.soundOff), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('settings_close')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('settings_title')), findsNothing);
  });

  test('volume dibatasi 0..1', () async {
    await audio.setMusicVolume(2.5);
    expect(audio.musicVolume.value, 1.0);
    await audio.setSfxVolume(-1);
    expect(audio.sfxVolume.value, 0.0);
  });
}
