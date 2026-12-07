import 'package:flutter/material.dart';

import '../../core/level/level_definition.dart';
import '../../shared/widgets/pixel_ui.dart';
import '../../shared/widgets/star_row.dart';
import 'map_config.dart';

/// Satu node lawan di peta: baris bintang (atau teks kemajuan untuk node terakhir), bingkai dengan potret kepala boss,
/// dan pil nama. Seluruh blok (56 x 67 px logis) adalah area ketuk.
class MapNode extends StatefulWidget {
  const MapNode({
    super.key,
    required this.level,
    required this.unit,
    required this.stars,
    required this.locked,
    required this.pulsing,
    required this.semanticsLabel,
    required this.onTap,
    this.progressText,
  });

  final LevelDefinition level;
  final double unit;
  final int stars;

  /// true = bingkai abu-abu dengan gembok (hanya node terakhir yang belum terbuka).
  final bool locked;

  /// true = cincin berdenyut (belum ditaklukkan).
  final bool pulsing;
  final String semanticsLabel;
  final VoidCallback onTap;

  /// Menggantikan baris bintang (node terakhir: "9/20").
  final String? progressText;

  @override
  State<MapNode> createState() => _MapNodeState();
}

class _MapNodeState extends State<MapNode> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  bool _down = false;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    // Dibuat di sini (bukan lazy) agar dispose() tidak membuat ticker baru saat elemen sudah nonaktif.
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: MapTuning.pulseMs * MapTuning.pulseCycles),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _startPulse();
  }

  @override
  void didUpdateWidget(MapNode oldWidget) {
    super.didUpdateWidget(oldWidget);
    _startPulse();
  }

  void _startPulse() {
    if (widget.pulsing && !_reduceMotion && !_pulse.isAnimating && _pulse.value == 0) {
      _pulse.forward();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _setDown(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  /// Alpha cincin: berdenyut selama [MapTuning.pulseCycles] siklus, lalu tetap redup.
  int _ringAlpha() {
    final t = _pulse.value;
    if (_reduceMotion || t >= 1) return 96;
    final phase = (t * MapTuning.pulseCycles) % 1;
    return (96 + 150 * (1 - (2 * phase - 1).abs())).round();
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.unit;
    final level = widget.level;
    final locked = widget.locked;
    final frame = locked ? 'node_frame_locked' : 'node_frame';
    final portrait = level.isFinal ? 'node_final' : 'node_${level.id}';

    return Semantics(
      button: true,
      label: widget.semanticsLabel,
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey('node_${level.id}'),
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setDown(true),
        onTapUp: (_) => _setDown(false),
        onTapCancel: () => _setDown(false),
        onTap: widget.onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: MapConfig.starsSize * u,
              child: widget.progressText != null
                  ? Center(
                      child: Text(
                        widget.progressText!,
                        key: const ValueKey('final_progress'),
                        style: PixelUi.text(u, color: PixelUi.gold, outline: PixelUi.outline),
                      ),
                    )
                  : StarRow(stars: widget.stars, size: MapConfig.starsSize * u),
            ),
            SizedBox(height: MapConfig.starsGap * u),
            Transform.translate(
              offset: Offset(0, _down ? 2 * u : 0),
              child: SizedBox(
                width: MapConfig.nodeSize * u,
                height: MapConfig.nodeSize * u,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    if (widget.pulsing)
                      Positioned(
                        left: -3 * u,
                        top: -3 * u,
                        right: -3 * u,
                        bottom: -3 * u,
                        child: IgnorePointer(
                          child: AnimatedBuilder(
                            animation: _pulse,
                            builder: (context, _) => DecoratedBox(
                              key: const ValueKey('pulse_ring'),
                              decoration: BoxDecoration(
                                border: Border.all(color: Color.fromARGB(_ringAlpha(), 255, 214, 64), width: 2 * u),
                              ),
                            ),
                          ),
                        ),
                      ),
                    Positioned.fill(
                      child: Image.asset(
                        'assets/images/map/$frame.png',
                        fit: BoxFit.fill,
                        filterQuality: FilterQuality.none,
                      ),
                    ),
                    Positioned(
                      left: 4 * u,
                      top: 4 * u,
                      width: MapConfig.portraitSize * u,
                      height: MapConfig.portraitSize * u,
                      child: Image.asset(
                        'assets/images/map/$portrait.png',
                        fit: BoxFit.fill,
                        filterQuality: FilterQuality.none,
                      ),
                    ),
                    if (locked)
                      Positioned(
                        right: 3 * u,
                        bottom: 3 * u,
                        child: PixelLock(size: 12 * u),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(height: MapConfig.pillGap * u),
            Container(
              width: MapConfig.pillWidth * u,
              height: MapConfig.pillHeight * u,
              alignment: Alignment.center,
              color: const Color(0x99181228),
              child: Text(
                level.shortName,
                maxLines: 1,
                style: PixelUi.text(u, color: PixelUi.cream),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
