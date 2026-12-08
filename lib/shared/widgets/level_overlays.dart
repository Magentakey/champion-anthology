import 'package:flutter/material.dart';

import '../../app/strings.dart';
import '../../core/audio/audio_service.dart';
import 'pixel_ui.dart';
import 'star_row.dart';

/// Latar gelap untuk overlay jeda dan hasil. Tanpa blur agar tetap bergaya piksel (dan lebih ringan).
class _Scrim extends StatelessWidget {
  const _Scrim({required this.unit, required this.child});

  final double unit;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Layar landscape pendek (~360 dp): panel dibuat bisa digulir agar tidak terpotong.
    return ColoredBox(
      color: const Color(0xCC161228),
      child: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(8 * unit),
            child: PixelFrame(
              unit: unit,
              padding: EdgeInsets.fromLTRB(12 * unit, 10 * unit, 12 * unit, 12 * unit),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 164 * unit),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PauseOverlay extends StatelessWidget {
  const PauseOverlay({
    super.key,
    required this.onResume,
    required this.onRestart,
    required this.onExit,
    this.extra,
  });

  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onExit;

  /// Tambahan khusus level di bawah tombol suara (mis. offset suara Level 7). null = tidak ada.
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final u = PixelUi.overlayUnit(context);
    return _Scrim(
      unit: u,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppText.paused,
            style: PixelUi.text(u, scale: 3, color: PixelUi.gold, outline: PixelUi.goldOutline, shadow: PixelUi.dark),
          ),
          SizedBox(height: 10 * u),
          PixelButton(label: AppText.resume, onPressed: onResume, wide: true, unit: u),
          SizedBox(height: 6 * u),
          PixelButton(label: AppText.restart, onPressed: onRestart, wide: true, secondary: true, unit: u),
          SizedBox(height: 6 * u),
          ValueListenableBuilder<bool>(
            valueListenable: AudioService.instance.muted,
            builder: (context, muted, _) => PixelButton(
              label: muted ? AppText.soundOff : AppText.soundOn,
              onPressed: () => AudioService.instance.setMuted(!muted),
              wide: true,
              secondary: true,
              unit: u,
            ),
          ),
          if (extra != null) ...[
            SizedBox(height: 6 * u),
            extra!,
          ],
          SizedBox(height: 6 * u),
          PixelButton(label: AppText.exit, onPressed: onExit, wide: true, secondary: true, unit: u),
        ],
      ),
    );
  }
}

class ResultOverlay extends StatelessWidget {
  const ResultOverlay({
    super.key,
    required this.stars,
    required this.step,
    this.stepLabel = 'Step',
    required this.onRestart,
    required this.onExit,
    this.bossName,
    this.message,
  });

  final int stars;
  final int step;
  final String stepLabel;
  final String? bossName;
  final String? message;
  final VoidCallback onRestart;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final u = PixelUi.overlayUnit(context);
    final perfect = stars >= 3;
    final title = perfect ? AppText.perfectClear : AppText.lostAtStep(step, stepLabel);
    return _Scrim(
      unit: u,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Judul panjang (mis. "Kalah di Step 3") mengecil otomatis agar muat di panel.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              style: PixelUi.text(
                u,
                scale: perfect ? 3 : 2,
                color: perfect ? PixelUi.gold : PixelUi.cream,
                outline: perfect ? PixelUi.goldOutline : PixelUi.outline,
                shadow: PixelUi.dark,
              ),
            ),
          ),
          SizedBox(height: 10 * u),
          StarRow(stars: stars, size: 22 * u),
          if (message != null) ...[
            SizedBox(height: 10 * u),
            PixelFrame(
              unit: u,
              fill: PixelUi.paper,
              padding: EdgeInsets.all(6 * u),
              child: SizedBox(
                width: double.infinity,
                child: Text(
                  bossName == null ? '"$message"' : '$bossName:\n"$message"',
                  textAlign: TextAlign.center,
                  style: PixelUi.text(u, color: PixelUi.ink, height: 1.2),
                ),
              ),
            ),
          ],
          SizedBox(height: 12 * u),
          PixelButton(label: AppText.restart, onPressed: onRestart, wide: true, unit: u),
          SizedBox(height: 6 * u),
          PixelButton(label: AppText.toLevelSelect, onPressed: onExit, wide: true, secondary: true, unit: u),
        ],
      ),
    );
  }
}

