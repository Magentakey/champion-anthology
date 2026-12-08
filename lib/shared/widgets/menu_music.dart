import 'package:flutter/widgets.dart';

import '../../core/audio/audio_service.dart';

/// Memastikan musik latar menu/peta menyala selama layar ini tampil. Lagu yang sama tidak dimulai ulang saat
/// berpindah antara menu, cerita, dan peta. Game dan Remix menghentikannya sendiri saat dimulai.
class MenuMusic extends StatefulWidget {
  const MenuMusic({super.key, required this.child});

  final Widget child;

  @override
  State<MenuMusic> createState() => _MenuMusicState();
}

class _MenuMusicState extends State<MenuMusic> {
  @override
  void initState() {
    super.initState();
    AudioService.instance.ensureBgm(AudioService.menuBgm);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
