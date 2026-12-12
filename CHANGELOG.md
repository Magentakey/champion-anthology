# Riwayat Perubahan

Format versi mengikuti `pubspec.yaml` (`nama+nomorBuild`). Tag rilis: `v<nama>`.

## [1.20.0] - 2026-12-12

### Ditambahkan
- **Papan peringkat Ancestor:** di peta, setiap lawan yang Ancestor-nya sudah terbuka (termasuk Grandmaster untuk jalur Remix) punya panel peringkat di sisi seberang node yang menampilkan tiga teratas. Diketuk membuka popup daftar lengkap: 10 pemain per halaman mulai dari peringkat 1 dengan tombol < dan >, dan baris diri sendiri selalu tampil di bagian bawah (peringkat berapa pun; belum pernah main = Level 0 di peringkat terakhir). Skor = jumlah level Ancestor yang sudah dilewati. Datanya sementara pemain tiruan (500 per papan, deterministik per jalur) di `lib/core/leaderboard/leaderboard.dart`; tampilan di `lib/screens/map/leaderboard_panel.dart`, posisi panel di `MapLayout.panelRect`.

### Diperbaiki
- Tes layar Ancestor dan Remix gagal ("Tried to modify a provider while the widget tree was building"): penambahan hitungan `remix_plays_<id>` dari `initState` kini ditunda ke microtask.

## [1.19.0] - 2026-12-09

### Diubah
- **Undian lawan Remix tanpa batas (jalur Ancestor Master) berbobot:** sebelumnya murni acak dengan pengembalian, sehingga satu lawan bisa berulang-ulang dan lawan lain tidak muncul lama. Sekarang tiap lawan punya hitungan "sudah dimainkan di Remix" yang tersimpan tersembunyi (`remix_plays_<id>`, `remixPlaysProvider`) dan bobot undian `1 / (1 + dimainkan)` (`RemixDraw`): yang jarang dimainkan lebih sering keluar, yang belum pernah paling sering. Lawan yang baru keluar tidak ikut diundi, jadi tidak pernah dua kali berturut-turut (aturan lama menggeser ke lawan berikutnya sehingga lawan itu berpeluang ganda). Remix biasa (sembilan lawan sekali tiap putaran) tetap, hanya ikut menambah hitungan.

## [1.18.0] - 2026-12-09

### Diubah
- **Level 1 diganti Tap Refleks (Tika the Tapper):** target bulat muncul di kisi 3x4, ketuk sebelum hilang. Step 1: 10 target satu-satu; Step 2: 14 target, dua sekaligus; Step 3: 18 target, tiga sekaligus plus bom hitam bertanda X (jangan diketuk). Target lolos atau bom terketuk mengurangi nyawa (3 nyawa). Mendukung Remix (tempo Step 3, 8 target, 2 nyawa) dan Ancestor. Kode di `lib/levels/reflex/` (logika murni di `reflex_round.dart`, angka di `reflex_config.dart`).
- **Fight disimpan:** seluruh kode, sprite, dan tesnya tetap ada, tetapi tidak muncul di peta. Kembalikan dengan `kFightEnabled = true` di `lib/core/level/level_flags.dart`. Id slot tetap `fight` agar bintang tersimpan dan jalur peta tidak berubah.
- Boss, potret node, dan dekorasi peta Level 1 baru (mesin arkade). `tools/art/pixel_bosses.py` kini punya opsi `--only=<folder>` agar boss lain yang sudah dipoles tangan tidak tertimpa.

## [1.17.0] - 2026-12-09

### Ditambahkan
- **Animasi Fight lebih mulus:** 34 bingkai antara baru (bersiap, melaju, tindak lanjut, pemulihan) untuk pukul, silang, tendang, tendang tinggi, tendangan putar, uppercut, dash, lempar, dan serangan tenaga. Dibangkitkan otomatis oleh `tools/art/fight_poses.py` dengan interpolasi sudut tulang (panjang anggota badan tetap), total 67 pose.
- **Jalur bingkai tampilan** (`VisualKey`, `PoseClip.frames`): gambar sprite memakai bingkai tambahan dengan waktu sendiri, sedangkan kunci fisika (`PoseClip.keys`), kotak serang, dan lama serangan tidak diubah sehingga keseimbangan pertarungan sama seperti sebelumnya. Ayunan kini terasa lebih lambat dan berbobot di tahap bersiap dan pemulihan.
- **Dorongan badan visual** (`dx`) dan **bayangan sisa** tipis saat serangan melaju dan mengenai.

### Diperbaiki
- **Kredit:** gulir otomatis kini menyala lagi setelah pengguna menggulir sendiri (jeda 1,5 detik, lanjut dari posisi itu) dan mengulang dari atas setelah sampai paling bawah.
- **Tombol pengaturan di peta** menyatu dengan latar: diganti ikon roda gigi piksel berbingkai emas di kotak gelap (tanpa teks "Atur").

### Diubah
- Lembar sprite petarung (`player_sheet`, `rock_sheet`, `master_sheet`, `ancestor_sheet`) kini berupa grid 16 kolom (1536x480) menggantikan satu baris panjang 6432 px, agar aman di GPU HP kelas bawah (batas tekstur 4096 px). `PoseFrames.sourceRect` dipakai renderer.

