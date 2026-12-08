import 'package:flutter/material.dart';

import '../../app/strings.dart';
import '../../core/level/level_definition.dart';
import '../../shared/widgets/pixel_ui.dart';
import '../../shared/widgets/star_row.dart';

/// Isi kartu lawan di atas peta: potret, nama, bintang, kesulitan, ucapan boss, cara main, dan tombol Mulai.
/// Node terakhir yang terkunci menampilkan kebutuhan bintang; yang sudah terbuka tetapi belum ada permainannya
/// menampilkan "Segera hadir". Keduanya tanpa tombol Mulai.
class OpponentCard extends StatelessWidget {
  const OpponentCard({
    super.key,
    required this.level,
    required this.unit,
    required this.stars,
    required this.finalLockedText,
    required this.onStart,
    required this.onClose,
    this.onCredits,
  });

  final LevelDefinition level;
  final double unit;
  final int stars;

  /// Teks kebutuhan bintang bila ini node terakhir yang terkunci; null untuk kartu lain.
  final String? finalLockedText;
  final VoidCallback onStart;
  final VoidCallback onClose;

  /// Tombol Kredit (hanya kartu Grandmaster setelah 3 bintang); null = tersembunyi.
  final VoidCallback? onCredits;

  static String difficultyLabel(LevelDifficulty d) => switch (d) {
        LevelDifficulty.easy => AppText.difficultyEasy,
        LevelDifficulty.medium => AppText.difficultyMedium,
        LevelDifficulty.hard => AppText.difficultyHard,
      };

  static int difficultyPips(LevelDifficulty d) => switch (d) {
        LevelDifficulty.easy => 1,
        LevelDifficulty.medium => 2,
        LevelDifficulty.hard => 3,
      };

  @override
  Widget build(BuildContext context) {
    final u = unit;
    final locked = finalLockedText != null;
    final canPlay = level.available && !locked;
    final nameScale = level.bossName.length * 12 <= 120 ? 2.0 : 1.0;
    final howTo = level.tip ?? level.blurb;

    return PixelFrame(
      unit: u,
      fill: PixelUi.panelDark,
      padding: EdgeInsets.all(6 * u),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 56 * u,
                height: 56 * u,
                child: PixelFrame(
                  unit: u,
                  fill: PixelUi.night,
                  padding: EdgeInsets.zero,
                  child: Center(child: _portrait(u)),
                ),
              ),
              SizedBox(width: 6 * u),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      level.bossName,
                      key: const ValueKey('card_name'),
                      style: PixelUi.text(u, scale: nameScale, color: PixelUi.gold, outline: PixelUi.goldOutline),
                    ),
                    SizedBox(height: 4 * u),
                    StarRow(stars: stars, size: 9 * u),
                    SizedBox(height: 4 * u),
                    _difficulty(u),
                  ],
                ),
              ),
              GestureDetector(
                key: const ValueKey('card_close'),
                behavior: HitTestBehavior.opaque,
                onTap: onClose,
                child: Semantics(
                  button: true,
                  label: AppText.close,
                  excludeSemantics: true,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(6 * u, 2 * u, 2 * u, 8 * u),
                    child: Text('X', style: PixelUi.text(u, scale: 2, color: PixelUi.lavender)),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 5 * u),
          if (locked)
            PixelFrame(
              unit: u,
              fill: PixelUi.paper,
              padding: EdgeInsets.all(6 * u),
              child: Text(
                finalLockedText!,
                key: const ValueKey('card_locked_text'),
                textAlign: TextAlign.center,
                style: PixelUi.text(u, color: PixelUi.ink, height: 1.2),
              ),
            )
          else if (!level.available)
            PixelFrame(
              unit: u,
              fill: PixelUi.paper,
              padding: EdgeInsets.all(6 * u),
              child: Text(
                AppText.comingSoon,
                key: const ValueKey('card_soon_text'),
                textAlign: TextAlign.center,
                style: PixelUi.text(u, color: PixelUi.ink, height: 1.2),
              ),
            )
          else ...[
            PixelFrame(
              unit: u,
              fill: PixelUi.paper,
              padding: EdgeInsets.all(6 * u),
              child: Text(
                level.introDialog,
                key: const ValueKey('card_dialog'),
                textAlign: TextAlign.center,
                style: PixelUi.text(u, color: PixelUi.ink, height: 1.2),
              ),
            ),
            if (howTo != null) ...[
              SizedBox(height: 5 * u),
              Text(AppText.howToPlay, style: PixelUi.text(u, color: PixelUi.gold)),
              SizedBox(height: 2 * u),
              Text(
                howTo,
                key: const ValueKey('card_tip'),
                style: PixelUi.text(u, color: PixelUi.cream, height: 1.2),
              ),
            ],
          ],
          if (canPlay) ...[
            SizedBox(height: 6 * u),
            Center(
              child: PixelButton(
                key: const ValueKey('card_start'),
                label: AppText.start,
                onPressed: onStart,
                wide: true,
                unit: u,
              ),
            ),
          ],
          if (onCredits != null && canPlay) ...[
            SizedBox(height: 4 * u),
            Center(
              child: PixelButton(
                key: const ValueKey('card_credits'),
                label: AppText.credits,
                onPressed: onCredits!,
                wide: true,
                secondary: true,
                unit: u,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _portrait(double u) {
    if (level.isFinal) {
      return Image.asset(
        'assets/images/map/node_final.png',
        width: 48 * u,
        height: 48 * u,
        fit: BoxFit.fill,
        filterQuality: FilterQuality.none,
      );
    }
    final path = level.bossImage;
    if (path == null) return Icon(Icons.accessibility_new, size: 44 * u, color: PixelUi.lavender);
    return Image.asset(
      path,
      width: 52 * u,
      height: 52 * u,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.none,
      gaplessPlayback: true,
    );
  }

  Widget _difficulty(double u) {
    final pips = difficultyPips(level.difficulty);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            padding: EdgeInsets.only(right: 1 * u),
            child: Container(
              width: 4 * u,
              height: 4 * u,
              color: i < pips ? PixelUi.gold : const Color(0xFF50466E),
            ),
          ),
        SizedBox(width: 3 * u),
        Text(
          difficultyLabel(level.difficulty),
          key: const ValueKey('difficulty_label'),
          style: PixelUi.text(u, color: PixelUi.lavender),
        ),
      ],
    );
  }
}
