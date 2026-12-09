import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/strings.dart';
import '../shared/widgets/pixel_ui.dart';
import 'credits_data.dart';

/// Layar kredit: daftar bergulir otomatis dari bawah ke atas. Pengguna boleh menggulir sendiri; setelah berhenti
/// menyentuh, gulir otomatis menyala lagi dari posisi itu. Setelah sampai paling bawah, kredit mengulang dari atas.
/// Tombol Kembali menuju [backRoute] (menu utama atau peta, tergantung asal pembukaan).
class CreditsScreen extends StatefulWidget {
  const CreditsScreen({super.key, this.backRoute = '/', this.sections = credits, this.scrollSeconds = 28});

  final String backRoute;
  final List<CreditSection> sections;

  /// Lama gulir otomatis dari awal sampai akhir (detik).
  final int scrollSeconds;

  @override
  State<CreditsScreen> createState() => _CreditsScreenState();
}

class _CreditsScreenState extends State<CreditsScreen> {
  final ScrollController _controller = ScrollController();
  Timer? _resumeTimer;

  /// Jeda sebelum gulir otomatis menyala lagi (setelah pengguna selesai menggulir atau kredit sampai bawah).
  static const Duration resumeDelay = Duration(milliseconds: 1500);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _autoScroll());
  }

  /// Gulir otomatis dari posisi sekarang ke bawah dengan kecepatan tetap (total [CreditsScreen.scrollSeconds]).
  /// Bila sudah di paling bawah, mulai lagi dari atas.
  void _autoScroll() {
    if (!mounted || !_controller.hasClients) return;
    final max = _controller.position.maxScrollExtent;
    if (max <= 0) return;
    if (_controller.offset >= max - 1) _controller.jumpTo(0);
    final remaining = max - _controller.offset;
    final ms = (widget.scrollSeconds * 1000 * remaining / max).round().clamp(1, 1 << 30);
    _controller.animateTo(max, duration: Duration(milliseconds: ms), curve: Curves.linear).then((_) {
      if (mounted) _scheduleResume();
    });
  }

  void _scheduleResume() {
    _resumeTimer?.cancel();
    _resumeTimer = Timer(resumeDelay, _autoScroll);
  }

  /// Pengguna mulai menggulir: hentikan gulir otomatis; saat gulir berhenti (setelah jari lepas, dengan atau tanpa
  /// luncuran), nyalakan lagi.
  bool _onScroll(ScrollNotification n) {
    if (n is ScrollStartNotification && n.dragDetails != null) {
      _resumeTimer?.cancel(); // seretan pengguna otomatis menggantikan animasi gulir yang sedang jalan
    } else if (n is ScrollEndNotification && n.depth == 0) {
      _scheduleResume();
    }
    return false;
  }

  @override
  void dispose() {
    _resumeTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _back() => context.go(widget.backRoute);

  @override
  Widget build(BuildContext context) {
    final sections = [for (final s in widget.sections) if (s.lines.isNotEmpty) s];
    return Scaffold(
      backgroundColor: PixelUi.night,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) {
            final u = PixelUi.unitFor(Size(c.maxWidth, c.maxHeight));
            return Column(
              children: [
                Expanded(
                  child: NotificationListener<ScrollNotification>(
                    onNotification: _onScroll,
                    child: SingleChildScrollView(
                    key: const ValueKey('credits_scroll'),
                    controller: _controller,
                    child: Center(
                      child: SizedBox(
                        width: PixelUi.gridWidth * u,
                        child: Column(
                          children: [
                            SizedBox(height: PixelUi.gridHeight * u * 0.5),
                            for (final section in sections) ...[
                              Text(
                                section.title,
                                key: ValueKey('credit_title_${section.title}'),
                                textAlign: TextAlign.center,
                                style: PixelUi.text(
                                  u,
                                  scale: 2,
                                  color: const Color(0xFFFFD640),
                                  outline: PixelUi.dark,
                                  shadow: const Color(0xFF961E32),
                                ),
                              ),
                              SizedBox(height: 6 * u),
                              for (final line in section.lines)
                                Padding(
                                  padding: EdgeInsets.only(bottom: 3 * u),
                                  child: Text(
                                    line,
                                    textAlign: TextAlign.center,
                                    style: PixelUi.text(u, color: PixelUi.cream),
                                  ),
                                ),
                              SizedBox(height: 26 * u),
                            ],
                            SizedBox(height: PixelUi.gridHeight * u * 0.4),
                          ],
                        ),
                      ),
                    ),
                  ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 6 * u),
                  child: PixelButton(label: AppText.creditsBack, onPressed: _back, secondary: true, unit: u),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
