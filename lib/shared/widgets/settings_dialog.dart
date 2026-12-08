import 'package:flutter/material.dart';

import '../../app/strings.dart';
import '../../core/audio/audio_service.dart';
import 'pixel_ui.dart';

/// Pengaturan suara: volume musik, volume efek suara, dan tombol suara nyala/mati. Dibuka dari peta.
Future<void> showSettingsDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => const _SettingsDialog(),
  );
}

class _SettingsDialog extends StatelessWidget {
  const _SettingsDialog();

  @override
  Widget build(BuildContext context) {
    final u = PixelUi.overlayUnit(context);
    final audio = AudioService.instance;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.all(8 * u),
      child: SingleChildScrollView(
        child: PixelFrame(
          unit: u,
          padding: EdgeInsets.fromLTRB(12 * u, 10 * u, 12 * u, 12 * u),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 164 * u),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppText.settingsTitle,
                  key: const ValueKey('settings_title'),
                  style: PixelUi.text(u, scale: 2, color: PixelUi.gold, outline: PixelUi.goldOutline, shadow: PixelUi.dark),
                ),
                SizedBox(height: 10 * u),
                _VolumeRow(
                  unit: u,
                  label: AppText.musicVolume,
                  sliderKey: const ValueKey('volume_music'),
                  pctKey: const ValueKey('volume_music_pct'),
                  notifier: audio.musicVolume,
                  onChanged: audio.setMusicVolume,
                ),
                SizedBox(height: 6 * u),
                _VolumeRow(
                  unit: u,
                  label: AppText.sfxVolume,
                  sliderKey: const ValueKey('volume_sfx'),
                  pctKey: const ValueKey('volume_sfx_pct'),
                  notifier: audio.sfxVolume,
                  onChanged: audio.setSfxVolume,
                  // Dengarkan contoh efek setelah slider dilepas.
                  onChangeEnd: () => audio.play(Sfx.correct),
                ),
                SizedBox(height: 8 * u),
                ValueListenableBuilder<bool>(
                  valueListenable: audio.muted,
                  builder: (context, muted, _) => PixelButton(
                    key: const ValueKey('settings_mute'),
                    label: muted ? AppText.soundOff : AppText.soundOn,
                    onPressed: () => audio.setMuted(!muted),
                    wide: true,
                    secondary: true,
                    unit: u,
                  ),
                ),
                SizedBox(height: 6 * u),
                PixelButton(
                  key: const ValueKey('settings_close'),
                  label: AppText.close,
                  onPressed: () => Navigator.of(context).pop(),
                  wide: true,
                  unit: u,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VolumeRow extends StatelessWidget {
  const _VolumeRow({
    required this.unit,
    required this.label,
    required this.sliderKey,
    required this.pctKey,
    required this.notifier,
    required this.onChanged,
    this.onChangeEnd,
  });

  final double unit;
  final String label;
  final Key sliderKey;
  final Key pctKey;
  final ValueNotifier<double> notifier;
  final Future<void> Function(double value) onChanged;
  final VoidCallback? onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final u = unit;
    return ValueListenableBuilder<double>(
      valueListenable: notifier,
      builder: (context, value, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(label, style: PixelUi.text(u, color: PixelUi.cream)),
              const Spacer(),
              Text('${(value * 100).round()}%', key: pctKey, style: PixelUi.text(u, color: PixelUi.gold)),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 5 * u,
              activeTrackColor: PixelUi.gold,
              inactiveTrackColor: PixelUi.panelDark,
              thumbColor: PixelUi.cream,
              overlayColor: Colors.transparent,
              overlayShape: SliderComponentShape.noOverlay,
              trackShape: const RectangularSliderTrackShape(),
              thumbShape: RoundSliderThumbShape(enabledThumbRadius: 5 * u, elevation: 0, pressedElevation: 0),
            ),
            child: Slider(
              key: sliderKey,
              value: value,
              divisions: 10,
              onChanged: onChanged,
              onChangeEnd: (_) => onChangeEnd?.call(),
            ),
          ),
        ],
      ),
    );
  }
}
