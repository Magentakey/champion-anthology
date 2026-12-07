/// Konfigurasi Level 9 (Dash the Sprinter): lari tampak atas, tiga step.
///
/// Berkas ini hanya memuat angka bulat tetap (tanpa angka pecahan): jumlah jalur, jumlah baris rintangan, kecepatan
/// tampilan, jarak waktu minimum antar baris, nyawa, dan komposisi rintangan. Tidak ada kesulitan dinamis; lintasan
/// diacak baru tiap percobaan, tetapi aturan dan angkanya selalu sama. Tes `runner_config_test.dart` memastikan
/// tidak ada angka desimal di berkas ini. Ukuran tata letak ada di `runner_stage.dart`.
library;

import '../../core/level/remix_mode.dart';

/// Jumlah jalur tiap step (indeks = step - 1).
const List<int> runnerLanes = [3, 4, 5];

/// Jumlah baris rintangan tiap step.
const List<int> runnerRows = [30, 40, 50];

/// Kecepatan tampilan (satuan per detik) di awal dan di akhir lintasan; naik linear terhadap waktu.
const List<int> runnerSpeedStart = [8, 10, 12];
const List<int> runnerSpeedEnd = [10, 13, 16];

/// Jarak waktu minimum (ms) antara dua baris berturut-turut (dari ketukan terakhir baris lama).
const List<int> runnerMinGapMs = [1000, 900, 800];

/// Nyawa awal tiap step. Dipulihkan penuh di awal tiap step, tidak dipulihkan di tengah step.
const List<int> runnerLives = [3, 3, 2];

/// Pergeseran jalur terjauh yang dituntut antar baris berturut-turut.
const List<int> runnerMaxShift = [1, 1, 2];

/// Urutan jenis baris untuk tabel bobot di bawah.
enum RunnerKind { fenceOne, fenceAll, crateOne, crateTwo, barOne, barAll, crateChain }

/// Bobot undian jenis baris (persen, jumlah tiap step = 100), urut seperti [RunnerKind].
const List<List<int>> runnerKindWeights = [
  [35, 15, 50, 0, 0, 0, 0],
  [25, 15, 25, 10, 15, 10, 0],
  [15, 10, 15, 15, 15, 10, 20],
];

/// Jumlah jalur pada [step] (1..3); di luar rentang dipotong ke ujung.
int runnerLanesOf(int step) => RemixMode.active ? runnerRemixLanes : runnerLanes[_index(step)];

/// Jumlah baris rintangan pada [step].
int runnerRowsOf(int step) => RemixMode.active ? runnerRemixRows : runnerRows[_index(step)];

/// Kecepatan tampilan awal dan akhir pada [step].
int runnerSpeedStartOf(int step) => RemixMode.active ? runnerRemixSpeedStart : runnerSpeedStart[_index(step)];
int runnerSpeedEndOf(int step) => RemixMode.active ? runnerRemixSpeedEnd : runnerSpeedEnd[_index(step)];

/// Jarak waktu minimum antar baris (ms) pada [step].
int runnerMinGapMsOf(int step) => RemixMode.active ? runnerRemixMinGapMs : runnerMinGapMs[_index(step)];

/// Nyawa awal pada [step].
int runnerLivesOf(int step) => RemixMode.active ? runnerRemixLives : runnerLives[_index(step)];

/// Pergeseran jalur terjauh antar baris pada [step].
int runnerMaxShiftOf(int step) => RemixMode.active ? runnerRemixMaxShift : runnerMaxShift[_index(step)];

/// Bobot jenis baris pada [step].
List<int> runnerWeightsOf(int step) => RemixMode.active ? runnerRemixWeights : runnerKindWeights[_index(step)];

/// Tuning Remix: lima jalur dan rintangan seperti Step 3, tetapi hanya 14 baris.
const int runnerRemixLanes = 5;
const int runnerRemixRows = 14;
const int runnerRemixSpeedStart = 12;
const int runnerRemixSpeedEnd = 16;
const int runnerRemixMinGapMs = 800;
const int runnerRemixLives = 2;
const int runnerRemixMaxShift = 2;
const List<int> runnerRemixWeights = [15, 10, 15, 15, 15, 10, 20];

/// Kerapatan rintangan Remix: jumlah jalur yang TIDAK terkena per jenis baris (lima jalur). Pagar dan palang
/// menyisakan satu jalur lolos tanpa lompat/runduk; Peti tunggal menyisakan dua jalur; Dua Peti menyisakan satu;
/// Peti Beruntun menutup dua jalur dua kali. Makin kecil angkanya makin rapat.
const int runnerRemixFreePerFenceBar = 1;
const int runnerRemixFreePerCrate = 2;
const int runnerRemixFreePerCrateTwo = 1;
const int runnerRemixChainWidth = 2;

/// Jumlah jalur terbanyak (Step 3).
const int runnerMaxLanes = 5;

int _index(int step) => step.clamp(1, runnerLanes.length).toInt() - 1;

/// Durasi dan jarak tetap (milidetik atau piksel logis). Semua nilai bulat.
class RunnerTuning {
  const RunnerTuning._();

  /// Langkah simulasi tetap (ms); hasil tidak bergantung pada laju frame.
  static const int fixedStepMs = 8;

  /// Lama gerakan lompat dan merunduk, dan penyangga masukan sebelum gerakan selesai.
  static const int jumpMs = 550;
  static const int slideMs = 550;
  static const int bufferMs = 150;

  /// Animasi visual pindah jalur (logika pindah seketika).
  static const int laneTweenMs = 120;

  /// Kebal setelah tabrakan.
  static const int invulnerableMs = 1200;

  /// Lama pose tersandung di awal masa kebal (hanya tampilan).
  static const int stumbleMs = 300;

  /// Baris pertama muncul sekian ms setelah lari mulai; garis finis sekian ms setelah ketukan terakhir.
  static const int startDelayMs = 2000;
  static const int finishLeadMs = 1500;

  /// Jarak waktu dua ketukan pada baris Peti beruntun, dan tambahan jarak bila dua baris penuh berbeda jenis.
  static const int chainGapMs = 600;
  static const int fullRowExtraGapMs = 300;

  /// Tambahan acak pada jarak antar baris: 0 sampai (jitterSteps - 1) x jitterUnitMs.
  static const int jitterSteps = 51;
  static const int jitterUnitMs = 10;

  /// Tahap: banner, hitung mundur (tiap angka), jeda lanjut, hasil, dan jeda antar step.
  static const int introMs = 2200;
  static const int countdownStepMs = 600;
  static const int countdownSteps = 3;
  static const int resultMs = 1800;
  static const int stepGapMs = 800;

  /// Ambang geser (dp) dan jarak tampak ke depan (satuan jarak) di lintasan.
  static const int swipeThresholdDp = 24;
  static const int visibleUnits = 30;

  /// Boss tertawa atau kaget selama sekian milidetik; kilatan merah saat tabrak.
  static const int reactionMs = 1200;
  static const int hitFlashMs = 350;
}