## [1.16.0] - 2026-12-09

### Ditambahkan
- **Musik baru:** `menu_bgm.ogg` (tenang) untuk menu utama dan peta, `ancestor_bgm.ogg` (gelap) untuk mode Ancestor pada game tanpa musik sendiri (`tools/audio/generate_menu_audio.py`). Lagu tidak dimulai ulang saat berpindah menu, cerita, dan peta; game dan Remix menghentikannya saat mulai, dan peta menyalakannya lagi setelah kembali. Fight, Rhythm, dan Runner tetap memakai musik sendiri di mode Ancestor (`AudioService.levelsWithOwnMusic`).
- **Pengaturan suara di peta** (tombol "Atur" di bilah atas peta, bukan di menu utama): slider volume musik, slider volume efek suara (memutar contoh efek saat dilepas), dan tombol Suara Nyala/Mati; semuanya tersimpan (`AudioService.musicVolume`, `sfxVolume`, dialog di `settings_dialog.dart`).

### Diperbaiki
- **Musik peta tidak menyala setelah keluar dari game** (mis. selesai Rhythm lalu Keluar): peta yang sudah ada dipakai ulang oleh go_router sehingga musik tidak dimulai lagi. Sekarang layar game, Remix, dan Ancestor menyalakan musik peta saat ditutup.

### Diubah
- **Musik latar jadi OGG:** Fight, Runner, dan tiga lagu Rhythm diubah dari WAV mentah ke OGG Vorbis (`tools/audio/convert_music.py`). Ukuran audio turun dari 9,5 MB menjadi sekitar 3 MB (termasuk dua lagu baru), panjang lagu tetap sama persis.

## [1.15.0] - 2026-12-08

### Ditambahkan
- **Mode Ancestor (tanpa batas)**, terbuka setelah Remix 3 bintang. Tiap minigame dan Remix punya jalur sendiri (`AncestorScreen`, rute `/ancestor/:levelId`): level naik terus tanpa batas, tiap level satu step acak antara 2 dan 3 (step 1 tidak dipakai; jalur Remix memakai tuning Remix dan satu minigame acak per level). Tanpa nyawa: gagal mengulang level yang sama, dan level tertinggi disimpan per jalur (`ancestorLevelProvider`, kunci `ancestor_<id>`).
- **Ancestor:** satu desain berjubah hitam menutupi seluruh tubuh (empat ekspresi boss, lembar sprite Fight, potret HUD) di `assets/images/ancestor/`, dibuat `tools/art/pixel_ancestor.py`. Penukaran gambar lawan kini umum (`AssetLoader.skinFolder`): Ancestor mengalahkan Remix.
- **Slide di kartu lawan:** setelah Remix 3 bintang, kartu tiap lawan punya dua slide (Ancestor di depan, juara asli di belakang) yang digeser dengan tombol, titik, atau usapan (`AncestorSlideCard`). Kartu Grandmaster punya slide Ancestor Remix.
- **Iklan tiruan** (`lib/core/ads/ad_service.dart`, antarmuka `AdService` agar mudah diganti SDK sungguhan): interstitial tiap 3 menit waktu bermain, tampil hanya di jeda hasil level dan bisa dilewati setelah beberapa detik; iklan berhadiah untuk melewati level setelah gagal dua kali di level yang sama (ditonton habis = level lulus, dilewati = tanpa hadiah); banner di peta.

### Diubah
- Ancestor terbuka per peta: butuh Remix 3 bintang dan peta itu sendiri 3 bintang (`MapProgress.ancestorOpenFor`).
- Kartu Grandmaster punya tombol **Kredit** setelah Remix 3 bintang, jadi Kredit bisa dilihat tanpa mengulang.
- Label tombol yang panjang mengecil agar muat (`PixelButton` memakai `FittedBox`); label iklan dipendekkan: "Lewati (iklan)" dan "Lewati (batal)".
- Pop up penghitung dipisah menjadi `CounterPopup` (dipakai Remix dan Ancestor).

## [1.14.0] - 2026-12-08

### Diubah
- **Grandmaster terbuka di 27 bintang** (`MapConfig.finalStarsRequired`, sebelumnya 20): semua minigame harus 3 bintang. Kartu terkunci, penghitung "n/27", dan tes ikut disesuaikan.
- **Akhir cerita jadi lima panel:** panel kelima (`ending_5.png`, dibuat `tools/art/pixel_ending.py`, fungsi `ancestor`) menampilkan barisan Ancestor berjubah hitam yang tak berujung. Ini pengantar mode Ancestor (tanpa batas) yang menyusul.

## [1.13.2] - 2026-12-08

### Diubah
- **Remix:** penghitung "Remix n/9" kini pop up yang hilang sendiri setelah 5 detik (`RemixScreen.counterSeconds`) agar tidak menghalangi permainan.
- **Remix:** jeda antar-remix menyebut gelar game berikutnya (mis. "Fighter", `LevelDefinition.bossTitle`), bukan nama juara.
- **Kartu Grandmaster:** petunjuk bermain menambahkan bahwa Grandmaster meminjam arena dan permainan para juara, jadi nama tempatnya tetap nama juara.

