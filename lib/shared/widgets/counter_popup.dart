import 'dart:async';

import 'package:flutter/material.dart';

import 'pixel_ui.dart';

/// Pop up kecil di tengah atas layar (mis. "Remix 3/9", "Level 12"): tampil [seconds] detik lalu hilang sendiri
/// agar tidak menghalangi permainan. Tidak menangkap sentuhan.
class CounterPopup extends StatefulWidget {
  const CounterPopup({super.key, required this.text, required this.seconds, this.textKey});

  final String text;
  final int seconds;

  /// Kunci pada teksnya (dipakai tes).
  final Key? textKey;

  @override
  State<CounterPopup> createState() => _CounterPopupState();
}

class _CounterPopupState extends State<CounterPopup> {
  Timer? _timer;
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    _timer = Timer(Duration(seconds: widget.seconds), () {
      if (mounted) setState(() => _visible = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();
    final u = PixelUi.overlayUnit(context);
    return IgnorePointer(
      child: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: EdgeInsets.only(top: 4 * u),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 4 * u, vertical: 2 * u),
              color: const Color(0x99181228),
              child: Text(
                widget.text,
                key: widget.textKey,
                style: PixelUi.text(u, color: PixelUi.gold),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
