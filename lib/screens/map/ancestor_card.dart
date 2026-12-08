import 'package:flutter/material.dart';

import '../../app/strings.dart';
import '../../core/level/level_definition.dart';
import '../../shared/widgets/pixel_ui.dart';
import 'opponent_card.dart';

/// Kartu lawan setelah Remix 3 bintang: dua slide, Ancestor di depan lalu juara aslinya ([OpponentCard]).
/// Digeser dengan tombol < >, titik, atau usapan horizontal.
class AncestorSlideCard extends StatefulWidget {
  const AncestorSlideCard({
    super.key,
    required this.level,
    required this.unit,
    required this.stars,
    required this.finalLockedText,
    required this.bestLevel,
    required this.onStart,
    required this.onStartAncestor,
    required this.onClose,
    this.onCredits,
  });

  final LevelDefinition level;
  final double unit;
  final int stars;
  final String? finalLockedText;

  /// Level Ancestor yang sedang/terakhir dimainkan di jalur ini (minimal 1).
  final int bestLevel;
  final VoidCallback onStart;
  final VoidCallback onStartAncestor;
  final VoidCallback onClose;

  /// Tombol Kredit (hanya kartu Grandmaster setelah 3 bintang).
  final VoidCallback? onCredits;

  @override
  State<AncestorSlideCard> createState() => _AncestorSlideCardState();
}

class _AncestorSlideCardState extends State<AncestorSlideCard> {
  /// 0 = Ancestor (utama), 1 = juara asli.
  int _slide = 0;

  void _go(int slide) => setState(() => _slide = slide.clamp(0, 1).toInt());

  @override
  Widget build(BuildContext context) {
    final u = widget.unit;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragEnd: (details) {
        final v = details.primaryVelocity ?? 0;
        if (v < -200) _go(1);
        if (v > 200) _go(0);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_slide == 0)
            AncestorPanel(
              level: widget.level,
              unit: u,
              bestLevel: widget.bestLevel,
              onStart: widget.onStartAncestor,
              onClose: widget.onClose,
              onCredits: widget.onCredits,
            )
          else
            OpponentCard(
              level: widget.level,
              unit: u,
              stars: widget.stars,
              finalLockedText: widget.finalLockedText,
              onStart: widget.onStart,
              onClose: widget.onClose,
              onCredits: widget.onCredits,
            ),
          SizedBox(height: 4 * u),
          _pager(u),
        ],
      ),
    );
  }

  Widget _pager(double u) {
    Widget arrow(String label, Key key, bool enabled, VoidCallback onTap) => GestureDetector(
          key: key,
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 8 * u, vertical: 2 * u),
            child: Text(label, style: PixelUi.text(u, scale: 2, color: enabled ? PixelUi.gold : const Color(0xFF50466E))),
          ),
        );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        arrow(AppText.slidePrev, const ValueKey('slide_prev'), _slide > 0, () => _go(0)),
        for (var i = 0; i < 2; i++)
          Container(
            key: ValueKey('slide_dot_$i'),
            width: 5 * u,
            height: 5 * u,
            margin: EdgeInsets.symmetric(horizontal: 2 * u),
            color: i == _slide ? PixelUi.gold : const Color(0xFF50466E),
          ),
        arrow(AppText.slideNext, const ValueKey('slide_next'), _slide < 1, () => _go(1)),
      ],
    );
  }
}

/// Slide Ancestor: gambar jubah hitam, level tertinggi, dan tombol Mulai.
class AncestorPanel extends StatelessWidget {
  const AncestorPanel({
    super.key,
    required this.level,
    required this.unit,
    required this.bestLevel,
    required this.onStart,
    required this.onClose,
    this.onCredits,
  });

  final LevelDefinition level;
  final double unit;
  final int bestLevel;
  final VoidCallback onStart;
  final VoidCallback onClose;
  final VoidCallback? onCredits;

  @override
  Widget build(BuildContext context) {
    final u = unit;
    final name = level.isRemix ? AppText.ancestorRemixName : AppText.ancestorName;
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
                  child: Center(
                    child: Image.asset(
                      'assets/images/ancestor/boss_idle.png',
                      width: 52 * u,
                      height: 52 * u,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.none,
                      gaplessPlayback: true,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 6 * u),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      key: const ValueKey('ancestor_card_name'),
                      style: PixelUi.text(u, scale: level.isRemix ? 1 : 2, color: PixelUi.gold, outline: PixelUi.goldOutline),
                    ),
                    SizedBox(height: 4 * u),
                    Text(level.shortName, style: PixelUi.text(u, color: PixelUi.lavender)),
                    SizedBox(height: 4 * u),
                    Text(
                      AppText.ancestorBest(bestLevel),
                      key: const ValueKey('ancestor_card_best'),
                      style: PixelUi.text(u, color: PixelUi.cream),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                key: const ValueKey('ancestor_card_close'),
                behavior: HitTestBehavior.opaque,
                onTap: onClose,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(6 * u, 2 * u, 2 * u, 8 * u),
                  child: Text('X', style: PixelUi.text(u, scale: 2, color: PixelUi.lavender)),
                ),
              ),
            ],
          ),
          SizedBox(height: 5 * u),
          PixelFrame(
            unit: u,
            fill: PixelUi.paper,
            padding: EdgeInsets.all(6 * u),
            child: Text(
              AppText.ancestorIntro,
              textAlign: TextAlign.center,
              style: PixelUi.text(u, color: PixelUi.ink, height: 1.2),
            ),
          ),
          SizedBox(height: 5 * u),
          Text(AppText.howToPlay, style: PixelUi.text(u, color: PixelUi.gold)),
          SizedBox(height: 2 * u),
          Text(AppText.ancestorTip, style: PixelUi.text(u, color: PixelUi.cream, height: 1.2)),
          SizedBox(height: 6 * u),
          Center(
            child: PixelButton(
              key: const ValueKey('ancestor_start'),
              label: AppText.start,
              onPressed: onStart,
              wide: true,
              unit: u,
            ),
          ),
          if (onCredits != null) ...[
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
}
