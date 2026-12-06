import 'package:flutter/material.dart';

import '../../shared/widgets/boss_widgets.dart';
import '../../shared/widgets/pixel_ui.dart';
import 'runner_config.dart';
import 'runner_dialog.dart';
import 'runner_game.dart';
import 'runner_stage.dart';
import 'runner_swipe.dart';

/// HUD bergaya piksel di atas arena Flame: bilah atas (ronde), gelembung ucapan Dash, baris nyawa dan bar kemajuan
/// ke finis, banner step, hitung mundur, hasil step, dan area geser di atas lintasan. Area geser memakai [Listener]
/// (bukan GestureDetector) supaya latensi rendah. Semua teks berasal dari [RunnerDialog] dan konfigurasi.
class RunnerHud extends StatelessWidget {
  const RunnerHud({super.key, required this.game});

  final RunnerGame game;

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    final u = PixelUi.unit(context);

    return LayoutBuilder(builder: (context, c) {
      final size = Size(c.maxWidth, c.maxHeight);
      final h = size.height;
      return Stack(
        children: [
          // Area geser paling belakang; semua lapisan info di atasnya tidak menangkap sentuhan.
          Positioned.fromRect(
            rect: RunnerLayout.trackRect(size),
            child: _TrackArea(game: game),
          ),
          ListenableBuilder(
            listenable: Listenable.merge([
              game.bossSay,
              game.displayStep,
              game.showBanner,
              game.countText,
              game.resultText,
            ]),
            builder: (context, _) {
              final step = game.displayStep.value;
              return Stack(
                children: [
                  Positioned(
                    top: topPad + 8,
                    left: 16,
                    child: Text(
                      RunnerDialog.roundLabel(step),
                      key: const ValueKey('round_label'),
                      style: PixelUi.text(u),
                    ),
                  ),
                  Positioned(
                    top: h * RunnerLayout.bubbleTop,
                    left: size.width * RunnerLayout.bubbleLeft,
                    right: 12,
                    height: h * RunnerLayout.bubbleHeight,
                    child: BossSpeechBubble(text: game.bossSay.value),
                  ),
                  Positioned.fromRect(
                    rect: RunnerLayout.progressRect(size),
                    child: _ProgressRow(game: game, step: step, unit: u),
                  ),
                  Positioned.fromRect(
                    rect: RunnerLayout.trackRect(size),
                    child: IgnorePointer(
                      child: _Overlay(
                        step: step,
                        banner: game.showBanner.value,
                        count: game.countText.value,
                        result: game.resultText.value,
                        unit: u,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      );
    });
  }
}

/// Baris nyawa dan bar kemajuan ke garis finis.
class _ProgressRow extends StatelessWidget {
  const _ProgressRow({required this.game, required this.step, required this.unit});

  final RunnerGame game;
  final int step;
  final double unit;

  @override
  Widget build(BuildContext context) {
    final u = unit;
    final maxLives = runnerLivesOf(step);
    return Row(
      children: [
        Text(RunnerDialog.livesLabel, style: PixelUi.text(u)),
        SizedBox(width: 3 * u),
        ValueListenableBuilder<int>(
          valueListenable: game.lives,
          builder: (context, lives, _) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < maxLives; i++)
                Padding(
                  padding: EdgeInsets.only(right: 2 * u),
                  child: Image.asset(
                    i < lives ? 'assets/images/runner/heart_on.png' : 'assets/images/runner/heart_off.png',
                    key: ValueKey(i < lives ? 'heart_on_$i' : 'heart_off_$i'),
                    width: 9 * u,
                    height: 9 * u,
                    filterQuality: FilterQuality.none,
                  ),
                ),
            ],
          ),
        ),
        SizedBox(width: 6 * u),
        Text(RunnerDialog.progressLabel, style: PixelUi.text(u, color: PixelUi.gold)),
        SizedBox(width: 3 * u),
        Expanded(
          child: ValueListenableBuilder<double>(
            valueListenable: game.progress,
            builder: (context, fraction, _) => SizedBox(
              height: 8 * u,
              child: CustomPaint(
                key: const ValueKey('progress_bar'),
                painter: RunnerProgressPainter(fraction),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Banner step (tahap intro), hitung mundur, dan hasil step di atas lintasan.
class _Overlay extends StatelessWidget {
  const _Overlay({
    required this.step,
    required this.banner,
    required this.count,
    required this.result,
    required this.unit,
  });

  final int step;
  final bool banner;
  final String? count;
  final String? result;
  final double unit;

  @override
  Widget build(BuildContext context) {
    final u = unit;
    return Stack(
      children: [
        if (banner)
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 80 * u,
            child: StepBannerCard(
              step: step,
              word: RunnerDialog.bannerWord,
              label: RunnerDialog.lanesLabel(step),
              note: RunnerDialog.rowsLabel(step),
            ),
          ),
        if (banner && step == 1)
          Positioned(
            left: 0,
            right: 0,
            top: 86 * u,
            child: Center(
              child: Text(
                RunnerDialog.swipeHint,
                key: const ValueKey('swipe_hint'),
                style: PixelUi.text(u, color: PixelUi.cream, outline: PixelUi.outline),
              ),
            ),
          ),
        if (count != null)
          Center(
            child: Text(
              count!,
              key: const ValueKey('countdown_text'),
              style: PixelUi.text(u, scale: 6, color: PixelUi.gold, outline: PixelUi.goldOutline, shadow: PixelUi.outline),
            ),
          ),
        if (result != null)
          Center(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10 * u, vertical: 6 * u),
              color: const Color(0xCC18122A),
              child: Text(
                result!,
                key: const ValueKey('result_text'),
                style: PixelUi.text(
                  u,
                  scale: 3,
                  color: result == RunnerDialog.passed ? PixelUi.gold : const Color(0xFFE85050),
                  outline: result == RunnerDialog.passed ? PixelUi.goldOutline : PixelUi.outline,
                  shadow: PixelUi.outline,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Bar kemajuan ke garis finis: terisi emas dari kiri; kotak krem di kanan menandai finis.
class RunnerProgressPainter extends CustomPainter {
  const RunnerProgressPainter(this.fraction);

  final double fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..filterQuality = FilterQuality.none;
    paint.color = const Color(0xFF000000);
    canvas.drawRect(Offset.zero & size, paint);
    paint.color = const Color(0xFF2A2440);
    canvas.drawRect(Rect.fromLTWH(2, 2, size.width - 4, size.height - 4), paint);
    final fill = (size.width - 4) * fraction.clamp(0.0, 1.0);
    paint.color = const Color(0xFFFFC830);
    canvas.drawRect(Rect.fromLTWH(2, 2, fill, size.height - 4), paint);
    paint.color = const Color(0xFFFFF0D0);
    canvas.drawRect(Rect.fromLTWH(2, 2, fill, (size.height - 4) / 3), paint);
    paint.color = const Color(0xFFFFF4D6);
    canvas.drawRect(Rect.fromLTWH(size.width - 6, 2, 4, size.height - 4), paint);
  }

  @override
  bool shouldRepaint(covariant RunnerProgressPainter oldDelegate) => oldDelegate.fraction != fraction;
}

/// Area geser di atas lintasan. Satu gestur = satu gerakan, diputuskan saat jari melewati ambang geser.
class _TrackArea extends StatefulWidget {
  const _TrackArea({required this.game});

  final RunnerGame game;

  @override
  State<_TrackArea> createState() => _TrackAreaState();
}

class _TrackAreaState extends State<_TrackArea> {
  final SwipeDetector _detector = SwipeDetector(threshold: RunnerTuning.swipeThresholdDp.toDouble());

  @override
  Widget build(BuildContext context) {
    return Listener(
      key: const ValueKey('track_area'),
      behavior: HitTestBehavior.opaque,
      onPointerDown: (e) => _detector.down(e.pointer, e.position),
      onPointerMove: (e) {
        final direction = _detector.move(e.pointer, e.position);
        if (direction != null) widget.game.swipe(direction);
      },
      onPointerUp: (e) => _detector.end(e.pointer),
      onPointerCancel: (e) => _detector.end(e.pointer),
      child: const SizedBox.expand(),
    );
  }
}
