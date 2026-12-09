/// Konfigurasi Level 1 (Tika the Tapper): Tap Refleks, tiga step.
///
/// Target muncul di kisi [reflexColumns] x [reflexRows]; ketuk sebelum habis waktu. Target yang lolos dan
/// pengecoh (bom) yang diketuk mengurangi nyawa. Berkas ini hanya memuat angka tetap; urutan posisi diacak
/// baru tiap percobaan tetapi aturannya selalu sama.
library;

import '../../core/level/remix_mode.dart';

/// Kisi tempat target muncul (satu target per sel, tidak saling menumpuk).
const int reflexColumns = 3;
const int reflexRows = 4;
const int reflexCells = reflexColumns * reflexRows;

/// Jeda dari step dimulai sampai target pertama muncul (ms).
const int reflexStartDelayMs = 500;

/// Satu tingkat kesulitan.
class ReflexStep {
  const ReflexStep({
    required this.hits,
    required this.lives,
    required this.lifetimeMs,
    required this.spawnMs,
    required this.maxActive,
    required this.decoyPercent,
  });

  /// Jumlah target yang harus diketuk untuk memenangkan step.
  final int hits;

  /// Nyawa awal. Target lolos atau bom terketuk = kurang satu.
  final int lives;

  /// Lama satu target tampil sebelum lolos (ms).
  final int lifetimeMs;

  /// Jarak antar kemunculan target (ms).
  final int spawnMs;

  /// Jumlah target yang boleh tampil bersamaan.
  final int maxActive;

  /// Peluang (persen, 0..100) target yang muncul berupa pengecoh (bom).
  final int decoyPercent;
}

const reflexSteps = <ReflexStep>[
  ReflexStep(hits: 10, lives: 3, lifetimeMs: 1600, spawnMs: 900, maxActive: 1, decoyPercent: 0), // Step 1 - Mudah
  ReflexStep(hits: 14, lives: 3, lifetimeMs: 1200, spawnMs: 700, maxActive: 2, decoyPercent: 0), // Step 2 - Sedang
  ReflexStep(hits: 18, lives: 3, lifetimeMs: 950, spawnMs: 560, maxActive: 3, decoyPercent: 20), // Step 3 - Sulit
];

/// Tuning Remix: tempo dan pengecoh Step 3, tetapi hanya delapan target dan dua nyawa.
const reflexRemixStep = ReflexStep(hits: 8, lives: 2, lifetimeMs: 950, spawnMs: 560, maxActive: 3, decoyPercent: 20);

/// Konfigurasi aktif untuk [step] (1..3), atau tuning Remix saat mode Remix menyala.
ReflexStep reflexStepConfig(int step) => RemixMode.active ? reflexRemixStep : reflexSteps[(step - 1).clamp(0, reflexSteps.length - 1).toInt()];

const reflexStepLabels = <String>['Mudah', 'Sedang', 'Sulit'];

/// Posisi vertikal (pecahan tinggi layar) yang dipakai bersama oleh Flame (boss) dan HUD Flutter.
class ReflexLayout {
  const ReflexLayout._();

  static const double bossCenterX = 0.28;
  static const double bossCenterY = 0.20;
  static const double bossHeight = 0.22;
  static const double bubbleTop = 0.10;
  static const double bubbleHeight = 0.15;
  static const double bubbleLeft = 0.50;
  static const double fieldTop = 0.36;
  static const double fieldBottom = 0.04;
}
