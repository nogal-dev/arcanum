"""Soundcheck: Gemini listens to our sounds and says whether each one fits what it stands for and sounds good.

Claude can't hear; Gemini can. This sends every sound of a CSV (tools/soundcheck/sounds.csv for the game's own,
sounds-nuevos.csv for the downloaded packs) to Gemini with what it is meant to be, and writes Gemini's verdicts.
Each sound is asked on its own (its own marks); then the variants of one sound together, only to hear whether
they sound like one sound and which one does not belong.
It is a first sieve for the owner, not the last word: the owner's ear decides, in the review room.

The key: the GEMINI_API_KEY_ARCANUM_SOUNDS (or GEMINI_API_KEY) environment variable (Windows: "Editar las variables de entorno de esta cuenta"), or a
line GEMINI_API_KEY=... in tools/soundcheck/.env (git-ignored). Never in the code or the chat.

Usage:
  python tools/soundcheck/check.py tools/soundcheck/sounds.csv           # the game's 95 sounds
  python tools/soundcheck/check.py tools/soundcheck/sounds-nuevos.csv    # the 808 downloaded ones
  options: --limit N (only the first N groups), --only a,b (only these groups), --dry (no requests: shows what would be sent), --model ID,
           --workers N (requests at once, default 4), --models (lists the models your key can use)
Results go to test/soundcheck/<csv name>.jsonl (one line per group, so a stopped run carries on where it was)
and <csv name>.results.csv (one row per sound). Needs ffmpeg on the PATH; nothing else to install.
"""
import argparse
import base64
import csv
import json
import os
import re
import subprocess
import sys
import time
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join("test", "soundcheck")
API = "https://generativelanguage.googleapis.com/v1beta"
# Gemini Flash, the owner's choice (the newest Flash on their key in December 2026); --model changes it,
# --models lists what the key can use. Each model's answers go to their own files, so runs never mix.
MODEL = "gemini-3.8-flash"
SECONDS = 10  # only the first seconds of a long sound are sent (loops and long ambiences say so)
GAME = os.path.join("godot", "assets", "sounds")
LIBRARY = os.environ.get("ARCANUM_SOUNDS", r"C:\Users\Nogal\Documents\BibliotecaSonidos")

SYSTEM = """You are an experienced game sound designer reviewing sound effects for Arcanum, a single-player
top-down action RPG about a wandering mage who sets out to master every element and every form of magic.
Ten elements: fire, water, earth, wind (the base four), and steel, plant, frost, lightning, steam, sand (each between
two of them). Spells take forms such as ball, lance, nova, chain, wave, trap, orbit, beam, aura, channel and shield.
The interface is a magic grimoire. The world is hand-drawn fantasy: villages, roads, dungeons such as a wind tower
above the clouds. No guns, no science fiction, no voices for the mage.
Judge honestly and concretely; a harsh verdict that saves the owner time is better than a polite one.
Describe what you actually hear, not what the description says it should be. If a clip is very short it was padded
with silence after it: judge only the sound, not the silence.
Write every text field in Spanish (Spain), short and plain."""

# One sound at a time (judged on its own, with its own marks), as Gemini itself advises.
ONE = """You will hear one audio clip and what it is meant to be in the game. Answer:
- heard: what you actually hear, in plain words.
- fit (0-10): does it convey the action and the feel described, in this game's style?
- quality (0-10): is it a good, clean, usable recording (no clipping, hiss, odd cut, overlong tail)?
- verdict: keep (use it), maybe (usable with changes or for another use), drop.
- problems: what is wrong, if anything (too long, tail too loud, too modern, tiring when repeated...); else empty.
- better_use: if it fits something else in the game better, what; else empty."""
ONE_SCHEMA = {"type": "OBJECT", "properties": {
    "heard": {"type": "STRING"}, "fit": {"type": "INTEGER"}, "quality": {"type": "INTEGER"},
    "verdict": {"type": "STRING", "enum": ["keep", "maybe", "drop"]},
    "problems": {"type": "STRING"}, "better_use": {"type": "STRING"}},
    "required": ["heard", "fit", "quality", "verdict", "problems", "better_use"]}

# The variants of one sound together, only to hear whether they belong together (the game picks one at random).
GROUP = """You will hear {n} clips numbered 1 to {n}: the variants of one game sound ({action}). The game plays one at
random each time, with a small change of pitch, so they should sound like the same sound recorded several times.
Answer: consistent (do they?), odd_ones (the numbers of the clips that do not belong with the rest), and note
(which ones sound alike, and how the odd ones differ)."""
GROUP_SCHEMA = {"type": "OBJECT", "properties": {
    "consistent": {"type": "BOOLEAN"}, "odd_ones": {"type": "ARRAY", "items": {"type": "INTEGER"}},
    "note": {"type": "STRING"}}, "required": ["consistent", "odd_ones", "note"]}

PAD = 1.0  # shorter sounds get silence after them up to this: Gemini hangs on clips under one token (40 ms)


NAMES = ("GEMINI_API_KEY_ARCANUM_SOUNDS", "GEMINI_API_KEY")


