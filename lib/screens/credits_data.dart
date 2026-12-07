/// Satu bagian kredit: judul dan baris-barisnya.
class CreditSection {
  const CreditSection(this.title, this.lines);

  final String title;
  final List<String> lines;
}

/// Anggota tim: nama, lalu "NIM - Peran", dengan baris kosong sebagai pemisah antar-orang.
/// Daftar kosong = bagian TIM tidak ditampilkan.
const List<String> creditTeam = <String>[
  'RAMDHANY SUNARTO',
  '1152800005 - Developer',
  '',
  'GILANG PUTRA WARDANA',
  '1152800013 - Developer',
  '',
  'MUHAMMAD ANDI RIZKY MAULANA IBRAHIM',
  '1152800022 - Developer',
];

/// Urutan kredit dari atas ke bawah. Semua teks ASCII (font pixel tidak punya aksen).
const List<CreditSection> credits = <CreditSection>[
  CreditSection('CHAMPION ANTHOLOGY', ['Kumpulan sembilan minigame', 'dan satu Grandmaster.']),
  CreditSection('PROYEK', ['Kewirausahaan Lanjut - Kelas A', 'Program Studi Informatika', 'Institut Teknologi Indonesia']),
  CreditSection('TIM', creditTeam),
  CreditSection('SPECIAL THANKS', ['Claude']),
  CreditSection('TEKNOLOGI', ['Flutter dan Dart', 'Flame (mesin game)', 'Riverpod', 'go_router', 'flame_audio / audioplayers', 'shared_preferences']),
  CreditSection('TERIMA KASIH', ['Para juara yang kau kalahkan,', 'dan kamu yang sudah sampai di sini.']),
];