## [1.13.1] - 2026-12-07

### Diubah
- **Remix: semua lawan adalah Grandmaster.** Di Remix gambar boss tiap level (idle, shock, laugh, defeat) dan lembar sprite Rock di Level Fight diganti gambar Grandmaster bertopeng; potret dan nama di HUD Fight menjadi MASTER. Penggantian dilakukan di `AssetLoader.load` (`remixPathFor`) saat `RemixMode.active`, jadi kode tiap game tidak berubah. Aset dibuat `tools/art/pixel_remix.py` ke `assets/images/remix/`.
- **Kredit:** bagian MOST CONTRIBUTING MEMBER diganti **SPECIAL THANKS** (Claude).
- **Kredit hanya lewat akhir cerita:** tombol Kredit dihapus dari menu utama; layar kredit baru terbuka setelah Remix 3 bintang (tombol Akhir cerita).

### Diperbaiki
- **Crash audio setelah Remix lalu main level lain (mis. Rhea):** pool SFX yang hidup dibatasi 12 (`AudioService.maxLivePools`, yang paling lama tak dipakai dilepas) dan musik latar dihentikan di antara remix serta saat layar Remix ditutup, agar pemutar media native tidak menumpuk.

## [1.13.0] - 2026-12-07

### Ditambahkan
- **Akhir cerita:** empat panel pixel art (`assets/images/story/ending_1..4.png`, dibuat `tools/art/pixel_ending.py`) bertata letak sama dengan intro: pemain berhadapan dengan Grandmaster, topengnya retak (wajahnya tetap gelap di balik tudung, identitasnya misteri), ia menyerahkan mahkota, pemain bermahkota. Dibuka dari tombol **Akhir cerita** di layar hasil Remix bila mendapat 3 bintang (dapat diputar ulang kapan saja); rute `/ending`. `StoryboardScreen` kini menerima `panels` dan `nextRoute`.
- **Kredit:** layar `/credits` bergulir otomatis (`lib/screens/credits_screen.dart`, isi di `credits_data.dart`) dari akhir cerita dan dari tombol **Kredit** di menu utama. Isi: judul game, PROYEK (Kewirausahaan Lanjut - Kelas A, Program Studi Informatika, Institut Teknologi Indonesia), MOST CONTRIBUTING MEMBER (Claude), teknologi, dan terima kasih. Bagian TIM (di antara PROYEK dan MOST CONTRIBUTING MEMBER) memuat nama, NIM, dan peran Developer tiap anggota (`creditTeam`); bagian ini tersembunyi bila daftarnya kosong.
- `LevelSession.finalStep` dan `remixStepFor`: sesi Remix bisa berakhir di step selain 3.

### Diubah
- **Remix Gambler** memakai Lempar Koin (Step 2, peluang 50%) alih-alih Cangkir Tebak Bola.
- **Remix Runner:** rintangan jauh lebih rapat. Pagar dan Palang menutup 4 dari 5 jalur, Peti Tunggal 3, Dua Peti 4, Peti Beruntun 2 jalur; rata-rata hanya sekitar 1-2 celah per baris. Kerapatan diatur lewat konstanta `runnerRemix*` di `runner_config.dart`. Lintasan Step 1-3 biasa tidak berubah.
- Tes `map_assets_test` tidak lagi mengunci nomor versi tertentu.

## [1.12.0] - 2026-12-07

### Ditambahkan
- Lawan terakhir **Grandmaster** (gelar saja, bertopeng) menggantikan node `???`: layar Remix (`lib/screens/remix_screen.dart`) memainkan kesembilan minigame lawan reguler, masing-masing sekali per putaran dalam urutan acak, semuanya tingkat Step 3 tetapi singkat (sekitar 10-25 detik).
- Gagal di satu remix tetap lanjut ke remix berikutnya. Jeda antar-remix menampilkan hasil, deretan titik lulus/gagal, dan lawan berikutnya; hasil akhir menampilkan bintang bonus, jumlah lulus, dan kalimat Grandmaster.
- Bintang bonus: 1-3 remix lulus = 1 bintang, 4-6 = 2, 7-9 = 3 (`RemixScore`). Disimpan di `stars_final`. Bonus tidak masuk hitungan 27 maupun syarat 20 bintang, tetapi ditambahkan ke total di bilah atas peta; bila melebihi maksimum (mis. 30/27) angkanya berwarna neon.
- Potret Grandmaster baru (`node_final.png`) lewat `tools/art/pixel_map.py`.

### Diubah
- `LevelDefinition` punya `isRemix`; entri `final` memakainya sehingga `available` bernilai true. Rute `/play/final` membuka `RemixScreen`.
- Kartu lawan terakhir memperlihatkan baris bintang, dialog, cara main, dan tombol Mulai. Batas tinggi kartu lawan kini 75% tinggi layar (sebelumnya 220 satuan atau 55%) agar tombol Mulai tidak tergulir keluar.
- `LevelSession` menerima `startStep` (Remix memulai di Step 3: menang atau kalah langsung selesai).
- Tiap konfigurasi minigame punya tuning Remix terpisah, aktif hanya selama `RemixMode.active`; tabel Step 1-3 tidak berubah.

