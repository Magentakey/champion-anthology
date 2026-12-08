# Champion Anthology — *The World in My Hands!*

Game mobile (Android) bergenre **minigame anthology dengan alur cerita**. Karakter utama menantang para juara di berbagai bidang untuk merebut gelar juara utama. Dibuat dengan **Flutter** (UI, cerita, navigasi) dan **Flame Engine** (gameplay 2D).

## Status

| Level | Boss | Status |
|---|---|---|
| 1 | Rock the Fighter (pertarungan, 3 fase menurut batas HP) | Selesai, bisa dimainkan (tempur, 3 fase, AI Rock, efek, suara, musik, getar) |
| 2 | Bob the Genius (kuis pengetahuan) | Selesai, bisa dimainkan |
| 3 | Asep the Mazelogist (labirin, tombol arah, batas waktu) | Selesai, bisa dimainkan |
| 4 | Cooking Champion (geser bahan ke stasiun masak, cooking check, batas waktu) | Selesai, bisa dimainkan |
| 5 | Bima the Shooter (panahan: tarik busur, bidik, angin, papan bergerak) | Selesai, bisa dimainkan |
| 6 | Mr. Lexi the Gambler (tiga permainan peluang pasar malam: tebak kartu 75%, lempar koin 50%, cangkir tebak bola 25%) | Selesai, bisa dimainkan |
| 7 | Rhea the Drummer (game ritme 4 jalur: tiga lagu 90/110/128 BPM, ketuk pad tepat waktu, target akurasi 60/70/78%) | Selesai, bisa dimainkan |
| 8 | Mira the Memory Keeper (game memori: ulangi urutan pad yang menyala; 4/6/9 pad, 5/6/7 ronde, urutan bertambah tiap ronde) | Selesai, bisa dimainkan |
| 9 | Dash the Sprinter (game lari: geser kiri/kanan pindah jalur, atas melompat, bawah merunduk; 3/4/5 jalur, 30/40/50 rintangan) | Selesai, bisa dimainkan |

Versi terbaru: **1.15.0** (mode Ancestor tanpa batas; iklan tiruan). Riwayat perubahan ada di [`CHANGELOG.md`](CHANGELOG.md).

## Unduh dan pasang

APK terbaru ada di halaman **Releases** repositori ini. Setelah mengunduh, izinkan "Instal aplikasi dari sumber tidak dikenal" di HP Anda. Jika muncul peringatan Play Protect, pilih "Tetap instal" (APK ini belum dipublikasikan lewat Play Store).

## Cara bermain

- Setiap kali menekan **Main**, cerita pembuka tampil dulu (bisa dilewati dengan tombol Lewati).
- Setelah cerita, kamu masuk ke **peta**: satu jalur menggulir ke bawah dengan sembilan lawan. Semua lawan bisa dipilih kapan saja dan dalam urutan bebas. Ketuk lawan untuk membuka kartunya (nama, bintang, kesulitan, ucapan boss, cara main), lalu tekan Mulai. Peta kembali ke lawan yang terakhir kamu mainkan.
- Node **Grandmaster** (bertopeng, tanpa nama) di ujung peta terbuka setelah total 27 dari 27 bintang (semua minigame 3 bintang). Permainannya Remix: kesembilan minigame lawan dimainkan sekali tiap putaran dalam urutan acak, semuanya di tingkat tersulit tetapi singkat. Gagal di satu remix tetap lanjut ke berikutnya. Tiap kelipatan tiga remix lulus memberi satu bintang bonus (1-3 lulus = 1, 4-6 = 2, 7-9 = 3); bonus tidak ikut syarat 27 bintang dan membuat total di bilah atas bisa melebihi 27 (mis. 30/27, berwarna neon). Remix Gambler memakai Lempar Koin (peluang 50%). Di Remix semua lawan tampil sebagai Grandmaster (gambar boss tiap level diganti). Setelah 3 bintang, tombol **Akhir cerita** di layar hasil membuka lima panel penutup (identitas Grandmaster tetap misteri; panel terakhir mengisyaratkan para Ancestor) lalu layar **Kredit**; Kredit juga bisa dibuka kapan saja lewat tombol **Kredit** di kartu Grandmaster setelah Remix 3 bintang (tidak ada di menu utama).
- **Mode Ancestor** (tanpa batas) terbuka per peta: Remix 3 bintang dan peta itu sendiri 3 bintang. Kartu lawan dan Grandmaster punya slide Ancestor (jubah hitam) di depan, juara asli di belakang. Tiap jalur: level naik terus, step acak 2 atau 3, gagal mengulang level yang sama, hanya level tertinggi yang dicatat. Iklan tiruan: interstitial tiap 3 menit waktu bermain di jeda hasil (bisa dilewati), iklan berhadiah untuk melewati level setelah gagal dua kali, dan banner di peta.
- Setiap level terdiri dari **3 step berurutan** (Mudah → Sedang → Sulit) yang dimainkan langsung dalam satu sesi, tanpa kembali ke menu.
- Jawab soal sebelum waktu habis. Jawaban salah atau terlambat mengurangi nyawa; nyawa habis berarti kalah.
- Bintang sama dengan jumlah step yang berhasil dimenangkan:

