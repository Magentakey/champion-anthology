import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/widgets/fake_ad.dart';

/// Penayang iklan. Saat ini hanya iklan tiruan ([FakeAdService]) untuk demo; SDK iklan sungguhan cukup
/// mengimplementasikan antarmuka ini dan menggantikan [adServiceProvider].
abstract class AdService {
  /// Iklan layar penuh yang bisa dilewati pemain. Selesai saat ditutup.
  Future<void> showInterstitial(BuildContext context);

  /// Iklan berhadiah: true bila pemain menontonnya sampai habis (berhak atas hadiah), false bila dilewati.
  Future<bool> showRewarded(BuildContext context);
}

/// Iklan tiruan: layar bertuliskan IKLAN dengan hitung mundur dan tombol lewati.
class FakeAdService implements AdService {
  const FakeAdService({this.seconds = FakeAdConfig.seconds, this.skipAfterSeconds = FakeAdConfig.skipAfterSeconds});

  final int seconds;
  final int skipAfterSeconds;

  @override
  Future<void> showInterstitial(BuildContext context) =>
      showFakeAd(context, rewarded: false, seconds: seconds, skipAfterSeconds: skipAfterSeconds);

  @override
  Future<bool> showRewarded(BuildContext context) =>
      showFakeAd(context, rewarded: true, seconds: seconds, skipAfterSeconds: skipAfterSeconds);
}

final adServiceProvider = Provider<AdService>((ref) => const FakeAdService());

/// Pengatur jadwal interstitial: menghitung detik bermain (bukan saat dijeda atau di menu) dan menyatakan iklan
/// jatuh tempo setelah [intervalSeconds]. Iklan hanya boleh tampil di jeda alami (layar hasil level), jadi
/// penjadwal ini hanya menjawab "sudah waktunya?"; pemanggil yang menentukan saat menampilkannya.
class AdScheduler {
  AdScheduler({this.intervalSeconds = defaultIntervalSeconds});

  /// Iklan interstitial muncul tiap 3 menit waktu bermain.
  static const defaultIntervalSeconds = 180;

  final int intervalSeconds;
  int _played = 0;

  int get playedSeconds => _played;
  bool get due => _played >= intervalSeconds;

  void addSeconds(int seconds) => _played += seconds;

  /// Dipanggil setelah iklan tampil: hitungan mulai dari nol lagi.
  void markShown() => _played = 0;
}

/// Satu penjadwal untuk seluruh sesi aplikasi, supaya pindah level atau jalur tidak mengulang hitungan.
final adSchedulerProvider = Provider<AdScheduler>((ref) => AdScheduler());

/// Banner tiruan di peta. Matikan lewat konstanta ini bila tidak diperlukan.
const bool kShowBannerAds = true;