### Diperbaiki
- Pool SFX dibuat malas (saat pertama kali diputar), maksimal 2 pemutar per bunyi, dan hanya enam SFX umum yang dihangatkan saat mulai. Sebelumnya 57 pool dibuat sekaligus di awal sehingga puluhan pemutar media native hidup bersamaan (mulai lambat, dan diduga membuat HP kelas bawah menutup aplikasi sendiri).
- `_MapNodeState` membuat `AnimationController` secara lazy sehingga dibuat saat `dispose()` pada node tanpa denyut; kini dibuat di `initState`.

### Catatan penafsiran rancangan
- Nilai tuning Remix (jumlah soal, ukuran labirin, jumlah baris lari, dst.) adalah angka awal; setel setelah uji main di berkas konfigurasi masing-masing (`*Remix*`).
- Gambler tidak dipendekkan (satu ronde Cangkir Tebak Bola sudah singkat).
- Mode Remix berupa penanda global (`RemixMode.active`) yang dinyalakan layar Remix dan dimatikan saat layar ditutup.

## [1.11.0] - 2026-12-07

### Ditambahkan
- Peta pilih lawan menggantikan layar pilih level: satu peta menggulir ke bawah (240 x 1080 logis) dengan sembilan lawan berjajar zig-zag, jalur pasir putus-putus, dekorasi tiap lawan, dan kastil di ujung.
- Semua lawan bisa dipilih kapan saja dan dalam urutan bebas; tidak ada lagi kunci "terbuka setelah lawan sebelumnya".
- Kartu lawan menggantikan layar intro boss: potret, nama, bintang, kesulitan (Mudah/Sedang/Sulit), ucapan boss, cara main, dan tombol Mulai. Tutup lewat tombol Tutup, ketuk area gelap, atau tombol Kembali.
- Node terakhir `???` terbuka pada total 20 dari 27 bintang. Permainannya belum ada, jadi kartunya menampilkan "Segera hadir"; di bawah 20 bintang kartu menampilkan kekurangan bintang.
- Bilah atas menampilkan total bintang; peta dibuka pada lawan yang terakhir dimainkan (kunci `last_level`); kunci `save_version` = 2.
- Aset peta lewat `tools/art/pixel_map.py`: tiga irisan latar, bingkai node, potret 32 x 32 (diturunkan dari sprite boss), dekorasi 48 x 48, kastil 64 x 64.

### Diubah
- Registri level: tiap lawan punya `mapName`, `blurb`, `difficulty`; ada entri `final` (`isFinal`) tanpa permainan.
- Rute `/levels` kini membuka peta; rute `/intro/:levelId` dihapus. Tombol Mulai langsung membuka `/play/<id>`.
- Kunci simpanan bintang `stars_<id>` tidak berubah, jadi progres lama tetap terbaca.

### Dihapus
- `lib/screens/level_select_screen.dart` dan `lib/screens/boss_intro_screen.dart`; teks `levelSelectTitle`, `finishPreviousLevel`, dan `levelNotFound`.

### Catatan penafsiran rancangan
- Ambang 20 dari 27 bintang, label kesulitan, dan kalimat cara main tiap lawan adalah nilai awal; setel setelah uji main (`MapConfig.finalStarsRequired`, `difficulty` dan `blurb` di registri).
- Node `???` tetap menampilkan "Segera hadir" walau sudah terbuka karena belum ada permainannya.

### Teknis
- Koordinat hanya di `MapConfig.nodes`; jalur digambar `MapPathPainter` tanpa antialias dari tabel itu. Logika murni terpisah: `map_layout.dart` (kotak, jalur, posisi gulir awal) dan `map_progress.dart` (hitungan bintang).
- Denyut cincin pada node tanpa bintang terbatas 4 siklus agar `pumpAndSettle` di tes selesai.
- Tes baru di `test/screens/map/`: konfigurasi, tata letak, progres, layar peta (tiga ukuran layar), kartu lawan, dan aset. `progress_test` dan `app_flow_test` disesuaikan; asersi versi di tes runner diganti pemeriksaan format.

## [1.10.0] - 2026-12-07

