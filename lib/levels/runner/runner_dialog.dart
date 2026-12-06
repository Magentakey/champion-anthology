import '../../core/level/star_calculator.dart';
import 'runner_config.dart';

/// Dialog Dash the Sprinter. Edit / tambah kalimat di sini; tidak perlu ubah kode lain.
/// Font piksel hanya punya huruf besar, angka, dan tanda baca dasar (. , ! ? : - / ( ) ' " % + = *).
class RunnerDialog {
  const RunnerDialog._();

  static const String intro = 'Kamu pikir bisa mengejarku? Lari!';

  static const String tip =
      'Geser kiri atau kanan untuk pindah jalur, geser atas untuk melompat pagar, dan geser bawah untuk '
      'merunduk di bawah palang. Peti harus dihindari lewat pindah jalur. Nyawa habis = step gagal.';

  /// Kata di banner step: "LARI 1", "LARI 2", "LARI 3".
  static const String bannerWord = 'LARI';

  /// Label di bilah atas, mis. "Ronde 2/3".
  static String roundLabel(int step) => 'Ronde $step/${StarCalculator.totalSteps}';

  /// Judul kecil di banner, mis. "3 jalur".
  static String lanesLabel(int step) => '${runnerLanesOf(step)} jalur';

  /// Baris catatan di banner, mis. "30 rintangan".
  static String rowsLabel(int step) => '${runnerRowsOf(step)} rintangan';

  /// Label nyawa dan bar kemajuan di layar.
  static const String livesLabel = 'Nyawa';
  static const String progressLabel = 'Finis';

  /// Petunjuk gerakan di banner Step 1 (ikon panah kecil di sampingnya).
  static const String swipeHint = 'Geser: kiri kanan atas bawah';

  /// Hitung mundur: angka 3, 2, 1 lalu kata mulai.
  static const String go = 'LARI!';

  /// Hasil satu step di layar.
  static const String passed = 'LULUS!';
  static const String failed = 'GAGAL';

  /// Pembuka tiap step (indeks = step - 1).
  static const List<String> stepIntro = [
    'Pemanasan. Tiga jalur saja.',
    'Empat jalur. Ada palang!',
    'Lima jalur. Jangan kedipkan mata.',
  ];

  /// Saat pemain lulus satu step (indeks = step - 1).
  static const List<List<String>> win = [
    [
      'Hmm, kakimu lumayan cepat!',
      'Itu baru pemanasan!',
    ],
    [
      'Hebat! Refleksmu bagus!',
      'Jangan bangga dulu, kawan!',
    ],
    [
      'Mustahil! Kau menyusulku?!',
      'Kau memang pelari sejati!',
    ],
  ];

  /// Saat pemain gagal satu step (indeks = step - 1).
  static const List<List<String>> lose = [
    [
      'Tersandung di jalur pertama? Hahaha!',
      'Lihat ke depan, kawan!',
    ],
    [
      'Palangnya terlalu rendah untukmu!',
      'Kakimu terlalu lambat, hahaha!',
    ],
    [
      'Hampir! Tapi belum cukup cepat!',
      'Lima jalur belum menerimamu!',
    ],
  ];

  /// Saat pemain menghindar beruntun (minimal 3 variasi).
  static const List<String> dodgeReact = [
    'Hmm, kau gesit juga!',
    'Bagus, terus lari!',
    'Lincah sekali!',
  ];

  /// Saat pemain menabrak (minimal 3 variasi).
  static const List<String> hitReact = [
    'Aduh! Hahaha, awas depan!',
    'Itu pasti sakit!',
    'Tabrakan! Lihat jalurmu!',
  ];

  /// Saat nyawa tinggal satu (minimal 2 variasi).
  static const List<String> lastLifeReact = [
    'Tinggal satu nyawa, kawan!',
    'Hati-hati, jangan sampai habis!',
  ];

  /// Saat step selesai tanpa satu pun tabrakan (minimal 2 variasi).
  static const List<String> cleanReact = [
    'Tanpa lecet sedikit pun?!',
    'Lari yang bersih sekali!',
  ];

  /// Layar hasil. Indeks = bintang yang didapat (0..3).
  static const List<List<String>> resultByStars = [
    [
      'Belum juga setengah jalan sudah tumbang! Hahaha!',
      'Latih kakimu dulu, kawan!',
    ],
    [
      'Satu step lulus. Itu cuma pemanasan!',
      'Jalurku terlalu panjang untukmu!',
    ],
    [
      'Hampir! Tinggal lima jalur lagi!',
      'Step terakhir menunggumu, sayang sekali!',
    ],
    [
      'Tiga step tanpa menyerah?! Mustahil!',
      'Baiklah... lintasan ini milikmu, juara!',
    ],
  ];
}
