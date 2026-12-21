"""The owner's own recordings (a pencil on a paper book, 21 December) made ready for the game: mono 44.1 kHz,
started 6 ms before the tap, cut to 0.35 s with a fade, rumble below 70 Hz removed, every tap brought to the same
peak (-3 dB) so variants sound alike in loudness. Usage: python tools/sound/recorded.py <folder> <out folder>
writes <out>/tap_<n>.ogg for every sonido_<n>.wav, and prints each one's level before and after.
With --pages (page turns, sustained rustles up to a second): kept whole from the first sound until it falls 45 dB
below its loudest, with a short fade, and brought to the same average loudness (RMS of the sounding part, -26 dB)
instead of the same peak; written as page_<n>.ogg."""
import os, subprocess, sys, wave
import numpy as np

RATE = 44100
PRE, LONG, FADE, PEAK = .006, .35, .15, -3.0


def load(path: str) -> np.ndarray:
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-ac", "1", "-ar", str(RATE), "-af", "highpass=f=70",
                          "-f", "f32le", "-"], check=True, capture_output=True).stdout
    return np.frombuffer(raw, dtype=np.float32).copy()


def ready(x: np.ndarray) -> np.ndarray:
    on = int(np.argmax(np.abs(x) > np.abs(x).max() * .1))
    a = max(0, on - int(PRE * RATE))
    y = x[a:a + int(LONG * RATE)]
    y = np.pad(y, (0, max(0, int(LONG * RATE) - len(y))))
    n = int(FADE * RATE)
    y[-n:] *= np.linspace(1, 0, n) ** 2
    y[:32] *= np.linspace(0, 1, 32)  # no click where the cut starts
    return y * (10 ** (PEAK / 20) / max(1e-9, np.abs(y).max()))


RMS = -26.0


def ready_page(x: np.ndarray) -> np.ndarray:
    hop = RATE // 200
    r = np.array([np.sqrt(np.mean(x[j:j + hop] ** 2)) + 1e-9 for j in range(0, len(x) - hop, hop)])
    db = 20 * np.log10(r)
    live = np.where(db > db.max() - 45)[0]
    a = max(0, live[0] * hop - int(.01 * RATE))
    b = min(len(x), (live[-1] + 1) * hop + int(.03 * RATE))
    y = x[a:b].copy()
    n = min(len(y) // 3, int(.08 * RATE))
    y[-n:] *= np.linspace(1, 0, n) ** 2
    y[:64] *= np.linspace(0, 1, 64)
    loud = db[live[0]:live[-1] + 1]
    level = 20 * np.log10(np.sqrt(np.mean((10 ** (loud / 20)) ** 2)))
    y *= 10 ** ((RMS - level) / 20)
    return y / max(1.0, np.abs(y).max() / .95)  # never past -0.4 dB


def main() -> None:
    pages = "--pages" in sys.argv
    args = [a for a in sys.argv[1:] if a != "--pages"]
    src, out = args[0], args[1]
    os.makedirs(out, exist_ok=True)
    for f in sorted(os.listdir(src)):
        if not (f.startswith("sonido_") and f.endswith(".wav")): continue
        n = f[len("sonido_"):-4]
        x = load(os.path.join(src, f))
        y = ready_page(x) if pages else ready(x)
        dst = os.path.join(out, f"{'page' if pages else 'tap'}_{n}.ogg")
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(RATE), "-ac", "1", "-i", "-",
                        "-c:a", "libvorbis", "-q:a", "6", dst], input=y.astype(np.float32).tobytes(), check=True)
        print(f"{f}: peak {20 * np.log10(np.abs(x).max()):.1f} dB -> {20 * np.log10(np.abs(y).max()):.1f} dB, {len(y) / RATE:.2f} s, {dst}")


if __name__ == "__main__":
    main()
