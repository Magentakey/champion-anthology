/// Saklar level yang disimpan tapi tidak dimainkan.
///
/// Level Fight ("Rock the Fighter") disimpan dulu: seluruh kodenya (lib/levels/fight/), sprite, dan tes tetap ada,
/// tetapi slot Level 1 di peta kini dipakai Tap Refleks (Tika the Tapper, lib/levels/reflex/). Ubah ke `true`
/// untuk mengembalikan Fight ke slot Level 1 (id slot tetap 'fight', jadi bintang tersimpan ikut terbawa).
const bool kFightEnabled = false;
