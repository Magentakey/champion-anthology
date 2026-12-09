import 'package:flutter/material.dart';

import '../../core/level/star_calculator.dart';
import '../../shared/widgets/boss_widgets.dart';
import '../../shared/widgets/hit_effect.dart';
import '../../shared/widgets/pixel_pattern.dart';
import '../../shared/widgets/pixel_ui.dart';
import 'reflex_config.dart';
import 'reflex_game.dart';
import 'reflex_round.dart';

/// HUD Flutter di atas arena Flame: info step/nyawa, gelembung Tika, dan kisi target yang diketuk.
class ReflexHud extends StatelessWidget {
  const ReflexHud({super.key, required this.game});

  final ReflexGame game;

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    final u = PixelUi.unit(context);

    return HitEffect(
      trigger: game.wrongCount,
      child: LayoutBuilder(
        builder: (context, c) {
          final h = c.maxHeight;
          return ListenableBuilder(
            listenable: Listenable.merge([game.session, game.progress, game.bossSay, game.bannerVisible]),
            builder: (context, _) {
              final step = game.session.step;
              final p = game.progress.value;
              return Stack(
                children: [
                  Positioned(top: topPad + 8, left: 16, child: _TopBar(step: step, progress: p, unit: u)),
                  Positioned(
                    top: h * ReflexLayout.bubbleTop,
                    left: c.maxWidth * ReflexLayout.bubbleLeft,
                    right: 12,
                    height: h * ReflexLayout.bubbleHeight,
                    child: BossSpeechBubble(text: game.bossSay.value),
                  ),
                  Positioned(
                    top: h * ReflexLayout.fieldTop,
                    left: 16,
                    right: 16,
                    bottom: h * ReflexLayout.fieldBottom,
                    child: game.bannerVisible.value
                        ? StepBannerCard(
                            step: step,
                            label: reflexStepLabels[(step - 1).clamp(0, reflexStepLabels.length - 1).toInt()],
                            note: '${p.target} target',
                          )
                        : _Field(game: game, unit: u),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.step, required this.progress, required this.unit});

  final int step;
  final ReflexProgress progress;
  final double unit;

  @override
  Widget build(BuildContext context) {
    final u = unit;
    return Row(
      children: [
        Text('Step $step/${StarCalculator.totalSteps}', style: PixelUi.text(u)),
        SizedBox(width: 10 * u),
        for (var i = 0; i < progress.maxLives; i++) ...[
          if (i > 0) SizedBox(width: 2 * u),
          PixelHeart(key: ValueKey('heart_$i${i < progress.lives}'), filled: i < progress.lives, size: 8 * u),
        ],
        SizedBox(width: 10 * u),
        Text('${progress.hits}/${progress.target}', key: const ValueKey('reflex_hits'), style: PixelUi.text(u)),
      ],
    );
  }
}

/// Kisi sel dengan target yang sedang tampil. Dibangun ulang tiap frame permainan.
class _Field extends StatelessWidget {
  const _Field({required this.game, required this.unit});

  final ReflexGame game;
  final double unit;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: game.frame,
      builder: (context, _, _) {
        final targets = game.round?.targets ?? const <ReflexTarget>[];
        final lifetime = game.round?.config.lifetimeMs ?? 1;
        return LayoutBuilder(
          builder: (context, c) {
            final cw = c.maxWidth / reflexColumns;
            final ch = c.maxHeight / reflexRows;
            return Stack(
              children: [
                for (var cell = 0; cell < reflexCells; cell++)
                  Positioned(
                    left: (cell % reflexColumns) * cw,
                    top: (cell ~/ reflexColumns) * ch,
                    width: cw,
                    height: ch,
                    child: Padding(
                      padding: EdgeInsets.all(2 * unit),
                      child: const ColoredBox(color: Color(0x22FFFFFF)),
                    ),
                  ),
                for (final t in targets)
                  Positioned(
                    key: ValueKey('reflex_target_${t.id}'),
                    left: t.column * cw,
                    top: t.row * ch,
                    width: cw,
                    height: ch,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (_) => game.tap(t.id),
                      child: Padding(
                        padding: EdgeInsets.all(3 * unit),
                        child: CustomPaint(
                          painter: _TargetPainter(decoy: t.decoy, life: 1 - t.ageMs / lifetime, ageMs: t.ageMs),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

/// Target bulat bergaya piksel: cincin emas dengan inti merah yang menyusut seiring waktu habis.
/// Pengecoh (bom) hitam dengan tanda X merah.
class _TargetPainter extends CustomPainter {
  _TargetPainter({required this.decoy, required this.life, required this.ageMs});

  final bool decoy;
  final double life;
  final double ageMs;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = false;
    final pop = (0.55 + ageMs / 120 * 0.45).clamp(0.55, 1.0);
    final r = size.shortestSide / 2 * pop;
    final center = size.center(Offset.zero);
    paint.color = const Color(0xFF18122A);
    canvas.drawCircle(center, r, paint);
    if (decoy) {
      paint.color = const Color(0xFF3A3050);
      canvas.drawCircle(center, r * 0.86, paint);
      paint
        ..color = const Color(0xFFE23636)
        ..strokeWidth = r * 0.22
        ..style = PaintingStyle.stroke;
      final d = r * 0.42;
      canvas.drawLine(center + Offset(-d, -d), center + Offset(d, d), paint);
      canvas.drawLine(center + Offset(-d, d), center + Offset(d, -d), paint);
      return;
    }
    paint.color = const Color(0xFFFFD640);
    canvas.drawCircle(center, r * 0.86, paint);
    paint.color = const Color(0xFFFFF4D6);
    canvas.drawCircle(center, r * 0.62, paint);
    paint.color = life > 0.3 ? const Color(0xFFE23636) : const Color(0xFF8A1E2E);
    canvas.drawCircle(center, r * 0.56 * life.clamp(0.0, 1.0), paint);
  }

  @override
  bool shouldRepaint(covariant _TargetPainter old) => old.life != life || old.ageMs != ageMs || old.decoy != decoy;
}