/// Deretan titik hasil Remix: hijau = lulus, merah = gagal, abu-abu = belum dimainkan.
class RemixDots extends StatelessWidget {
  const RemixDots({super.key, required this.results, required this.total, required this.unit});

  final List<bool> results;
  final int total;
  final double unit;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 3 * unit,
      children: [
        for (var i = 0; i < total; i++)
          Container(
            key: ValueKey('remix_dot_$i'),
            width: 8 * unit,
            height: 8 * unit,
            color: i >= results.length
                ? const Color(0xFF50466E)
                : (results[i] ? const Color(0xFF5CF2A0) : const Color(0xFFE0485A)),
          ),
      ],
    );
  }
}

/// Jeda singkat antar-remix: hasil remix barusan dan lawan berikutnya.
class RemixBetweenOverlay extends StatelessWidget {
  const RemixBetweenOverlay({
    super.key,
    required this.index,
    required this.total,
    required this.passed,
    required this.results,
    this.nextName,
  });

  final int index;
  final int total;
  final bool passed;
  final List<bool> results;
  final String? nextName;

  @override
  Widget build(BuildContext context) {
    final u = PixelUi.overlayUnit(context);
    return _Scrim(
      unit: u,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppText.remixTitle(index, total),
            style: PixelUi.text(u, color: PixelUi.lavender),
          ),
          SizedBox(height: 6 * u),
          Text(
            passed ? AppText.remixPass : AppText.remixFail,
            key: const ValueKey('remix_between_result'),
            style: PixelUi.text(
              u,
              scale: 3,
              color: passed ? PixelUi.gold : PixelUi.cream,
              outline: passed ? PixelUi.goldOutline : PixelUi.outline,
              shadow: PixelUi.dark,
            ),
          ),
          SizedBox(height: 8 * u),
          RemixDots(results: results, total: total, unit: u),
          if (nextName != null) ...[
            SizedBox(height: 8 * u),
            Text(AppText.remixNext(nextName!), style: PixelUi.text(u, color: PixelUi.cream)),
          ],
        ],
      ),
    );
  }
}

/// Hasil akhir Remix: bintang bonus, jumlah remix lulus, dan kalimat Grandmaster.
class RemixResultOverlay extends StatelessWidget {
  const RemixResultOverlay({
    super.key,
    required this.stars,
    required this.clears,
    required this.total,
    required this.results,
    required this.message,
    required this.onRestart,
    required this.onExit,
    this.onEnding,
  });

  /// Bila tidak null (3 bintang), tombol "Akhir cerita" tampil di atas Ulangi.
  final VoidCallback? onEnding;

