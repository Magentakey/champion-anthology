/// Semua teks antarmuka di satu tempat (bahasa Indonesia).
/// Ingin ganti bahasa atau gaya? Cukup ubah file ini.
class AppText {
  const AppText._();

  static const gameTitle = 'The World in\nMy Hands!';

  // Menu utama
  static const play = 'Main';
  static const quit = 'Keluar';

  // Storyboard
  static const storySkip = 'Lewati';
  static const storyTapHint = 'Ketuk layar untuk lanjut';
  static const storyContinue = 'Lanjut';

  // Navigasi umum
  static const back = '< Kembali';
  static const backButton = 'Kembali';
  static const start = 'Mulai';

  // Peta pilih lawan
  static const mapTitle = 'Peta';
  static const close = 'Tutup';
  static const howToPlay = 'Cara main';
  static const difficultyEasy = 'Mudah';
  static const difficultyMedium = 'Sedang';
  static const difficultyHard = 'Sulit';
  static const comingSoon = 'Segera hadir';
  static const levelUnavailable = 'Level belum tersedia';
  static String needStars(int needed, int have) => 'Butuh $needed bintang (punya $have)';
  static String nodeSemantics(String name, int stars, String difficulty) =>
      '$name, $stars dari 3 bintang, $difficulty';
  static String finalLockedSemantics(int needed) => 'Lawan terakhir, terkunci, butuh $needed bintang';
  static const finalSemantics = 'Lawan terakhir, segera hadir';

  // Pause & hasil
  static const paused = 'Jeda';
  static const resume = 'Lanjut';
  static const restart = 'Ulangi';
  static const exit = 'Keluar';
  static const soundOn = 'Suara: Nyala';
  static const soundOff = 'Suara: Mati';
  static const perfectClear = 'Sempurna!';
  static const toLevelSelect = 'Peta';
  static String lostAtStep(int step, [String label = 'Step']) => 'Kalah di $label $step';
}
