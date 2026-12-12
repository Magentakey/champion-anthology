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
  static const endingButton = 'Akhir cerita';
  static const credits = 'Kredit';
  static const creditsBack = 'Kembali';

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
  static String finalSemantics(int stars) => 'Grandmaster, lawan terakhir, bonus $stars dari 3 bintang';

  // Remix Grandmaster
  static String remixTitle(int index, int total) => 'Remix $index/$total';
  static const remixPass = 'Lulus!';
  static const remixFail = 'Gagal';
  static String remixNext(String name) => 'Berikutnya: $name';
  static const remixDone = 'Remix selesai';
  static String remixSummary(int clears, int total) => 'Lulus $clears dari $total remix';
  static const remixLines = <String>[
    'Belum waktunya, penantang.',
    'Lumayan. Tapi tahta ini belum milikmu.',
    'Hebat. Tinggal selangkah lagi.',
    'Mustahil... Tahta ini sekarang milikmu.',
  ];

  // Mode Ancestor (tanpa batas)
  static const ancestorName = 'Ancestor';
  static const ancestorRemixName = 'Ancestor Remix';
  static String ancestorLevel(int n) => 'Level $n';
  static String ancestorBest(int n) => 'Level tertinggi: $n';
  static const ancestorIntro = 'Kami para juara terdahulu.\nJumlah kami tak berujung.';
  static const ancestorTip =
      'Tanpa batas: level naik terus dan kesulitan acak. Gagal? Ulangi level yang sama. Hanya level tertinggi yang dicatat.';
  static const ancestorPass = 'Level lulus!';
  static const ancestorFail = 'Gagal';
  static const ancestorRetry = 'Coba lagi';
  static const ancestorSkipAd = 'Lewati (iklan)';
  static const ancestorSlideChampion = 'Juara';
  static const ancestorSlideAncestor = 'Ancestor';
  // Papan peringkat
  static const leaderboardTitle = 'PERINGKAT';
  static const leaderboardYou = 'KAMU';
  static const leaderboardColLevel = 'LEVEL';
  static String leaderboardRank(int n) => '#$n';
  static String leaderboardPage(int page, int total) => '$page/$total';
  static String leaderboardSemantics(String name) => 'Peringkat Ancestor $name';
  static const slidePrev = '<';
  static const slideNext = '>';

  // Iklan tiruan
  static const adTitle = 'IKLAN';
  static const adFake = '(iklan tiruan untuk demo)';
  static const adInterstitialHint = 'Iklan ini bisa dilewati\nsetelah beberapa detik.';
  static const adRewardedHint = 'Tonton sampai habis\nuntuk melewati level.';
  static String adCountdown(int seconds) => 'Selesai dalam $seconds';
  static const adSkip = 'Lewati';
  static const adSkipNoReward = 'Lewati (batal)';
  static const adBanner = 'IKLAN BANNER';

  // Pause & hasil
  static const paused = 'Jeda';
  static const resume = 'Lanjut';
  static const restart = 'Ulangi';
  static const exit = 'Keluar';
  static const settings = 'Atur';
  static const settingsTitle = 'PENGATURAN';
  static const musicVolume = 'Musik';
  static const sfxVolume = 'Efek';
  static const soundOn = 'Suara: Nyala';
  static const soundOff = 'Suara: Mati';
  static const perfectClear = 'Sempurna!';
  static const toLevelSelect = 'Peta';
  static String lostAtStep(int step, [String label = 'Step']) => 'Kalah di $label $step';
}
