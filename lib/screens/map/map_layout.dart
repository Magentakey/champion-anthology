import 'dart:math' as math;
import 'dart:ui';

import 'map_config.dart';

/// Tata letak peta (murni, tanpa widget): koordinat dalam px logis konten peta.
class MapLayout {
  const MapLayout._();

  static MapNodeSpec spec(String id) => MapConfig.nodes[id]!;

  static Offset center(String id) => spec(id).center;

  /// Kotak bingkai node (40 x 40).
  static Rect nodeRect(String id) =>
      Rect.fromCenter(center: center(id), width: MapConfig.nodeSize, height: MapConfig.nodeSize);

  /// Blok ketuk: baris bintang + node + pil nama.
  static Rect blockRect(String id) {
    final node = nodeRect(id);
    final top = node.top - MapConfig.starsGap - MapConfig.starsSize;
    final bottom = node.bottom + MapConfig.pillGap + MapConfig.pillHeight;
    final half = MapConfig.pillWidth / 2;
    return Rect.fromLTRB(node.center.dx - half, top, node.center.dx + half, bottom);
  }

  /// Area ketuk node (sama dengan [blockRect]).
  static Rect hitRect(String id) => blockRect(id);

  static double decorSizeOf(String id) =>
      id == MapConfig.finalId ? MapConfig.finalDecorSize : MapConfig.decorSize;

  static Rect decorRect(String id) {
    final size = decorSizeOf(id);
    return Rect.fromCenter(center: spec(id).decor, width: size, height: size);
  }

  /// Pasangan titik jalur dari node ke node berikutnya menurut [MapConfig.order].
  static List<(Offset, Offset)> pathSegments() => [
        for (var i = 0; i + 1 < MapConfig.order.length; i++)
          (center(MapConfig.order[i]), center(MapConfig.order[i + 1])),
      ];

  /// Offset gulir awal (dp) yang memusatkan node [id] di layar; dijepit ke rentang gulir.
  /// [id] null atau tidak dikenal = 0 (mulai dari atas).
  static double initialOffset({required double viewportHeight, required double u, String? id}) {
    final spec = id == null ? null : MapConfig.nodes[id];
    if (spec == null) return 0;
    final maxOffset = math.max(0.0, MapConfig.contentHeight * u - viewportHeight);
    final target = spec.center.dy * u - viewportHeight / 2;
    return target.clamp(0.0, maxOffset).toDouble();
  }
}
