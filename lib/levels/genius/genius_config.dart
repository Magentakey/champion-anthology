import '../../core/level/remix_mode.dart';
import 'genius_models.dart';

/// Tuning kesulitan: ubah angka di sini saja.
const geniusSteps = <StepConfig>[
  StepConfig(targetCorrect: 3, secondsPerQuestion: 12, lives: 3), // Step 1 - Mudah
  StepConfig(targetCorrect: 4, secondsPerQuestion: 9, lives: 3), // Step 2 - Sedang
  StepConfig(targetCorrect: 5, secondsPerQuestion: 7, lives: 2), // Step 3 - Sulit
];

/// Tuning Remix: tingkat Step 3 (pengecoh sulit, waktu ketat), tetapi hanya tiga soal dan satu nyawa.
const geniusRemixStep = StepConfig(targetCorrect: 3, secondsPerQuestion: 7, lives: 1);

/// Konfigurasi aktif untuk [step] (1..3), atau tuning Remix saat mode Remix menyala.
StepConfig geniusStepConfig(int step) => RemixMode.active ? geniusRemixStep : geniusSteps[step - 1];

const stepLabels = <String>['Mudah', 'Sedang', 'Sulit'];

/// Posisi vertikal (pecahan tinggi layar) yang dipakai bersama oleh Flame
/// (boss, time bar) dan HUD Flutter (soal, jawaban) supaya sejajar.
class ArenaLayout {
  const ArenaLayout._();

  static const double bossCenterX = 0.30;
  static const double bossCenterY = 0.19;
  static const double bossHeight = 0.22;
  static const double bubbleTop = 0.10;
  static const double bubbleHeight = 0.15;
  static const double bubbleLeft = 0.52;
  static const double questionTop = 0.33;
  static const double questionHeight = 0.19;
  static const double timeBarY = 0.565;
  static const double answersTop = 0.60;
  static const double answersBottom = 0.05;
}
