class StoryPanel {
  const StoryPanel({required this.image, required this.caption});

  final String image;
  final String caption;
}

/// Urutan cerita: 1 (atas) -> 2 (tengah, lebar) -> 3 (kiri bawah) -> 4 (kanan bawah).
/// Ganti gambar dengan menimpa file panel_*.png; ubah kalimat di sini.
const storyPanels = <StoryPanel>[
  StoryPanel(
    image: 'assets/images/story/panel_1.png',
    caption: 'Dunia ada di tangan para juara...',
  ),
  StoryPanel(
    image: 'assets/images/story/panel_2.png',
    caption: 'Tiap bidang punya masternya sendiri.',
  ),
  StoryPanel(
    image: 'assets/images/story/panel_3.png',
    caption: 'Tapi hanya satu yang jadi juara utama.',
  ),
  StoryPanel(
    image: 'assets/images/story/panel_4.png',
    caption: 'Aku akan mengalahkan mereka semua!',
  ),
];

/// Akhir cerita: tampil setelah Remix Grandmaster ditamatkan dengan 3 bintang. Tata letak sama dengan intro.
/// Identitas Grandmaster sengaja tetap misteri.
const endingPanels = <StoryPanel>[
  StoryPanel(
    image: 'assets/images/story/ending_1.png',
    caption: 'Sembilan juara. Sembilan ujian. Semuanya kulewati.',
  ),
  StoryPanel(
    image: 'assets/images/story/ending_2.png',
    caption: 'Topeng sang Grandmaster pun retak...',
  ),
  StoryPanel(
    image: 'assets/images/story/ending_3.png',
    caption: 'Tahta ini kini milikmu.',
  ),
  StoryPanel(
    image: 'assets/images/story/ending_4.png',
    caption: 'Juara baru telah lahir!',
  ),
  StoryPanel(
    image: 'assets/images/story/ending_5.png',
    caption: 'Namun di balik tahta ini, para Ancestor menunggu. Jumlah mereka tak berujung...',
  ),
];
