/// SEMENTARA (alat uji): tombol DEV di bilah atas peta. Ketukan pertama membuka node Grandmaster tanpa 20 bintang;
/// setelah itu tombolnya berganti menjadi END, yang langsung menampilkan hasil Remix 3 bintang (dan tombol
/// Akhir cerita) seolah Remix sudah ditamatkan, tanpa menyimpan bintang apa pun.
/// Untuk menghapus: ubah menjadi `false`, atau hapus berkas ini dan semua baris bertanda `DEV-UNLOCK`
/// (di `lib/screens/map/map_screen.dart`, `lib/screens/remix_screen.dart`, dan `lib/app/router.dart`).
const bool kDevUnlock = true;
