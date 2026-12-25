"""Arcanum's sounds, cut from the owner's sound library and made ready for the game.

Every sound comes from a pack whose licence lets us ship it: Kenney (CC0) and the Sonniss #GameAudioGDC bundle 2026
(royalty-free, no attribution needed). Packs with no licence we could find are left out until the owner confirms them.
Each recipe takes a source (or several variants), cuts a piece (from a start, or around the loudest moment), trims the
silence, evens the loudness, fades the ends (or crossfades a loop so it repeats without a seam) and writes Ogg Vorbis to
godot/assets/sounds/<id>_<n>.ogg. The organ's four tones are made here from sine harmonics (no source at all).
The table of what plays when, and how loud, is godot/data/sound_data.gd; this file only makes the files.

Usage: python tools/sound/make.py <sound library folder> [only-these-ids...]
Needs ffmpeg on the PATH and numpy.
"""
import glob
import os
import subprocess
import sys

import numpy as np

SR = 44100
OUT = os.path.join("godot", "assets", "sounds")

K_IF = "kenney_interface-sounds/Audio/"
K_RPG = "kenney_rpg-audio/Audio/"
K_IMP = "kenney_impact-sounds/Audio/"
SON = "sonniss_gdc2026/**/"

# id: {src: [patterns], start, len, pick ('loudest' cuts around the loudest moment), db (loudness), loop, fade}
RECIPES = {
    # the interface and the grimoire
    "ui_click": {"src": [K_IF + "click_00[1-3].ogg"], "db": -20},
    "ui_back": {"src": [K_IF + "back_00[1-2].ogg"], "db": -20},
    "book_open": {"src": [K_RPG + "bookOpen.ogg"], "db": -18},
    "book_close": {"src": [K_RPG + "bookClose.ogg"], "db": -18},
    "page": {"src": [K_RPG + "bookFlip[1-3].ogg"], "db": -19},
    # you
    "step": {"src": [K_RPG + "footstep0[0-9].ogg"], "db": -24},
    "cast": {"src": [SON + "WINDDsgn_Wind, Rush, Whoosh, Long x5 01*.wav"], "len": .7, "db": -19, "fade": .25},
    "dash": {"src": [SON + "WINDDsgn_Wind, Rush, Whoosh, Long x5 01*.wav"], "len": .5, "db": -18, "fade": .2},
    "hurt": {"src": [K_IMP + "impactPunch_medium_00[0-4].ogg"], "db": -17},
    # an overcrit as it leaves you (v0.76): a crystal ping, higher for a double overcrit (pitch in Sound.play)
    "overcrit": {"src": [K_IMP + "impactGlass_light_00[0-4].ogg"], "db": -18},
    "fall": {"src": [K_IMP + "impactWood_heavy_00[0-4].ogg"], "db": -15},
    "level": {"src": [SON + "DSGNStngr_Power Up Bright*.wav"], "db": -17, "fade": .4},
    "learn": {"src": [SON + "MAGAngl_Magic Light Spell*.wav"], "len": 2.6, "db": -18, "fade": .8},
    "chest": {"src": [K_RPG + "metalLatch.ogg", K_RPG + "doorOpen_1.ogg"], "db": -18},
    # a house door (v0.76.1)
    "door_open": {"src": [K_RPG + "doorOpen_[1-2].ogg"], "db": -20},
    "door_close": {"src": [K_RPG + "doorClose_[1-4].ogg"], "db": -20},
    "door_locked": {"src": [K_RPG + "metalLatch.ogg"], "db": -20},
    # spells striking, by element
    "hit_fire": {"src": [SON + "EXPLDsgn_Explosion Small*.wav", SON + "FIREWhsh_Whoosh Fire*.wav"], "len": 1.1, "db": -17, "fade": .4},
    "hit_water": {"src": [SON + "WATRMisc_Water, Liquid Impact*.wav", SON + "WATRImpt_Impact Water*.wav"], "len": 1.0, "db": -18, "fade": .35},
    "hit_lightning": {"src": [SON + "ELECArc_ArcDesign15*.wav", SON + "ELECMisc_Impact Electric*.wav"], "len": .9, "db": -19, "fade": .3},
    "hit_frost": {"src": [SON + "ICEBrk_Skill Freeze*.wav", SON + "ice, crack, ice block*.wav"], "len": 1.0, "pick": "loudest", "db": -18, "fade": .35},
    "hit_earth": {"src": [K_IMP + "impactMining_00[0-4].ogg"], "db": -16},
    "hit_steel": {"src": [K_IMP + "impactMetal_heavy_00[0-4].ogg"], "db": -18},
    "hit_wind": {"src": [SON + "WINDDsgn_Wind, Rush, Whoosh, Long x5 01*.wav"], "start": .25, "len": .55, "db": -19, "fade": .25},
    "hit_sand": {"src": [K_IMP + "impactSoft_heavy_00[0-4].ogg"], "db": -16},
    "hit_plant": {"src": [K_IMP + "impactWood_medium_00[0-4].ogg"], "db": -17},
    "hit_steam": {"src": [SON + "FIREBurn_Loop Elements Fire*.wav"], "start": 2, "len": .8, "db": -20, "fade": .35},
    "die": {"src": [K_IMP + "impactPunch_heavy_00[0-4].ogg"], "db": -17},
    # the Sky Spire
    "wind_loop": {"src": [SON + "WINDInt_Loop Weather Wind Whipping*.wav"], "loop": True, "db": -24},
    "gust": {"src": [SON + "WINDTonl_Wind Strong Gusts*.wav"], "pick": "loudest", "len": 2.4, "db": -19, "fade": .8},
    "gust_warn": {"src": [SON + "WINDInt_ChimneyWind05*.wav"], "pick": "loudest", "len": 1.3, "db": -24, "fade": .5},
    "creak": {"src": [K_RPG + "creak[1-3].ogg"], "db": -21},
    "grille": {"src": [SON + "METLFric_Large Metal Box, Drag*.wav"], "pick": "loudest", "len": 2.2, "db": -18, "fade": .6},
    "latch": {"src": [SON + "MECHLtch_Click Deep Mechanism*.wav"], "db": -16},
    "drawbridge": {"src": [SON + "WOODImpt_Wooden Hit, Dark, Heavy*.wav"], "pick": "loudest", "len": 2.0, "db": -15, "fade": .8},
    "bell": {"src": [K_IMP + "impactBell_heavy_00[0-4].ogg"], "db": -16},
    "rod": {"src": [SON + "ELECArc_ArcPowerUpDesign04*.wav"], "len": 3.0, "db": -17, "fade": .8},
    "thunder": {"src": [SON + "THUN_Interior Thunder Rumble*.wav"], "pick": "loudest", "len": 4.0, "db": -16, "fade": 1.5},
    "waystone": {"src": [SON + "UIMisc_Kalimba 3 Up*.wav"], "db": -19, "fade": .4},
    "current": {"src": [SON + "magic, energy flow, astral travel*.wav"], "start": 10, "len": 9, "loop": True, "db": -25},
    # the capital's workshops (v0.99); the falls are made here, below
    "hammer": {"src": [K_IMP + "impactMetal_medium_00[0-4].ogg"], "db": -21},
    "mallet": {"src": [K_IMP + "impactWood_light_00[0-4].ogg"], "db": -21},
    "furnace": {"src": [SON + "FIRECrkl_Fire Crackling, Popping, Witch*.wav"], "start": 4, "len": 11, "loop": True, "db": -25},
    "canal": {"src": [SON + "WATRLap_Summer Tennessee Lake Dock*.wav"], "start": 5, "len": 12, "loop": True, "db": -27},
    # the quarter that goes quiet (v0.111): a pipe that groans as its water is shut; the rest of it is made here, below
    "groan": {"src": [SON + "METLFric_Large Metal Box, Drag*.wav"], "start": 3, "len": 2.6, "db": -23, "fade": 1.2},
    "burst": {"src": [SON + "DSGNBram____Cinematic Horn Braam, Epic, Cinematic, Dark, Instrument, Huge-32*.wav"], "len": 6, "db": -15, "fade": 2.0},
    "burst_magic": {"src": [SON + "magic, energy flow, astonishment*.wav"], "len": 5, "db": -18, "fade": 2.0},
}

