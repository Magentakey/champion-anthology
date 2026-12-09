import '../../core/level/star_calculator.dart';
import 'reflex_config.dart';

/// Dialog Tika the Tapper. Edit / tambah kalimat di sini; tidak perlu ubah kode lain.
/// Font piksel hanya punya huruf besar, angka, dan tanda baca dasar (. , ! ? : - / ( ) ' " % + = *).
class ReflexDialog {
  const ReflexDialog._();

  static const String intro = 'Halo! Jarimu cepat? Ketuk semua targetnya sebelum hilang!';

  static const String tip =
      'Ketuk target yang muncul sebelum waktunya habis. Target yang lolos mengurangi nyawa. '
      'Awas bom hitam bertanda X: jangan diketuk!';

  /// Judul kecil di banner step, tiap step (indeks = step - 1).
  static String noteFor(int step) => '${reflexStepConfig(step).hits} target';

  /// Pembuka tiap step (indeks = step - 1).
  static const List<String> stepIntro = [
    'Pemanasan dulu. Satu-satu saja!',
    'Dua sekaligus sekarang. Awas lengah!',
    'Tiga sekaligus, dan ada bom! Fokus!',
  ];

  /// Saat pemain mengetuk target.
  static const List<String> hit = ['Cepat juga!', 'Hmm, lumayan!', 'Kena!', 'Jarimu gesit!'];

  /// Saat target lolos.
  static const List<String> miss = ['Terlambat!', 'Lolos, lho!', 'Kurang cepat!'];

  /// Saat pemain mengetuk bom.
  static const List<String> decoy = ['Itu bom! Hehe!', 'Jangan ketuk yang hitam!', 'Booom!'];

  /// Kalimat Tika di layar hasil menurut jumlah bintang (indeks = 0..[StarCalculator.totalSteps]).
  static const List<List<String>> resultByStars = [
    ['Belum pemanasan sudah kalah? Ayo lagi!'],
    ['Baru satu step. Jarimu masih kaku!'],
    ['Hampir! Tinggal selangkah lagi.'],
    ['Luar biasa! Jarimu secepat kilat!'],
  ];
}