def key() -> str:
    k = next((os.environ[n].strip() for n in NAMES if os.environ.get(n, "").strip()), "")
    if not k and sys.platform == "win32":
        # A variable set after the terminal opened is only in the user's registry until it is reopened.
        import winreg
        with winreg.OpenKey(winreg.HKEY_CURRENT_USER, "Environment") as reg:
            for n in NAMES:
                try:
                    k = str(winreg.QueryValueEx(reg, n)[0]).strip()
                except OSError:
                    continue
                if k: break
    env = os.path.join(HERE, ".env")
    if not k and os.path.exists(env):
        for line in open(env, encoding="utf-8"):
            if line.strip().startswith("GEMINI_API_KEY="):
                k = line.split("=", 1)[1].strip().strip('"').strip("'")
    if not k:
        sys.exit("No key: set GEMINI_API_KEY (see the top of this file). Reopen the terminal after setting it.")
    return k


def call(path: str, body: dict | None, k: str) -> dict:
    req = urllib.request.Request(API + path, data=json.dumps(body).encode() if body is not None else None,
                                 headers={"x-goog-api-key": k, "Content-Type": "application/json"})
    for attempt in range(6):
        try:
            with urllib.request.urlopen(req, timeout=180) as r:
                return json.loads(r.read())
        except urllib.error.HTTPError as e:
            msg = e.read().decode("utf-8", "replace")[:400]
            if e.code in (429, 500, 502, 503, 504) and attempt < 5:
                time.sleep(5 * 2 ** attempt)  # rate limit or a busy server: wait longer each time
                continue
            raise RuntimeError(f"HTTP {e.code}: {msg}")
        except urllib.error.URLError:
            if attempt < 5:
                time.sleep(5 * 2 ** attempt)
                continue
            raise
    raise RuntimeError("gave up")


def duration(path: str) -> float:
    r = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", path],
                       capture_output=True, text=True)
    try:
        return float(r.stdout.strip())
    except ValueError:
        return 0.0


def clip(path: str) -> bytes:
    """The sound as a small MP3 (mono, at most SECONDS, at least PAD with silence after it): Gemini hears at 16 kbps
    anyway, and requests stay small."""
    return subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-map", "0:a:0", "-map_metadata", "-1", "-t", str(SECONDS),
                           "-af", f"apad=whole_dur={PAD}", "-ac", "1", "-ar", "44100", "-c:a", "libmp3lame",
                           "-b:a", "128k", "-f", "mp3", "-"], capture_output=True, check=True).stdout


def length(d: float) -> str:
    if d > SECONDS + .5: return f" The sound lasts {d:.1f} s; you hear only its first {SECONDS} s."
    if d < PAD: return f" The sound itself lasts only {d * 1000:.0f} ms, at the start; the rest is added silence."
    return ""


def groups(rows: list, nuevos: bool) -> list:
    """Rows of one sound together: the game's <id>_<n>.ogg, or the review room's row (Review id: x-1, x-2...)."""
    out, by = [], {}
    for r in rows:
        if nuevos:
            m = re.search(r"Review id: ([\w.-]+?)(?:-\d+)?\.", r["context"])
            g = m.group(1) if m else r["file"]
        else:
            g = re.sub(r"_\d+\.ogg$", "", r["file"])
        if g not in by:
            by[g] = []
            out.append((g, by[g]))
        by[g].append(r)
    return out


def body(parts: list, task: str, schema: dict) -> dict:
    return {"system_instruction": {"parts": [{"text": SYSTEM + "\n\n" + task}]},
            "contents": [{"role": "user", "parts": parts}],
            "generationConfig": {"responseMimeType": "application/json", "responseSchema": schema, "temperature": .2,
                                 "maxOutputTokens": 2048}}


def audio(path: str) -> dict:
    return {"inline_data": {"mime_type": "audio/mp3", "data": base64.b64encode(clip(path)).decode()}}


def one(r: dict, root: str, uses: str) -> dict:
    p = os.path.join(root, r["file"])
    # Alone, a sound needn't hear about its variants: that is the group's question.
    ctx = re.sub(r"Variant \d+ of \d+[^.]*\.( [^.]*same sound\.)? ?", "", r["context"])
    text = (f"file: {r['file']}\naction: {r['action']}\ndescription: {r['description']}\ncontext: {ctx}"
            f"{length(duration(p))}\n\nThings in the game a sound could be used for instead, if one fits better: {uses}")
    return body([{"text": text}, audio(p)], ONE, ONE_SCHEMA)


def group(rs: list, root: str) -> dict:
    parts = []
    for k, r in enumerate(rs, 1):
        p = os.path.join(root, r["file"])
        parts += [{"text": f"Clip {k}.{length(duration(p))}"}, audio(p)]
    return body(parts, GROUP.format(n=len(rs), action=rs[0]["action"]), GROUP_SCHEMA)