| Hasil | Bintang |
|---|---|
| Kalah di Step 1 | 0 |
| Menang Step 1, kalah di Step 2 | 1 |
| Menang Step 2, kalah di Step 3 | 2 |
| Menang Step 3 | 3 (Sempurna) |

- **Level 1 (Rock the Fighter)** dimainkan landscape: tombol gerak kiri/kanan, pukul, tendang, tangkis, dan lempar pisau. Rock punya 3 fase menurut batas HP-nya, dan tiap fase yang kamu menangkan memberi 1 bintang. Ketuk pukul beruntun untuk combo pukul, silang, uppercut; pukul, silang, lalu tendang untuk tendangan putar; tendang dua kali untuk tendangan tinggi. Tahan tombol pukul lalu lepas untuk serangan tenaga (makin lama makin kuat, rentan selama mengisi). Saat Rock memberi aba-aba merah, siapkan tangkisan atau menghindar. (Papan ketik untuk uji di emulator: A/D gerak, J pukul, K tendang, I pisau, L atau S tangkis.)
- **Level 3 (Asep the Mazelogist)**: temukan jalan dari titik start (hijau, kiri atas) ke bintang emas (kanan bawah) memakai tombol arah di layar. Tahan tombol untuk jalan terus, ketuk untuk satu langkah. Tiap step hanya berbeda ukuran labirin dan batas waktu (Step 1 kecil, Step 3 besar); waktu habis berarti kalah. (Papan ketik untuk uji di emulator: panah atau WASD.)
- **Level 4 (Cooking Champion)**: tiap step ada satu pesanan masakan acak. Geser bahan dari baki ke stasiun yang tepat: **Talenan** (iris: ketuk terus sampai bar penuh), **Panci** (rebus: tahan tombol api untuk naik suhu, lepas untuk turun, jaga di zona hijau), **Wajan** (goreng: ketuk saat jarum di zona emas). Bahan di luar pesanan atau salah stasiun mengurangi 3 detik, cooking check yang gagal mengurangi 4 detik, check yang mulus menambah 1 detik. Semua bahan selesai sebelum waktu habis = menang. Step 1 sampai 3 beda jumlah bahan, pengecoh, dan ketatnya check.
- **Level 5 (Bima the Shooter)**: tahan tombol TARIK untuk menarik busur sampai penuh (meter hijau), lalu lepas saat bidikan tepat di tengah papan. Bidikan terus bergoyang dan makin gemetar kalau ditahan lama setelah penuh; bidikan berwarna kuning = kena emas (10). Skor dari tengah ke tepi: 10, 8, 6, 4, 2. Capai skor target sebelum anak panah habis. Step 1 papan diam, Step 2 ada angin (mendorong bidikan), Step 3 angin kencang dan papan bergerak. Tiap tembakan dibatasi 9 detik. (Papan ketik untuk uji di emulator: spasi tahan = tarik, lepas = tembak.)
- **Level 6 (Mr. Lexi the Gambler)**: tiga permainan murni peluang di stan pasar malam, tanpa uang sungguhan (hanya chip bohongan). Step 1 **Tebak Kartu** (4 kartu, 1 kartu sial, peluang menang 75%), Step 2 **Lempar Koin** (pilih kepala atau ekor, 50%), Step 3 **Cangkir Tebak Bola** (bola disembunyikan lalu cangkir diacak, 25%). Pilih, lalu tekan BUKA atau LEMPAR. Peluang selalu tampil di layar dan tidak pernah berubah: tidak ada bonus setelah kalah dan tidak ada kesulitan dinamis. Hasil ditentukan sebelum kamu memilih; animasi hanya hiasan. Menang ketiganya berturut-turut = 3 bintang (sekitar 9,4%), kalah mengakhiri sesi. (Papan ketik untuk uji di emulator: angka 1 sampai 4 memilih, spasi atau Enter mengonfirmasi.)
- **Level 7 (Rhea the Drummer)**: game ritme empat jalur. Not jatuh selama 1,4 detik menuju garis ketuk; ketuk pad di bawah jalurnya tepat saat not menyentuh garis (empat pad menerima sentuhan serentak; papan ketik uji: D F J K). **PERFECT** (selisih paling jauh 50 ms) bernilai 1, **GOOD** (paling jauh 110 ms) bernilai 0,5, dan **MISS** (lewat 130 ms) bernilai 0. Akurasi = jumlah nilai dibagi jumlah not. Tiga lagu tetap dan selalu sama: Step 1 90 BPM, 16 bar, 32 not, target 60%; Step 2 110 BPM, 20 bar, 48 not (6 pasangan bersamaan), target 70%; Step 3 128 BPM, 24 bar, 72 not (12 pasangan), target 78%. Begitu target mustahil dicapai lagi, step langsung gagal. Combo hanya hiasan dan tidak memengaruhi skor. Tanpa kemampuan tambahan atau kesulitan dinamis. Offset suara (-150 sampai +150 ms, langkah 10 ms) bisa diatur di layar jeda untuk HP yang suaranya terlambat dan tersimpan di perangkat. Penilaian memakai jam permainan, bukan posisi pemutar audio.
- **Level 8 (Mira the Memory Keeper)**: game memori. Pad menyala satu per satu dengan nada masing-masing; ulangi urutannya dengan mengetuk pad (papan ketik uji: 1 sampai 9). Step 1: 4 pad (2x2), urutan mulai 3 dan bertambah 1 tiap ronde selama 5 ronde (akhir 7), tempo 600 ms, 3 nyawa, batas 5 detik per ketukan. Step 2: 6 pad (3x2), mulai 4, 6 ronde (akhir 9), 500 ms, 2 nyawa, 4 detik. Step 3: 9 pad (3x3), mulai 5, 7 ronde (akhir 11), 420 ms, 2 nyawa, 3 detik. Salah ketuk atau waktu habis mengurangi 1 nyawa dan urutan yang sama diputar ulang dari awal; nyawa tidak pulih antar ronde, hanya antar step. Nyawa habis = step gagal. Urutan diacak baru tiap percobaan (tanpa tiga pad sama berturut-turut, dan semua pad muncul di ronde terakhir). Menang tiga step = 3 bintang. Tanpa musik latar agar nada pad terdengar jelas.
- **Level 9 (Dash the Sprinter)**: game lari tampak atas. Dash berlari otomatis di 3/4/5 jalur; geser kiri/kanan pindah jalur, geser atas melompat, geser bawah merunduk (papan ketik uji: panah atau WASD). Rintangan: Pagar (lompati), Peti (hindari lewat pindah jalur, tidak bisa dilompati), Palang (merunduk), dan Peti beruntun (dua ketukan berjarak 600 ms, hanya Step 3). Step 1: 3 jalur, 30 rintangan, kecepatan 8 ke 10, 3 nyawa. Step 2: 4 jalur, 40 rintangan, 10 ke 13, 3 nyawa. Step 3: 5 jalur, 50 rintangan, 12 ke 16, 2 nyawa. Tabrakan mengurangi 1 nyawa dan memberi kebal 1,2 detik; nyawa habis = step gagal; sampai garis finis = step menang. Lintasan diacak baru tiap percobaan dengan aturan keadilan (selalu ada jalur lolos, jarak minimal 1000/900/800 ms). Menang tiga step = 3 bintang. Satu musik latar. Bisa dipilih kapan saja dari peta.
- Level berikutnya terbuka jika level sebelumnya sudah mendapat minimal 1 bintang. Bintang terbaik tersimpan di perangkat.