# the organ in the hall: four tones of the bells' tune, made from harmonics (frequencies in Hz)
ORGAN = {"organ_0": 196.0, "organ_1": 233.08, "organ_2": 261.63, "organ_3": 293.66}


def decode(path: str) -> np.ndarray:
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-ac", "1", "-ar", str(SR), "-f", "f32le", "-"], capture_output=True, check=True).stdout
    return np.frombuffer(raw, dtype=np.float32).copy()


def encode(x: np.ndarray, out: str) -> None:
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(SR), "-ac", "1", "-i", "-", "-c:a", "libvorbis", "-q:a", "5", out],
                   input=x.astype(np.float32).tobytes(), check=True)


def rms(x: np.ndarray) -> float:
    return float(np.sqrt(np.mean(x * x) + 1e-12))


def loudest_at(x: np.ndarray, win: float = .05) -> int:
    n = int(SR * win)
    if len(x) <= n: return 0
    e = np.convolve(x * x, np.ones(n) / n, mode="valid")
    return int(np.argmax(e))


def trim(x: np.ndarray, floor_db: float = -48) -> np.ndarray:
    th = 10 ** (floor_db / 20) * max(1e-6, float(np.max(np.abs(x))))
    idx = np.where(np.abs(x) > th)[0]
    return x[idx[0]: idx[-1] + 1] if len(idx) else x


