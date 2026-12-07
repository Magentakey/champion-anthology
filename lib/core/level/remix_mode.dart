/// Penanda mode Remix (lawan terakhir, Grandmaster).
///
/// Selama sebuah remix berjalan, minigame lama memakai tuning "remix" (tingkat Step 3, tetapi singkat) dari
/// berkas konfigurasinya. Nilainya dinyalakan oleh layar Remix sebelum game dibuat dan dimatikan setelah game
/// ditutup; di luar itu selalu `false`, jadi permainan biasa dan tes lama tidak terpengaruh.
class RemixMode {
  const RemixMode._();

  static bool active = false;
}

/// Step yang dimainkan tiap lawan saat Remix. Bawaan Step 3 (tingkat tersulit); pengecualian di sini.
/// Gambler memakai permainan Lempar Koin (Step 2, peluang 50%) sebagai remix-nya.
const Map<String, int> remixStepOverrides = {'gambler': 2};

/// Step Remix untuk lawan [levelId].
int remixStepFor(String levelId, int defaultStep) => remixStepOverrides[levelId] ?? defaultStep;

/// Aturan bintang Remix: tiap kelipatan tiga remix lulus menambah satu bintang.
///  - 0 lulus -> 0 bintang
///  - 1..3 lulus -> 1 bintang
///  - 4..6 lulus -> 2 bintang
///  - 7..9 lulus -> 3 bintang
class RemixScore {
  const RemixScore._();

  static const int clearsPerStar = 3;
  static const int maxStars = 3;

  static int starsFor(int clears) {
    if (clears <= 0) return 0;
    return ((clears + clearsPerStar - 1) ~/ clearsPerStar).clamp(0, maxStars).toInt();
  }
}