## Menjalankan dari kode

Prasyarat: [Flutter SDK](https://docs.flutter.dev/get-started/install), Android SDK, dan perangkat Android (atau emulator).

```bash
git clone <url-repositori-ini>
cd champion_anthology
flutter pub get
flutter run            # mode debug
flutter run --profile  # untuk menguji performa
```

Perintah lain:

```bash
flutter analyze
flutter test
flutter build apk --release   # hasil: build/app/outputs/flutter-apk/app-release.apk
```

## Struktur proyek

```
lib/
├── main.dart                 # titik masuk (SharedPreferences + audio)
├── app/                      # app.dart, router.dart, theme.dart, strings.dart (semua teks UI)
├── core/                     # inti yang dipakai semua level
│   ├── level/                # LevelSession, LevelGame, LevelDefinition, StarCalculator
│   ├── assets/               # AssetLoader (muat/bersihkan aset per level)
│   ├── audio/                # AudioService (SFX latensi rendah, musik latar BGM, mute)
│   └── save/                 # ProgressRepository (bintang tersimpan)
├── levels/
│   ├── level_registry.dart   # daftar semua level
│   ├── fight/                # Level 1: arena piksel, sprite petarung per pose, klip animasi
│   └── genius/               # Level 2: game, HUD, konfigurasi, soal, dialog
├── screens/                  # menu, storyboard, gameplay
│   └── map/                  # peta pilih lawan: konfigurasi, tata letak, node, kartu lawan, layar peta
└── shared/widgets/           # StarRow, overlay jeda/hasil, efek getar
assets/
├── images/home/              # latar menu piksel (home_bg.png) dan tombol (btn_*.png)
├── images/ui/                # latar malam (bg_night.png)
├── images/map/               # peta: latar (3 irisan), bingkai node, potret lawan, dekorasi, kastil
├── images/genius/            # ekspresi Bob (boss_*.png)
├── images/maze/              # ekspresi Asep (boss_*.png)
├── images/cooking/           # chef, ikon bahan, stasiun, latar dapur
├── images/archery/           # Bima (4 ekspresi) dan latar lapangan panahan
├── images/gambler/           # Mr. Lexi (4 ekspresi), latar stan, kartu, koin, cangkir, bola, chip
├── images/rhythm/            # Rhea (4 ekspresi), panggung, not, pad (dua bingkai), garis ketuk
├── images/memory/            # Mira (4 ekspresi), panggung, 9 pad (dua bingkai), ikon nyawa
├── images/runner/            # Dash (4 ekspresi), panggung, ubin lintasan, pelari (lari/lompat/merunduk/kena), rintangan, garis finis, ikon nyawa
├── images/story/             # panel storyboard piksel (panel_*.png)
├── fonts/                    # PixelChampion.ttf (font piksel 5x7, huruf besar)
├── data/genius_questions.json
├── audio/                    # SFX (.wav) dan musik latar (.ogg)
└── icon/                     # ikon aplikasi
test/                         # unit dan widget test
tools/art/pixel_*.py          # generator semua aset gambar bergaya piksel (jalankan pixel_all.py)
tools/art/pixel_map.py        # peta: latar, bingkai node, potret lawan, dekorasi, kastil -> assets/images/map/
tools/audio/generate_fight_audio.py  # generator SFX dan BGM Level 1 (butuh numpy)
tools/audio/generate_cooking_audio.py  # generator SFX Level 4 (potong, desis, gelembung, gosong)
tools/audio/generate_archery_audio.py  # generator SFX Level 5 (tarik busur, lepas, tancap, kena emas)
tools/audio/generate_gambler_audio.py  # generator SFX Level 6 (balik kartu, lempar koin, geser cangkir, menang, kalah)
tools/audio/generate_rhythm_audio.py  # generator 3 lagu dan SFX Level 7 (PERFECT, GOOD, MISS, hitung mundur)
tools/audio/generate_memory_audio.py  # generator 9 nada pad dan 4 SFX Level 8 (salah, ronde selesai, menang, kalah)
tools/audio/generate_runner_audio.py  # generator musik latar dan 8 SFX Level 9 (lompat, merunduk, pindah jalur, tabrak, hitung, bersih, menang, kalah)
docs/PANDUAN_PENGEMBANGAN.md  # panduan menambah level, soal, dan mengganti aset
docs/PIXEL_ART_STYLE.md       # kunci art style pixel 48 px
```

Pembagian tugas: **Flutter** untuk menu, dialog, dan HUD; **Flame** hanya aktif saat gameplay (boss, time bar, efek). Aset dimuat per level dan dibersihkan saat level ditutup agar ringan di perangkat spesifikasi rendah.

## Panduan pengembangan

Lihat [`docs/PANDUAN_PENGEMBANGAN.md`](docs/PANDUAN_PENGEMBANGAN.md) untuk:

- menambah level baru,
- menambah atau mengubah soal,
- mengatur tingkat kesulitan,
- mengganti gambar dan suara dengan aset final,
- mengubah teks dan dialog.

## Aset dan lisensi

- Semua gambar dibuat sendiri lewat skrip bergaya pixel art 48 px (`python tools/art/pixel_all.py`, aturan di [`docs/PIXEL_ART_STYLE.md`](docs/PIXEL_ART_STYLE.md)) dan bisa diganti art final dengan menimpa file bernama sama.
- Efek suara dan musik latar Level 1 dibuat sendiri secara sintetis lewat `tools/audio/generate_fight_audio.py`; tidak ada file audio dari pihak lain.
- Lisensi proyek: belum ditentukan.

## Performa

Efek berat sengaja dihindari agar tetap lancar di HP spesifikasi rendah: seluruh gambar piksel digambar tanpa antialiasing dan tanpa blur, cahaya aba-aba dan obor memakai cincin berpita (bukan gradasi tiap frame), `Paint` dipakai ulang, dan aset gambar serta audio per level dibersihkan saat level ditutup. Jika masih terasa berat, uji dengan `flutter run --profile`.

## Rilis

Langkah lengkap ada di [`docs/RILIS.md`](docs/RILIS.md). Ringkasnya:

1. Naikkan `version:` di `pubspec.yaml` (`nama+nomorBuild`, mis. `1.4.0+5`) dan tambah bagian baru di `CHANGELOG.md`.
2. Pastikan `flutter analyze` dan `flutter test` bersih.
3. Commit, lalu buat tag yang **sama dengan versi**: `git tag v1.4.0 && git push --tags`.
4. Workflow `.github/workflows/release.yml` membangun APK, menamainya `champion-anthology-v1.4.0.apk`, dan melampirkannya ke halaman Releases dengan catatan dari `CHANGELOG.md`.

Build manual: `flutter build apk --release` (hasil di `build/app/outputs/flutter-apk/app-release.apk`).