def fade(x: np.ndarray, fin: float, fout: float) -> np.ndarray:
    x = x.copy()
    a, b = min(len(x), int(SR * fin)), min(len(x), int(SR * fout))
    if a: x[:a] *= np.linspace(0, 1, a)
    if b: x[-b:] *= np.linspace(1, 0, b) ** 2
    return x


def seamless(x: np.ndarray, cross: float = .6) -> np.ndarray:
    """A loop: the last `cross` seconds fade into the first, so the end meets the start."""
    c = min(int(SR * cross), len(x) // 3)
    head, body, tail = x[:c], x[c:-c], x[-c:]
    t = np.linspace(0, 1, c)
    return np.concatenate([body, tail * np.cos(t * np.pi / 2) + head * np.sin(t * np.pi / 2)])


def level(x: np.ndarray, db: float) -> np.ndarray:
    """Even loudness: the loudest tenth of a second at `db` dBFS RMS, and never a peak over -1 dBFS."""
    n = int(SR * .1)
    loud = rms(x) if len(x) <= n else max(rms(x[i:i + n]) for i in range(0, len(x) - n, n // 2))
    x = x * (10 ** (db / 20) / max(loud, 1e-6))
    peak = float(np.max(np.abs(x)))
    return x * (10 ** (-1 / 20) / peak) if peak > 10 ** (-1 / 20) else x


def make(sid: str, r: dict, lib: str) -> int:
    files = []
    for pat in r["src"]:
        files += sorted(glob.glob(os.path.join(lib, pat), recursive=True))
    if not files:
        print(f"  {sid}: no source found for {r['src']}")
        return 0
    for old in glob.glob(os.path.join(OUT, f"{sid}_*.ogg")): os.remove(old)
    n = 0
    for f in files:
        x = decode(f)
        if r.get("pick") == "loudest":
            at = max(0, loudest_at(x) - int(SR * .08))
            x = x[at: at + int(SR * r.get("len", 2))]
        else:
            s = int(SR * r.get("start", 0))
            x = x[s: s + int(SR * r["len"])] if "len" in r else x[s:]
        x = trim(x) if not r.get("loop") else x
        x = level(x, r.get("db", -18))
        x = seamless(x) if r.get("loop") else fade(x, .004, r.get("fade", .03))
        encode(x, os.path.join(OUT, f"{sid}_{n}.ogg"))
        n += 1
    return n


def organ(sid: str, f0: float) -> None:
    t = np.arange(int(SR * 2.6)) / SR
    x = np.zeros_like(t)
    # a pipe: the fundamental, its octaves and a fifth, a little breath, and a slow swell and release
    for mult, amp in [(1, 1), (2, .55), (3, .22), (4, .3), (6, .08), (8, .12)]:
        x += amp * np.sin(2 * np.pi * f0 * mult * t * (1 + .0015 * np.sin(2 * np.pi * 5.2 * t)))
    rng = np.random.default_rng(int(f0))
    x += .015 * np.convolve(rng.standard_normal(len(t)), np.ones(40) / 40, mode="same")
    env = np.minimum(1, t / .12) * np.minimum(1, np.maximum(0, (2.6 - t) / .9))
    encode(level(x * env, -17), os.path.join(OUT, f"{sid}_0.ogg"))


def falls() -> None:
    """Water falling, steadily: soft noise, more of it low than high, that swells a little."""
    n = SR * 8; rng = np.random.default_rng(7)
    f = np.fft.rfftfreq(n, 1 / SR); shape = np.where(f > 60, 1 / np.sqrt(np.maximum(f, 60)), 0) / (1 + (f / 3200) ** 2)
    x = np.fft.irfft(np.fft.rfft(rng.standard_normal(n)) * shape, n)          # (made whole in frequency, so its end meets its start)
    x *= 1 + .16 * np.sin(2 * np.pi * np.arange(n) / n * 3) + .1 * np.sin(2 * np.pi * np.arange(n) / n * 7 + 1)
    encode(level(x, -25), os.path.join(OUT, "falls_0.ogg"))


def _find(lib: str, pat: str) -> np.ndarray:
    return decode(sorted(glob.glob(os.path.join(lib, pat), recursive=True))[0])


def _noise(n: int, lo: float, hi: float, seed: int) -> np.ndarray:
    """Noise between two frequencies, made whole."""
    f = np.fft.rfftfreq(n, 1 / SR)
    shape = 1 / (1 + (lo / np.maximum(f, 1)) ** 6) / (1 + (f / hi) ** 6)
    x = np.fft.irfft(np.fft.rfft(np.random.default_rng(seed).standard_normal(n)) * shape, n)
    return x / np.max(np.abs(x))


def _lay(out: np.ndarray, x: np.ndarray, at: float, k: float) -> None:
    i = int(at * SR); n = min(len(x), len(out) - i)
    out[i:i + n] += x[:n] * k


def pump(lib: str) -> None:
    """The thief's pump, the one thing left sounding: the piston comes down on its iron (a thud, and a low note that sinks), the
    water goes through with a gulp, and the beam comes back on its wood. Always the same: a machine, not a heart."""
    thud = trim(_find(lib, SON + "DSGNImpt_Metal Hit Thud Thump Low Ring Geofon 1*.wav"))[:int(SR * 1.6)]
    beam = trim(_find(lib, K_IMP + "impactWood_heavy_002.ogg"))
    x = np.zeros(int(SR * 2.4)); t = np.arange(int(SR * .9)) / SR
    low = np.sin(2 * np.pi * (58 * t - 14 * t * t)) * np.exp(-t * 5.5) * np.minimum(1, t / .004)
    _lay(x, low, 0, .9); _lay(x, thud / np.max(np.abs(thud)), 0, .8)
    n = int(SR * .5); u = np.arange(n) / n
    _lay(x, _noise(n, 180, 900, 3) * np.sin(np.pi * u) ** 2 * (1 + .6 * np.sin(2 * np.pi * 15 * u * u)), .16, .22)
    _lay(x, beam / np.max(np.abs(beam)), .72, .34)
    encode(level(fade(x, .001, .7), -13), os.path.join(OUT, "pump_0.ogg"))


def saw() -> None:
    """A hand saw: a long stroke that bites and a short one back, its teeth going by faster in the middle of each."""
    for k in range(3):
        rng = np.random.default_rng(40 + k); x = np.zeros(int(SR * .95))
        for at, long, loud in ((0, .42, 1.0), (.48, .34, .5)):
            n = int(SR * long * rng.uniform(.94, 1.06)); u = np.arange(n) / n
            teeth = np.cumsum(70 + 95 * np.sin(np.pi * u)) / SR
            _lay(x, _noise(n, 700, 4200, 50 + k) * (.45 + .55 * np.maximum(0, np.sin(2 * np.pi * teeth)) ** 2) * np.sin(np.pi * u) ** .7, at, loud)
        encode(level(fade(x, .004, .05), -25), os.path.join(OUT, f"saw_{k}.ogg"))


def loom(lib: str) -> None:
    """A loom: the shuttle knocks across, and the beater comes home on the cloth, twice."""
    knock = trim(_find(lib, K_IMP + "impactWood_light_001.ogg")); home = trim(_find(lib, K_IMP + "impactWood_medium_002.ogg"))
    knock /= np.max(np.abs(knock)); home /= np.max(np.abs(home))
    x = np.zeros(int(SR * 1.1))
    for at, w, k in ((0, knock, .4), (.17, home, .9), (.33, home, .55)): _lay(x, w, at, k)
    encode(level(fade(x, .001, .2), -23), os.path.join(OUT, "loom_0.ogg"))


def millstone() -> None:
    """The mill grinding: a heavy stone going round on another, a low growl that comes and goes once a turn, with grit in it. As long
    as a turn, so one follows the other."""
    n = int(SR * 2.7); t = np.arange(n) / SR
    turn = .62 + .38 * np.sin(2 * np.pi * t / 2.35 - 1.2)
    x = _noise(n, 45, 190, 61) * turn + _noise(n, 260, 900, 62) * .34 * turn ** 2 + _noise(n, 1500, 3600, 63) * .07 * turn ** 3
    x *= 1 + .22 * np.sin(2 * np.pi * 9.5 * t)
    encode(level(fade(x, .35, .35), -25), os.path.join(OUT, "millstone_0.ogg"))


def drain() -> None:
    """Water that stops coming: a rush that thins and sinks, and a last few drops."""
    n = int(SR * 2.8); u = np.arange(n) / n; x = np.zeros(n)
    for lo, hi, a, b, s in ((900, 4000, 0, .45, 5), (350, 1500, .1, .7, 6), (140, 520, .2, .9, 7)):
        env = np.clip((u - a) / .06, 0, 1) * np.clip((b - u) / (b - a), 0, 1) ** 1.6
        x += _noise(n, lo, hi, s) * env
    for at, f0 in ((1.9, 900), (2.16, 760), (2.5, 980)):
        m = int(SR * .07); v = np.arange(m) / SR
        _lay(x, np.sin(2 * np.pi * (f0 * v + 2600 * v * v)) * np.exp(-v * 60), at, .3)
    encode(level(fade(x, .01, .1), -23), os.path.join(OUT, "drain_0.ogg"))


def canary() -> None:
    """A brass bird that sings by clockwork: a trill of thin whistles, each sliding, with a little metal in them."""
    x = np.zeros(int(SR * 1.0)); at = 0.0
    for k, (f0, f1, long) in enumerate([(3100, 3900, .07), (3900, 3300, .06), (3300, 4300, .07), (4300, 3500, .06), (3500, 4500, .08), (4500, 3000, .22)]):
        n = int(SR * long); u = np.arange(n) / n; f = f0 + (f1 - f0) * u + 120 * np.sin(2 * np.pi * 34 * u * long)
        ph = 2 * np.pi * np.cumsum(f) / SR; w = np.sin(ph) + .16 * np.sin(2 * ph) + .07 * np.sin(2.76 * ph)
        _lay(x, w * np.sin(np.pi * u) ** .5, at, .9); at += long + .022
    encode(level(fade(x, .002, .1), -20), os.path.join(OUT, "canary_0.ogg"))


def coins() -> None:
    """A few coins dropped into a purse: small discs of metal, each ringing on partials of its own, close together."""
    for k in range(3):
        rng = np.random.default_rng(40 + k); x = np.zeros(int(SR * .6)); at = 0.0
        for i in range(4):
            n = int(SR * .22); u = np.arange(n) / SR; f0 = rng.uniform(3300, 4700); w = np.zeros(n)
            for m, a, d in ((1, 1, 26), (1.52, .6, 34), (2.31, .45, 48), (2.93, .25, 60)): w += a * np.sin(2 * np.pi * f0 * m * u + rng.uniform(0, 6)) * np.exp(-u * d)
            _lay(x, w * np.clip(u / .0008, 0, 1), at, .9 - .15 * i); at += rng.uniform(.045, .085)
        encode(level(fade(x, .001, .1), -23), os.path.join(OUT, f"coins_{k}.ogg"))


def drink() -> None:
    """A cork, and three swallows."""
    x = np.zeros(int(SR * 1.0)); n = int(SR * .05); u = np.arange(n) / SR
    _lay(x, np.sin(2 * np.pi * (420 * u + 5200 * u * u)) * np.exp(-u * 70), 0, 1.0)
    for i, (at, f0) in enumerate(((.2, 230), (.43, 250), (.66, 215))):
        n = int(SR * .13); u = np.arange(n) / SR
        w = np.sin(2 * np.pi * (f0 * u + 900 * u * u)) * np.sin(np.pi * np.arange(n) / n) ** 1.5
        _lay(x, w + .25 * _noise(n, 300, 1400, 60 + i) * np.exp(-u * 40), at, .8)
    encode(level(fade(x, .001, .08), -22), os.path.join(OUT, "drink_0.ogg"))


def sheep() -> None:
    """A sheep: a rough throat that shakes, through the shape of an open mouth."""
    for k, (f0, long) in enumerate(((205, .95), (190, .7), (228, 1.15))):
        n = int(SR * long); u = np.arange(n) / n; t = np.arange(n) / SR; rng = np.random.default_rng(70 + k)
        shake = np.sin(2 * np.pi * (8.4 + k * .6) * t + .8 * np.sin(5 * t))
        f = f0 * (1.06 - .16 * u + .06 * np.sin(np.pi * u)) * (1 + .028 * shake) * (1 + .006 * np.cumsum(rng.normal(0, .02, n)))
        ph = np.cumsum(f) / SR; src = 2 * (ph % 1) - 1 + .25 * _noise(n, 400, 5000, 80 + k)
        spec = np.fft.rfft(src); fr = np.fft.rfftfreq(n, 1 / SR)
        mouth = sum(a / (1 + ((fr - c) / w) ** 2) for c, w, a in ((640, 110, 1), (1250, 150, .8), (2500, 260, .4), (3500, 400, .2))) + .015
        w = np.fft.irfft(spec * mouth, n) * (1 + .5 * shake) * np.clip(u / .07, 0, 1) * np.clip((1 - u) / .3, 0, 1) ** 1.2
        encode(level(fade(w, .01, .08), -21), os.path.join(OUT, f"sheep_{k}.ogg"))


def main() -> None:
    lib = sys.argv[1]
    only = set(sys.argv[2:])
    os.makedirs(OUT, exist_ok=True)
    for sid, r in RECIPES.items():
        if only and sid not in only: continue
        print(f"{sid}: {make(sid, r, lib)}")
    for sid, f0 in ORGAN.items():
        if only and sid not in only: continue
        organ(sid, f0)
        print(f"{sid}: made")
    if not only or "falls" in only: falls()
    for sid, f in (("pump", lambda: pump(lib)), ("saw", saw), ("loom", lambda: loom(lib)), ("drain", drain), ("millstone", millstone), ("canary", canary), ("sheep", sheep), ("coins", coins), ("drink", drink)):
        if not only or sid in only:
            f()
            print(f"{sid}: made")


if __name__ == "__main__":
    main()
