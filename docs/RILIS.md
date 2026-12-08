# Panduan Rilis

## Sebelum rilis (di laptop)

```bash
git pull
flutter pub get
dart run flutter_launcher_icons      # hanya jika ikon berubah, lalu uninstall app lama di HP
flutter analyze                      # harus bersih (info pun dianggap gagal oleh workflow)
flutter test                         # semua lulus
flutter run                          # coba alur penuh di HP: menu, cerita, 9 level, jeda, hasil
```

Daftar cek singkat di HP:

- Menu dan cerita tampil, tombol Main, Lewati, dan Lanjut bekerja.
- Peta: semua sembilan lawan bisa diketuk dan kartunya terbuka (nama, bintang, kesulitan, ucapan, cara main, Mulai); ketuk area gelap, Tutup, atau tombol Kembali menutup kartu dulu.
- Peta: bintang tiap node dan total di bilah atas cocok dengan hasil bermain; node tanpa bintang berdenyut beberapa kali lalu diam.
- Peta: membuka peta kembali ke lawan yang terakhir dimainkan; gulir mulus tanpa teks terpotong di layar kecil.
- Node Grandmaster: terkunci di bawah 27 bintang (kartu menampilkan kekurangan bintang); di 27 bintang (semua minigame 3 bintang) kartunya punya tombol Mulai. Akhir cerita kini lima panel.
- Remix: sembilan minigame muncul sekali tiap putaran dalam urutan acak; tiap remix singkat; gagal tetap lanjut; jeda antar-remix menampilkan hasil; hasil akhir menampilkan bintang bonus (1-3 lulus = 1, 4-6 = 2, 7-9 = 3).
- Remix: layar fight berpindah ke landscape lalu kembali ke potret pada remix berikutnya; tombol Kembali dan Jeda berfungsi di tiap remix; Ulangi memulai putaran baru.
- Bintang bonus ikut total di bilah atas; angka berwarna neon bila melebihi maksimum (mis. 30/27).
- Pasang di atas versi lama: bintang lama tetap terbaca.
- Level 1 sampai 9 bisa dimainkan sampai menang dan kalah; jeda, Ulangi, dan Keluar bekerja.
- Suara (SFX dan musik) dan getar masuk akal; tombol suara di jeda bekerja.
- Tidak ada layar putih atau teks terpotong di layar kecil.

## Menyiapkan versi

1. `pubspec.yaml`: naikkan `version:` (mis. `1.4.0+5`; nomor setelah `+` naik tiap rilis).
2. `CHANGELOG.md`: tambah bagian `## [1.4.0] - tanggal` di atas bagian lama. Workflow memakai bagian ini sebagai catatan rilis.
3. Commit:

```bash
git add .
git commit -m "chore: rilis 1.4.0"
git push
```

## Membuat rilis

```bash
git tag v1.4.0
git push --tags
```

Tag harus sama dengan versi di `pubspec.yaml` (tanpa `+nomorBuild`), kalau tidak workflow berhenti dengan pesan yang jelas.
Buka tab **Actions** di GitHub dan tunggu "Release APK" selesai (beberapa menit). Hasilnya muncul di **Releases** dengan nama
`champion-anthology-v1.4.0.apk` dan catatan dari `CHANGELOG.md`.

## Jika workflow gagal

| Gejala | Sebab dan perbaikan |
|---|---|
| "Versi di pubspec.yaml ... tidak sama dengan tag" | Naikkan versi di `pubspec.yaml`, commit, lalu pindahkan tag (di bawah) |
| `flutter analyze` merah | Jalankan lokal, perbaiki (info pun dihitung), commit, pindahkan tag |
| `flutter test` merah | Jalankan lokal dan perbaiki, commit, pindahkan tag |
| Rilis gagal dibuat (izin) | Settings, Actions, General, Workflow permissions: pilih "Read and write permissions" |

Memindahkan tag ke commit baru:

```bash
git tag -d v1.4.0
git push origin :refs/tags/v1.4.0
git tag v1.4.0
git push --tags
```

Jika sempat muncul rilis setengah jadi di halaman Releases, hapus dulu di sana.

## Catatan

- APK ditandatangani dengan kunci debug bawaan Flutter: bisa dipasang manual (izinkan sumber tidak dikenal), tetapi **tidak bisa diunggah ke Play Store**. Untuk Play Store perlu keystore rilis, `key.properties`, dan konfigurasi `signingConfigs` di `android/app/build.gradle.kts`.
- Jangan commit file keystore atau `key.properties` ke repositori.
- Akhir cerita: setelah Remix 3 bintang, tombol Akhir cerita tampil di layar hasil; empat panel muncul satu per satu, Lanjut membuka Kredit, Kembali di Kredit menuju peta.
- Remix: semua lawan (boss tiap level, sprite Rock di Fight) tampil sebagai Grandmaster bertopeng; cek tiap ekspresi boss muncul sebagai Grandmaster dan HUD Fight bertuliskan MASTER.
- Ancestor: DEV lalu END membuka slide Ancestor di kartu (atau 3 bintang Remix dan 3 bintang peta itu sendiri). Kartu Grandmaster punya tombol Kredit setelah Remix 3 bintang. Mulai: level naik tanpa batas; gagal mengulang level yang sama; setelah dua gagal muncul Lewati level (iklan); level tertinggi tersimpan setelah keluar dan masuk lagi.
- Iklan tiruan: interstitial muncul di layar hasil setelah 3 menit bermain di mode Ancestor, tombol Lewati muncul beberapa detik; banner tampil di peta.
- Audio: setelah Remix selesai, main Rhea dan level lain beberapa kali; tidak boleh crash.
- Kredit: hanya terbuka lewat akhir cerita (tidak ada di menu utama); bergulir otomatis, Kembali menuju peta.
- Remix Runner: rintangan rapat (hanya 1-2 celah per baris) tetapi selalu ada jalur yang bisa dilewati; Remix Gambler memunculkan Lempar Koin.
