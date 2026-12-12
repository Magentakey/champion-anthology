import 'dart:ui';

/// Semua angka peta pilih lawan ada di sini (px logis pada kisi 240 lebar; dikali u saat ditampilkan).
class MapNodeSpec {
  const MapNodeSpec(this.center, this.decor);

  /// Pusat node lawan di dalam konten peta.
  final Offset center;

  /// Pusat sprite dekorasi lawan (sisi seberang node, y sama; untuk node terakhir: kastil di belakang node).
  final Offset decor;
}

class MapConfig {
  const MapConfig._();

  /// Id node lawan terakhir (entri registri `isFinal`).
  static const String finalId = 'final';

  /// Total bintang minimum yang membuka lawan terakhir.
  static const int finalStarsRequired = 27;

  // Ukuran konten peta (px logis).
  static const double contentWidth = 240;
  static const double contentHeight = 1080;
  static const double barHeight = 34;

  // Anatomi node.
  static const double nodeSize = 40;
  static const double portraitSize = 32;
  static const double decorSize = 48;
  static const double finalDecorSize = 64;
  static const double starsSize = 9;
  static const double starsGap = 3;
  static const double pillHeight = 12;
  static const double pillGap = 3;
  static const double pillWidth = 56;

  // Panel peringkat di samping node (menggantikan dekorasi bila Ancestor terbuka).
  static const double panelWidth = 108;
  static const double panelHeight = 52;
  static const double finalPanelWidth = 84;

  /// Jarak dasar antar node (hanya untuk dokumentasi dan tes; posisi sebenarnya ada di [nodes]).
  static const double nodeSpacingY = 104;

  /// Urutan jalur dari atas ke bawah (urutan rilis; bukan urutan wajib bermain).
  static const List<String> order = [
    'fight',
    'genius',
    'maze',
    'cooking',
    'archery',
    'gambler',
    'rhythm',
    'memory',
    'runner',
    finalId,
  ];

  static const Map<String, MapNodeSpec> nodes = {
    'fight': MapNodeSpec(Offset(72, 70), Offset(168, 70)),
    'genius': MapNodeSpec(Offset(168, 174), Offset(72, 174)),
    'maze': MapNodeSpec(Offset(72, 278), Offset(168, 278)),
    'cooking': MapNodeSpec(Offset(168, 382), Offset(72, 382)),
    'archery': MapNodeSpec(Offset(72, 486), Offset(168, 486)),
    'gambler': MapNodeSpec(Offset(168, 590), Offset(72, 590)),
    'rhythm': MapNodeSpec(Offset(72, 694), Offset(168, 694)),
    'memory': MapNodeSpec(Offset(168, 798), Offset(72, 798)),
    'runner': MapNodeSpec(Offset(72, 902), Offset(168, 902)),
    finalId: MapNodeSpec(Offset(120, 1006), Offset(120, 1000)),
  };
}

/// Angka tampilan dan animasi peta.
class MapTuning {
  const MapTuning._();

  /// Lama kartu lawan naik (ms).
  static const int cardSlideMs = 120;

  /// Periode denyut cincin node yang belum ditaklukkan (ms).
  static const int pulseMs = 1000;

  /// Berapa kali cincin berdenyut sejak layar dibuka; sesudahnya cincin tetap redup (animasi tidak berjalan terus).
  static const int pulseCycles = 4;

  /// Kegelapan latar saat kartu terbuka (alpha 0 sampai 255; 128 = 50%).
  static const int scrimAlpha = 128;

  /// Tinggi kartu (px logis) dan batas tingginya terhadap layar (persen).
  static const double cardHeight = 220;
  static const int cardMaxPercent = 75;

  /// Jalur putus-putus (px logis).
  static const double pathWidth = 6;
  static const double pathDash = 8;
  static const double pathGap = 6;

  /// Penunjuk gulir (px logis).
  static const double thumbWidth = 3;
  static const double thumbMinHeight = 16;
}