### Ditambahkan
- Level 9: Dash the Sprinter, game lari tampak atas. Geser kiri/kanan pindah jalur, geser atas melompat, geser bawah merunduk (papan ketik uji: panah atau WASD).
- Tiga step: 3, 4, 5 jalur; 30, 40, 50 baris rintangan; kecepatan 8 ke 10, 10 ke 13, 12 ke 16 satuan per detik (naik mulus sepanjang lintasan); jarak minimal antar baris 1000/900/800 ms; nyawa 3/3/2.
- Rintangan: Pagar (lompat), Peti (hanya pindah jalur), Palang (merunduk), dan Peti beruntun (dua ketukan berjarak 600 ms, hanya Step 3). Baris penuh Pagar atau Palang menuntut lompat atau merunduk di jalur mana pun.
- Tabrakan: nyawa berkurang 1 dan pemain kebal 1,2 detik; nyawa habis membuat step gagal seketika; sampai garis finis (1,5 detik setelah rintangan terakhir) membuat step menang. Menang tiga step = 3 bintang.
- Lintasan diacak baru tiap percobaan lewat `Random` yang disuntikkan dengan aturan keadilan: selalu ada jalur lolos, jalur lolos terjangkau dari baris sebelumnya (maksimal 1/1/2 jalur), tidak ada tiga pola sama berturut-turut, dan jarak tambahan untuk dua baris penuh berbeda jenis.
- Masukan: keputusan geser diambil saat melewati ambang 24 dp (satu keputusan per gestur), satu gerakan per frame, dan gerakan lompat/merunduk yang dipesan di 150 ms terakhir gerakan sebelumnya disimpan. Jeda dan lanjut: hitung mundur 3-2-1 dengan waktu simulasi tetap beku.
- Simulasi memakai langkah tetap 8 ms sehingga hasil tidak bergantung pada laju frame (diuji pada 30, 60, dan 144 fps).
- Karakter Dash (4 ekspresi), panggung stadion, ubin lintasan, pelari (empat bingkai lari, lompat, merunduk, kena), rintangan, garis finis, dan ikon nyawa lewat `tools/art/pixel_runner.py`; satu musik latar (132 BPM, 16 birama) dan 8 efek suara lewat `tools/audio/generate_runner_audio.py` (butuh numpy).
- Kunci level: terbuka setelah Mira the Memory Keeper mendapat minimal 1 bintang.

### Catatan penafsiran rancangan
- Tabel peluang lulus pada rancangan dihitung tanpa masa kebal; masa kebal 1,2 detik hanya sedikit mengubahnya dan tes simulasi memakai toleransi lebar (0,13) agar tidak rapuh.
- Keputusan terbuka diambil dengan nilai bawaan: tampak atas, kontrol geser saja, satu musik latar, nyawa Step 3 = 2, dan level 9 belum ditandai sebagai level terakhir.
- Tombol penyetel utama bila terasa terlalu sulit atau mudah: `runnerLives[2]`, `runnerSpeedEnd`, dan `runnerMinGapMs` di `runner_config.dart`.

### Teknis
- Logika murni dan terpisah dari Flame: `runner_track.dart` (pembuat lintasan, aturan, dan pendeteksi pelanggaran), `runner_run.dart` (mesin tahap; melapor ke `LevelSession` tepat sekali per step), `runner_swipe.dart` (detektor geser), konstanta di `runner_config.dart`, tata letak dan panggung di `runner_stage.dart`, HUD di `runner_hud.dart`.
- Tes baru di `test/levels/runner/`: konstanta (termasuk angka desimal di sumber), lintasan untuk ratusan seed, mesin tahap, detektor geser, simulasi pemain otomatis (galat 1, 3, 5%, pemain diam, pemain acak), dialog, registri, tata letak, aset, dan HUD. `app_flow_test`, `progress_test`, dan `audio_assets_test` disesuaikan untuk level ke-9; asersi versi 1.9.0 di tes memory dihapus (versi kini dicek di tes runner: 1.10.0+11).

## [1.9.0] - 2026-11-27

### Ditambahkan
- Level 8: Mira the Memory Keeper, game memori. Pad menyala berurutan dengan nada masing-masing; pemain mengulang urutan dengan mengetuk pad (papan ketik uji: 1 sampai 9).
- Tiga step: 4 pad (2x2), 6 pad (3x2), 9 pad (3x3). Ronde 5/6/7; panjang urutan mulai 3/4/5 dan bertambah 1 tiap ronde (akhir 7/9/11; total simbol 25/39/56). Tempo tampil 600/500/420 ms (menyala 70%).
- Nyawa 3/2/2 per step, tidak pulih antar ronde. Batas waktu ketuk 5/4/3 detik dan diulang tiap ketukan benar. Salah atau waktu habis: nyawa berkurang 1 dan urutan yang sama diputar ulang dari awal; nyawa habis: step gagal. Menang tiga step = 3 bintang.
- Urutan memakai `Random` yang disuntikkan dan diacak baru tiap percobaan; tidak ada tiga simbol sama berturut-turut dan semua pad muncul pada urutan ronde terakhir.
- Jeda: saat tahap tonton, lanjut memutar ulang urutan dari awal; saat tahap ketuk, ketukan benar dipertahankan dan timer diulang.
- Satu ketukan diproses per frame (sentuhan serentak: yang pertama saja). Pad memakai `Listener` pada pointer-down agar responsif.
- Karakter Mira (4 ekspresi), panggung, 9 pad dua bingkai dengan bentuk dan warna berbeda, ikon nyawa lewat `tools/art/pixel_memory.py`; 9 nada pad dan 4 efek suara lewat `tools/audio/generate_memory_audio.py` (butuh numpy). Tanpa musik latar.
- Kunci level: terbuka setelah Rhea the Drummer mendapat minimal 1 bintang.

