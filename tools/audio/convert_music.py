"""Ubah musik latar WAV di assets/audio menjadi OGG Vorbis (jauh lebih kecil), lalu hapus WAV-nya.

Pakai:  python tools/audio/convert_music.py   (butuh ffmpeg di PATH)
Jalankan setelah generate_*_audio.py. SFX pendek tetap WAV (latensi rendah dan kecil), hanya musik latar di sini.
"""
import pathlib
import subprocess
import sys

AUDIO = pathlib.Path(__file__).resolve().parents[2] / 'assets' / 'audio'
MUSIC = ['fight_bgm', 'runner_bgm', 'rhythm_step1', 'rhythm_step2', 'rhythm_step3', 'menu_bgm', 'ancestor_bgm']


def main():
    for name in MUSIC:
        src = AUDIO / f'{name}.wav'
        if not src.exists():
            continue
        dst = AUDIO / f'{name}.ogg'
        subprocess.run(
            ['ffmpeg', '-y', '-v', 'error', '-i', str(src), '-c:a', 'libvorbis', '-q:a', '4', str(dst)],
            check=True,
        )
        src.unlink()
        print(f'{name}: {dst.stat().st_size // 1024} KB')


if __name__ == '__main__':
    sys.exit(main())