def main() -> None:
    a = argparse.ArgumentParser()
    a.add_argument("csv", nargs="?")
    a.add_argument("--limit", type=int, default=0)
    a.add_argument("--dry", action="store_true")
    a.add_argument("--model", default=MODEL)
    a.add_argument("--workers", type=int, default=4)
    a.add_argument("--models", action="store_true")
    a.add_argument("--only", default="", help="comma-separated groups (sound ids or review ids)")
    o = a.parse_args()
    if o.models:
        k = key()
        for m in call("/models?pageSize=200", None, k).get("models", []):
            if "generateContent" in m.get("supportedGenerationMethods", []):
                print(m["name"].split("/")[-1], "-", m.get("displayName", ""))
        return
    if not o.csv: a.error("which CSV?")
    rows = list(csv.DictReader(open(o.csv, encoding="utf-8")))
    nuevos = "nuevos" in os.path.basename(o.csv)
    root = LIBRARY if nuevos else GAME
    game = list(csv.DictReader(open(os.path.join(HERE, "sounds.csv"), encoding="utf-8")))
    uses = "; ".join(sorted({r["action"] for r in game})) + "; footsteps on other grounds; creature sounds; " \
           "ambience loops for zones; light and dark magic (later)"
    gs = groups(rows, nuevos)
    if o.only: gs = [t for t in gs if t[0] in o.only.split(",")]
    if o.limit: gs = gs[:o.limit]
    os.makedirs(OUT, exist_ok=True)
    name = os.path.splitext(os.path.basename(o.csv))[0] + ("" if o.model == MODEL else "." + o.model)
    log = os.path.join(OUT, name + ".jsonl")
    done = set()
    if os.path.exists(log):
        for line in open(log, encoding="utf-8"):
            try: done.add(json.loads(line)["key"])
            except (ValueError, KeyError): pass
    # Every sound on its own, then each group of variants; each answer is a line keyed "sound:<file>"/"group:<id>".
    todo = [("sound:" + r["file"], r, None) for _, rs in gs for r in rs]
    todo += [("group:" + g, None, rs) for g, rs in gs if len(rs) > 1]
    todo = [t for t in todo if t[0] not in done]
    print(f"{len(rows)} sounds in {len(groups(rows, nuevos))} groups; {len(done)} answers already; {len(todo)} to ask now.")
    if o.dry:
        for k, r, rs in todo[:3]:
            b = one(r, root, uses) if r else group(rs, root)
            texts = [p["text"] for p in b["contents"][0]["parts"] if "text" in p]
            print(f"\n== {k}: request {len(json.dumps(b)) / 1e6:.2f} MB\n" + "\n".join(texts)[:1200])
        return
    k = key()

    def ask(t):
        name_, r, rs = t
        try:
            res = call(f"/models/{o.model}:generateContent", one(r, root, uses) if r else group(rs, root), k)
            txt = res["candidates"][0]["content"]["parts"][0]["text"]
            out = {"key": name_, "answer": json.loads(txt), "tokens": res.get("usageMetadata", {}).get("totalTokenCount")}
            if rs: out["files"] = [x["file"] for x in rs]
            return out
        except Exception as e:  # one bad answer must not stop the run; it is asked again next time
            return {"key": name_, "error": str(e)[:300]}

    errors = 0
    with ThreadPoolExecutor(o.workers) as ex, open(log, "a", encoding="utf-8") as fh:
        for i, r in enumerate(ex.map(ask, todo), 1):
            if "error" in r:
                errors += 1
                print(f"[{i}/{len(todo)}] {r['key']}: ERROR {r['error']}")
                continue
            fh.write(json.dumps(r, ensure_ascii=False) + "\n"); fh.flush()
            a = r["answer"]
            v = f"{a['verdict']} {a['fit']}/{a['quality']}" if "verdict" in a else \
                ("consistent" if a["consistent"] else f"odd ones {a['odd_ones']}")
            print(f"[{i}/{len(todo)}] {r['key']}: {v}")
    write_csv(log, os.path.join(OUT, name + ".results.csv"), rows)
    print(f"done; {errors} errors (run again to retry them). Results: {os.path.join(OUT, name + '.results.csv')}")


def write_csv(log: str, dst: str, rows: list) -> None:
    one_, grp = {}, {}
    for line in open(log, encoding="utf-8"):
        r = json.loads(line)
        if r["key"].startswith("sound:"): one_[r["key"][6:]] = r["answer"]
        else:
            for n, f in enumerate(r["files"], 1):
                g = r["answer"]
                grp[f] = {"consistent": g["consistent"], "odd_one": n in g["odd_ones"], "group_note": g["note"]}
    cols = ["file", "action", "verdict", "fit", "quality", "heard", "problems", "better_use", "consistent", "odd_one",
            "group_note"]
    with open(dst, "w", encoding="utf-8", newline="") as fh:
        w = csv.writer(fh); w.writerow(cols)
        for r in rows:
            s = dict(one_.get(r["file"], {}), **grp.get(r["file"], {}))
            if s: w.writerow([r["file"], r["action"]] + [s.get(c, "") for c in cols[2:]])


if __name__ == "__main__":
    main()