### Catatan penafsiran rancangan
- Nada pad dibunyikan saat pad dinyalakan pada logika permainan; sinkron suara bersifat kosmetik dan tidak memengaruhi penilaian.
- Rancangan menyebut rata-rata bintang sekitar 2,0 untuk galat 3% per ketukan; perhitungan tepat dari aturan yang sama memberi sekitar 1,79, dan tes simulasi memakai angka itu.
- Pengaturan Step 3 (`memoryLives[2]`, `memoryRounds[2]`) adalah tombol utama bila level terasa terlalu sulit atau mudah.

### Teknis
- Logika murni dan terpisah dari Flame: `memory_sequence.dart` (pembuat urutan dan aturan), `memory_round.dart` (mesin tahap; melapor ke `LevelSession` tepat sekali per step), konstanta di `memory_config.dart`, tata letak di `memory_stage.dart`, HUD di `memory_hud.dart`.
- Tes baru di `test/levels/memory/`: konstanta (termasuk angka desimal di sumber), aturan urutan untuk ratusan seed, mesin tahap (alur, ketukan diabaikan, salah, timeout, nyawa, jeda), simulasi pemain (galat 1, 2, 3, 5%, pengetuk asal, rata-rata bintang), dialog, registri, tata letak, aset, dan HUD. `app_flow_test`, `progress_test`, dan `audio_assets_test` disesuaikan untuk level ke-8; asersi versi 1.8.0 di tes rhythm dipindah ke tes memory (1.9.0+10).
- `pixel_kit.py` mendapat spesifikasi Mira dan `pixel_bosses.py` memuatnya; boss lain tidak berubah.

## [1.8.0] - 2026-11-26

### Ditambahkan
- Level 7: Rhea the Drummer, game ritme empat jalur dengan tiga lagu tetap (Warm-up Groove 90 BPM, Street Beat 110 BPM, Final Encore 128 BPM) yang selalu sama dan bisa dilatih.
- Not jatuh 1,4 detik menuju garis ketuk. Empat pad menerima sentuhan serentak (multi-sentuh); papan ketik untuk uji di emulator: D F J K.
- Penilaian: PERFECT (selisih paling jauh 50 ms) bernilai 1, GOOD (paling jauh 110 ms) bernilai 0,5, MISS (lewat 130 ms) bernilai 0. Akurasi = jumlah nilai dibagi jumlah not. Ketukan yang tidak cocok dengan not mana pun diabaikan; satu ketukan hanya untuk satu not.
- Target akurasi lulus 60%, 70%, 78% (32, 48, 72 not; 0, 6, 12 pasangan bersamaan). Begitu target mustahil dicapai lagi, step langsung gagal tanpa menunggu lagu habis. Menang tiga step = 3 bintang.
- Combo hanya hiasan (komentar Rhea dan tampilan), tidak memengaruhi skor. Tanpa kemampuan tambahan dan tanpa kesulitan dinamis.
- Layar jeda punya pengatur offset suara (-150 sampai +150 ms, langkah 10 ms) yang tersimpan di perangkat. Setelah jeda, lagu dilanjutkan lewat hitung mundur 3 ketukan.
- Karakter Rhea (4 ekspresi), panggung, not, pad dua bingkai, dan garis ketuk lewat `tools/art/pixel_rhythm.py`; tiga lagu dan empat efek suara lewat `tools/audio/generate_rhythm_audio.py` (butuh numpy).
- Kunci level: terbuka setelah Mr. Lexi the Gambler mendapat minimal 1 bintang.

### Catatan penafsiran rancangan
- Jendela cocok 110 ms dan batas MISS 130 ms dipakai bersamaan: ketukan lebih dari 110 ms dari not terdekat di jalurnya diabaikan, dan not baru ditandai MISS setelah lewat 130 ms.
- Step 1 membatasi lompatan antar jalur paling jauh 2 supaya mudah dibaca.
- Akurasi sementara (dari not yang sudah dinilai) tampil di layar bersama garis ambang. Mengetuk asal tetap gagal di Step 1 (diuji), tetapi pemain yang menekan semua pad terus-menerus belum dibatasi khusus.

### Teknis
- Logika murni dan terpisah dari Flame: `rhythm_chart.dart` (pembuat lagu dengan seed tetap dan aturan), `rhythm_judge.dart` (penilai, satuan 0,1 ms agar batas tepat), `rhythm_run.dart` (mesin tahap dan pelaporan sesi), `rhythm_calibration.dart` (offset tersimpan), konstanta di `rhythm_config.dart`.
- Tes baru di `test/levels/rhythm/`: konstanta (termasuk angka desimal di sumber), batas jendela 50/110/130 ms, satu ketukan satu not, akurasi dan ambang, gagal dini, aturan lagu untuk ratusan seed, determinisme, pemain simulasi (galat 45, 60, 80 ms dan pengetuk asal), alur tahap dan sesi (3, 2, 1 bintang), jeda dan lanjut, kalibrasi, HUD, empat pad serentak, panel offset, dialog, tata letak, dan aset. `test/app/app_flow_test.dart`, `test/core/progress_test.dart`, dan `test/core/audio_assets_test.dart` disesuaikan untuk level ke-7.
- Kait baru di inti: `LevelGame.buildPauseExtras`, parameter `extra` pada `PauseOverlay`, dan baris `note` pada `StepBannerCard`.
- `pixel_kit.py` mendapat spesifikasi Rhea dan `pixel_bosses.py` memuatnya; boss lain tidak berubah. Berkas kosong `lib/levels/fight/1` dihapus.