  final int stars;
  final int clears;
  final int total;
  final List<bool> results;
  final String message;
  final VoidCallback onRestart;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final u = PixelUi.overlayUnit(context);
    final perfect = stars >= 3;
    return _Scrim(
      unit: u,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              perfect ? AppText.perfectClear : AppText.remixDone,
              key: const ValueKey('remix_result_title'),
              style: PixelUi.text(
                u,
                scale: perfect ? 3 : 2,
                color: perfect ? PixelUi.gold : PixelUi.cream,
                outline: perfect ? PixelUi.goldOutline : PixelUi.outline,
                shadow: PixelUi.dark,
              ),
            ),
          ),
          SizedBox(height: 8 * u),
          StarRow(stars: stars, size: 22 * u),
          SizedBox(height: 6 * u),
          Text(
            AppText.remixSummary(clears, total),
            key: const ValueKey('remix_summary'),
            style: PixelUi.text(u, color: PixelUi.lavender),
          ),
          SizedBox(height: 6 * u),
          RemixDots(results: results, total: total, unit: u),
          SizedBox(height: 8 * u),
          PixelFrame(
            unit: u,
            fill: PixelUi.paper,
            padding: EdgeInsets.all(6 * u),
            child: SizedBox(
              width: double.infinity,
              child: Text(
                'Grandmaster:\n"$message"',
                key: const ValueKey('remix_message'),
                textAlign: TextAlign.center,
                style: PixelUi.text(u, color: PixelUi.ink, height: 1.2),
              ),
            ),
          ),
          SizedBox(height: 10 * u),
          if (onEnding != null) ...[
            PixelButton(
              key: const ValueKey('remix_ending'),
              label: AppText.endingButton,
              onPressed: onEnding!,
              wide: true,
              unit: u,
            ),
            SizedBox(height: 6 * u),
          ],
          PixelButton(label: AppText.restart, onPressed: onRestart, wide: true, secondary: onEnding != null, unit: u),
          SizedBox(height: 6 * u),
          PixelButton(label: AppText.toLevelSelect, onPressed: onExit, wide: true, secondary: true, unit: u),
        ],
      ),
    );
  }
}

/// Layar hasil satu level mode Ancestor. Lulus: ringkas dan otomatis lanjut. Gagal: Coba lagi, Lewati level lewat
/// iklan berhadiah (hanya bila [onSkipAd] diberikan), dan Keluar.
class AncestorEndOverlay extends StatelessWidget {
  const AncestorEndOverlay({
    super.key,
    required this.level,
    required this.passed,
    required this.onRetry,
    required this.onExit,
    this.onSkipAd,
  });

  final int level;
  final bool passed;
  final VoidCallback onRetry;
  final VoidCallback onExit;

  /// Bila tidak null, tombol "Lewati (iklan)" tampil (setelah beberapa kali gagal di level yang sama).
  final VoidCallback? onSkipAd;

  @override
  Widget build(BuildContext context) {
    final u = PixelUi.overlayUnit(context);
    return _Scrim(
      unit: u,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppText.ancestorLevel(level),
            key: const ValueKey('ancestor_end_level'),
            textAlign: TextAlign.center,
            style: PixelUi.text(u, color: PixelUi.lavender),
          ),
          SizedBox(height: 6 * u),
          // Satu baris di tengah: bila lebih lebar dari panel, teks mengecil (bukan pecah ke dua baris rata kiri).
          SizedBox(
            width: 140 * u,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                passed ? AppText.ancestorPass : AppText.ancestorFail,
                key: const ValueKey('ancestor_end_result'),
                maxLines: 1,
                softWrap: false,
                textAlign: TextAlign.center,
                style: PixelUi.text(
                  u,
                  scale: 3,
                  color: passed ? PixelUi.gold : PixelUi.cream,
                  outline: passed ? PixelUi.goldOutline : PixelUi.outline,
                  shadow: PixelUi.dark,
                ),
              ),
            ),
          ),
          if (!passed) ...[
            SizedBox(height: 10 * u),
            PixelButton(
              key: const ValueKey('ancestor_retry'),
              label: AppText.ancestorRetry,
              onPressed: onRetry,
              wide: true,
              unit: u,
            ),
            if (onSkipAd != null) ...[
              SizedBox(height: 6 * u),
              PixelButton(
                key: const ValueKey('ancestor_skip_ad'),
                label: AppText.ancestorSkipAd,
                onPressed: onSkipAd!,
                wide: true,
                secondary: true,
                unit: u,
              ),
            ],
            SizedBox(height: 6 * u),
            PixelButton(label: AppText.exit, onPressed: onExit, wide: true, secondary: true, unit: u),
          ],
        ],
      ),
    );
  }
}
