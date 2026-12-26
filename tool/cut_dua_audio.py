"""Cut one clip per dua from Sulayman al-Shuwayhi's reading of Hisn al-Muslim.

The MP3 frames are copied as they are (no re-encoding, no filters), so the sound is unchanged.
Each boundary snaps to the quietest moment near the time given here. The full chapter files are
not kept in this repository (publisher's request): download them from the page below first.

Source: https://islamhouse.com/ar/audios/2799103/
Usage: python3 tool/cut_dua_audio.py <dir with ar_NNN_Hisn_Almuslim_Alshwehi.mp3>   (needs ffmpeg, numpy)
"""
import pathlib
import subprocess
import sys

import numpy as np

SRC = pathlib.Path(sys.argv[1])
OUT = pathlib.Path(__file__).resolve().parent.parent / 'assets/audio/duas'
RATE, STEP = 16000, 160  # 10 ms steps

# dua id: (chapter file, search window for the start, search window for the end or None = end of file)
# No clip for `sneezing` and `forgiveness`: the reader joins them to the words before them.
CLIPS = {
    'before_eating': (70, (6.0, 6.5), (7.2, 7.8)),
    'forgot_bismillah': (70, (11.1, 11.25), (13.9, 14.8)),
    'bless_food': (70, (19.5, 19.95), (24.8, 25.3)),
    'after_eating': (71, (2.3, 2.7), (11.6, 12.7)),
    'before_sleep': (30, (214.6, 215.2), (218.9, 219.7)),
    'sleep_protect': (30, (209.8, 210.5), (214.6, 215.2)),
    'waking_up': (3, (2.6, 3.1), (9.2, 9.9)),
    'entering_home': (13, (2.6, 3.1), (11.75, 12.15)),
    'leaving_home': (12, (3.2, 3.7), (10.6, 11.5)),
    'getting_dressed': (4, (2.2, 2.8), None),
    'entering_mosque': (15, (2.6, 3.1), None),
    'leaving_mosque': (16, (2.6, 3.2), None),
    'entering_bathroom': (8, (3.1, 3.7), None),
    'leaving_bathroom': (9, (2.5, 3.3), None),
    'before_wudu': (10, (2.3, 2.9), None),
    'after_wudu': (11, (3.4, 3.9), (13.5, 14.1)),
    'after_wudu_2': (11, (13.5, 14.1), (20.7, 21.7)),
    'riding': (96, (2.2, 2.6), None),
    'anger': (83, (1.5, 1.9), None),
    'frightened': (127, (2.4, 2.8), None),
    'pleased': (29, (343.9, 344.4), (354.75, 355.2)),
    'sneeze_reply': (78, (10.5, 11.0), (12.0, 12.5)),
    'sneeze_answer': (79, (4.7, 5.1), None),  # same words, read on their own in this chapter
    'thanks': (88, (4.1, 4.65), None),
    'rain': (65, (2.9, 3.2), None),
    'breaking_fast': (69, (3.0, 3.45), (9.95, 10.3)),
}


def loudness(path):
    raw = subprocess.run(['ffmpeg', '-v', 'error', '-i', path, '-ac', '1', '-ar', str(RATE), '-f', 's16le', '-'],
                         check=True, capture_output=True).stdout
    a = np.frombuffer(raw, np.int16).astype(float) / 32768
    p = (a[:len(a) // STEP * STEP].reshape(-1, STEP) ** 2).mean(1)
    return 10 * np.log10(np.convolve(p, np.ones(6) / 6, 'same') + 1e-9)


def quietest(db, window):
    lo, hi = (round(t * RATE / STEP) for t in window)
    i = lo + int(np.argmin(db[lo:hi]))
    return i * STEP / RATE, db[i]


if __name__ == '__main__':
    OUT.mkdir(parents=True, exist_ok=True)
    levels = {}
    for name, (chapter, start, end) in CLIPS.items():
        path = SRC / f'ar_{chapter:03d}_Hisn_Almuslim_Alshwehi.mp3'
        if chapter not in levels:
            levels[chapter] = loudness(path)
        db = levels[chapter]
        a, da = quietest(db, start)
        b, d_b = quietest(db, end) if end else (len(db) * STEP / RATE, float('nan'))
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-ss', f'{a:.3f}', '-to', f'{b:.3f}', '-i', path,
                        '-map', '0:a', '-c', 'copy', '-map_metadata', '-1', OUT / f'{name}.mp3'], check=True)
        print(f'{name:18} {a:7.2f} ({da:.0f} dB) -> {b:7.2f} ({d_b:.0f} dB)')