## [1.7.0] - 2026-11-26

### Ditambahkan
- Level 6: Mr. Lexi the Gambler, tiga permainan peluang bertema pasar malam dengan chip bohongan (tanpa uang sungguhan).
- Step 1 Tebak Kartu (4 kartu, 1 kartu sial, peluang menang 75%), Step 2 Lempar Koin (kepala atau ekor, 50%), Step 3 Cangkir Tebak Bola (bola diacak di bawah 4 cangkir, 25%).
- Peluang tetap dan selalu tampil di layar: tidak ada bonus setelah kalah, tidak ada kesulitan dinamis, dan tidak ada riwayat yang dibaca. Menang tiga step berturut-turut memberi 3 bintang (peluang 9,4%), kalah di satu step mengakhiri sesi.
- Hasil ditentukan sebelum pemain memilih; animasi balik kartu, lemparan koin, dan acakan cangkir hanya hiasan. Pengacak diberikan dari luar sehingga bisa diuji dengan seed tetap.
- Karakter Mr. Lexi (topi tinggi, empat ekspresi), latar stan pasar malam, kartu (punggung, aman, sial), koin (kepala, ekor, putar), cangkir, bola, dan chip, semua dibuat lewat `tools/art/pixel_gambler.py`.
- Lima efek suara baru: balik kartu, lempar koin, geser cangkir, nada menang, dan dengung kalah (`tools/audio/generate_gambler_audio.py`).
- Akhir acakan cangkir: keempat cangkir menyatu jadi satu tumpukan di tengah (tak mungkin dilacak lagi), ditahan sebentar, lalu dijajarkan kembali dengan urutan diacak (bola tidak kembali ke posisi semula), sehingga ronde ini murni peluang.
- Istilah "Step" di Level 6 diganti "Round" (Round 1 sampai 3) dan pilihan KEPALA/EKOR baru muncul setelah banner ronde hilang.
- Kunci level: terbuka setelah Bima the Shooter mendapat minimal 1 bintang.
- Papan ketik untuk uji di emulator: angka 1 sampai 4 memilih, spasi atau Enter mengonfirmasi.

### Teknis
- Logika peluang murni di `luck_round.dart` (`CardRound`, `CoinRound`, `CupRound`, `CupShuffle`, `GamblerRun`) dan konstanta di `gambler_config.dart`, terpisah dari Flame supaya mudah dites.
- Tes baru di `test/levels/gambler/`: konstanta peluang, frekuensi 10.000 putaran per permainan, pemerataan posisi, tanpa bonus kekalahan, penempatan lebih dulu, pelaporan sesi (3, 2, 1, dan 0 bintang), registri, label peluang di HUD, tata letak meja, animasi, dan aset. `test/app/app_flow_test.dart` dan `test/core/progress_test.dart` disesuaikan untuk level ke-6.
- `pixel_kit.py` mendapat topi tinggi (`hat='tophat'`) dan `pixel_bosses.py` memuat Mr. Lexi; boss lain tidak berubah.

## [1.6.0] - 2026-11-25

### Ditambahkan
- Level 1: combo lebih variatif. Pukul, silang, lalu penutup kini berupa uppercut sungguhan (jongkok, melompat, tinju naik) dan bukan jab yang diulang.
- Pukul, silang, lalu tendang: tendangan yang ditekan setelah silang menjadi tendangan putar penutup yang menyambung langsung dan melempar lawan.
- Tendang + tendang: tendangan kedua yang ditekan di pemulihan atau jendela combo menjadi tendangan tinggi (9 damage, dorong 300, melempar lawan).
- Serangan tenaga: tahan tombol pukul (J di papan ketik) untuk menarik tinju dengan aura emas dan bar isi, lalu lepas. Isi minimal 0,5 detik (14 damage), penuh 1 detik (22 damage, gerak lambat singkat). Ayunannya sama dengan hantaman berat Rock dan berarmor, tetapi pemain rentan selama mengisi; terkena saat mengisi membatalkan isi.
- Reaksi Rock berbeda per pukulan: kepala tersentak (jab), tubuh terpukul (silang), dan terlempar (penutup, tendangan penutup, serangan berat).
- Rock punya animasi sendiri untuk Tendangan Putar dan pukulan terjang, lengkap dengan pose aba-abanya.
- Efek per pukulan: hit-stop, getar layar, dan percikan makin besar seiring combo; penutup combo diberi gerak lambat singkat, suara baru (`finisher.wav`), dan debu di kaki lawan.
- Hitungan combo di layar (x2 COMBO, x3 COMBO!) yang direset bila tidak mengenai selama 1,2 detik atau saat pemain terkena.
- 12 pose baru (total 33 bingkai): uppercut (3), reaksi ringan dan terhuyung, Tendangan Putar (2), terjang (2), tendangan tinggi, napas diam ketiga, dan langkah jalan keempat.

