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


if __name__ == "__main__":
    main()
