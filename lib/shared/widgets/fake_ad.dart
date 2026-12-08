import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/strings.dart';
import 'pixel_ui.dart';

/// Nilai bawaan iklan tiruan.
class FakeAdConfig {
  const FakeAdConfig._();

  /// Lama iklan (detik) dan kapan tombol lewati muncul.
  static const int seconds = 5;
  static const int skipAfterSeconds = 3;
  static const double bannerHeight = 44;
}

/// Menampilkan iklan tiruan layar penuh. Mengembalikan true bila hitung mundur habis (ditonton sampai selesai),
/// false bila pemain melewatinya. Untuk iklan berhadiah, hanya true yang berhak atas hadiah.
Future<bool> showFakeAd(
  BuildContext context, {
  required bool rewarded,
  int seconds = FakeAdConfig.seconds,
  int skipAfterSeconds = FakeAdConfig.skipAfterSeconds,
}) async {
  final done = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    useSafeArea: false,
    builder: (_) => PopScope(
      canPop: false,
      child: _FakeAdView(rewarded: rewarded, seconds: seconds, skipAfterSeconds: skipAfterSeconds),
    ),
  );
  return done ?? false;
}

class _FakeAdView extends StatefulWidget {
  const _FakeAdView({required this.rewarded, required this.seconds, required this.skipAfterSeconds});

  final bool rewarded;
  final int seconds;
  final int skipAfterSeconds;

  @override
  State<_FakeAdView> createState() => _FakeAdViewState();
}

class _FakeAdViewState extends State<_FakeAdView> {
  Timer? _timer;
  int _elapsed = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _elapsed++);
      if (_elapsed >= widget.seconds) {
        _timer?.cancel();
        Navigator.of(context).pop(true);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final u = PixelUi.overlayUnit(context);
    final left = (widget.seconds - _elapsed).clamp(0, widget.seconds).toInt();
    final canSkip = _elapsed >= widget.skipAfterSeconds;
    return Material(
      color: const Color(0xFF161228),
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppText.adTitle,
                key: const ValueKey('ad_title'),
                style: PixelUi.text(u, scale: 3, color: PixelUi.gold, outline: PixelUi.goldOutline, shadow: PixelUi.dark),
              ),
              SizedBox(height: 6 * u),
              Text(AppText.adFake, style: PixelUi.text(u, color: PixelUi.lavender)),
              SizedBox(height: 10 * u),
              Text(
                widget.rewarded ? AppText.adRewardedHint : AppText.adInterstitialHint,
                textAlign: TextAlign.center,
                style: PixelUi.text(u, color: PixelUi.cream, height: 1.3),
              ),
              SizedBox(height: 10 * u),
              Text(
                AppText.adCountdown(left),
                key: const ValueKey('ad_countdown'),
                style: PixelUi.text(u, scale: 2, color: PixelUi.cream),
              ),
              SizedBox(height: 12 * u),
              if (canSkip)
                PixelButton(
                  key: const ValueKey('ad_skip'),
                  label: widget.rewarded ? AppText.adSkipNoReward : AppText.adSkip,
                  onPressed: () {
                    _timer?.cancel();
                    Navigator.of(context).pop(false);
                  },
                  secondary: true,
                  unit: u,
                )
              else
                SizedBox(height: 20 * u),
            ],
          ),
        ),
      ),
    );
  }
}

/// Banner iklan tiruan (tinggi tetap) untuk dasar layar peta.
class FakeBannerAd extends StatelessWidget {
  const FakeBannerAd({super.key});

  @override
  Widget build(BuildContext context) {
    final u = PixelUi.overlayUnit(context);
    return Container(
      key: const ValueKey('banner_ad'),
      height: FakeAdConfig.bannerHeight,
      width: double.infinity,
      color: const Color(0xFF241C3F),
      alignment: Alignment.center,
      child: Text(AppText.adBanner, style: PixelUi.text(u, color: PixelUi.lavender)),
    );
  }
}