### Diubah
- Pinggul dan kaki petarung digambar ulang di seluruh pose: celana pendek selebar baju dengan sisi lurus sampai sekitar paha tengah, dua sendi pinggul terpisah, kaki keluar dari sudut bawah.
- Jalan kini 5 bingkai dan diam bernapas lewat 3 bingkai, lebih halus.
- Tombol pukul kini dijalankan saat dilepas (ketuk singkat di bawah 0,2 detik = pukulan biasa) agar bisa dibedakan dari tahan; batas ada di `chargeTapMs`.
- Angka pertarungan (damage, dorongan, lama terhenti, jendela waktu serangan) tidak berubah; klip baru memakai waktu yang sama dengan klip yang digantikan, dan uppercut mendapat maju 30 satuan agar jangkauan efektifnya sama.

### Diperbaiki
- Piksel kepala pada beberapa pose bolong atau bergaris karena pembulatan `round()` Python (.5 dibulatkan ke genap); kini dibulatkan tetap.

### Teknis
- Pose baru ditambahkan lewat `tools/art/fight_poses.py` lalu `pose_library.dart` dan lembar sprite dibuat ulang (`tools/art/pixel_fighters.py`); `finisher.wav` memakai generator acak sendiri sehingga SFX lain tidak berubah.
- Logika rasa pukulan dipisah ke `hit_feel.dart` dan logika ketuk atau tahan ke `punch_input.dart` agar bisa diuji; tes baru di `test/levels/fight/combo_test.dart`.

## [1.5.0] - 2026-11-25

### Ditambahkan
- Level 5: Bima the Shooter (panahan). Tahan tombol TARIK sampai meter penuh, lalu lepas untuk menembak.
- Bidikan yang terus bergoyang dan makin gemetar jika ditahan terlalu lama, dengan indikator kuning saat akan kena emas.
- Skor cincin 10, 8, 6, 4, 2 dengan batas 9 detik per tembakan.
- Tiga step kesulitan: Mudah (6 panah, target 44), Sedang (7 panah, target 46, angin), Sulit (8 panah, target 50, angin kencang dan papan bergerak).
- Karakter Bima dengan empat ekspresi, latar lapangan panahan, HUD piksel, penunjuk angin, dan dialog.
- Empat efek suara baru: tarik busur, lepas, tancap, dan kena emas.
- Kunci level: terbuka setelah Cooking Champion mendapat minimal 1 bintang.
- Tes untuk skor cincin, fisika tembakan, simulasi bot, dialog, dan aset.
- Panduan tuning di PANDUAN_PENGEMBANGAN.md dan bagian 16 di PIXEL_ART_STYLE.md.

### Diubah
- Registry level kini berisi 5 level; tes progres dan tes alur disesuaikan.

### Diperbaiki
- Layar error merah sesaat saat Level 5 dimulai, diulang ("Main lagi"), atau di-restart: HUD membaca konfigurasi step sebelum game selesai dimuat (`LateInitializationError` pada `ArcheryGame._config`).
- Menghapus import `dart:ui` yang tidak perlu di `archery_test.dart`.

## [1.4.0] - 2026-11-08

### Tampilan
- **Seluruh game kini bergaya pixel art 48 px**: menu utama, storyboard, pilih level, intro boss, jeda dan hasil, HUD Level 2 sampai 4, ikon aplikasi, dan Level 1.
- Font piksel `PixelChampion` (huruf besar) dan komponen UI bersama (bingkai, tombol, bintang, gembok, hati, bar progres).
- Boss Bob, Asep, dan Chef punya empat ekspresi (diam, kaget, tertawa, kalah) dalam gaya baru.
- Aset Level 4 (16 ikon bahan, 3 stasiun masak, latar dapur) bergaya piksel.
- Level 1: sprite pemain dan Rock per pose (21 bingkai), arena Colosseum piksel, obor, percikan, pisau, bar HP berblok, tombol kontrol dengan ikon piksel.
- Ikon aplikasi baru (wajah pemain di depan sinar matahari).

### Teknis
- Logika dan waktu pertarungan tidak berubah; hanya tampilan yang memakai sprite per bingkai (`PoseClip.sampleStepped`, `FighterBody.frameIndex`).
- Generator aset piksel di `tools/art/` (`pixel_all.py`); generator stickman lama dihapus.
- Panduan gaya terkunci di `docs/PIXEL_ART_STYLE.md`.
- Workflow rilis memeriksa versi `pubspec.yaml` sama dengan tag, menamai APK dengan versi, dan memakai catatan dari bagian ini.

## [1.3.0]

- Level 4 Cooking Champion: pesanan acak, geser bahan ke Talenan, Panci, atau Wajan, cooking check (ketuk, jaga suhu, jarum emas), penalti dan bonus waktu.

## [1.2.0]

- Level 3 Asep the Mazelogist: labirin acak tiga ukuran, tombol arah, batas waktu.

## [1.1.0]

- Level 1 dilengkapi efek suara, musik latar, getar, dan slow-motion KO.
- Optimasi performa efek dan workflow rilis APK otomatis di GitHub.

## [1.0.0]

- Rilis awal: menu, cerita, pilih level, Level 1 (tempur) dan Level 2 (kuis Bob the Genius).
