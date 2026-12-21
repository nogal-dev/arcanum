"""The review room's "Sonidos nuevos" section: every sound from the downloaded packs, gathered into families (the
numbered variants of one sound), sorted by what they could become in the game (an element, steps, creatures...).
The owner marks each family good, so-so or bad; the good ones are what tools/sound/make.py cuts next.

The packs live outside the repo, in the sound library (ARCANUM_SOUNDS, default below). Their authors and licences
are in _descargas/CREDITOS.md there; each family's note names its author so the credit is never lost.
"""
import os
import re

LIB = os.environ.get("ARCANUM_SOUNDS", r"C:\Users\Nogal\Documents\BibliotecaSonidos")
MAX_VARIANTS = 6

# Folder in the library, author and licence (shown on every family), and how to find its families.
PACKS = {
    "soundrack": ("_descargas/soundrack-magic/x/Magic Spell", "Leonardo Calvo, Magic Spell SFX · CC BY 4.0"),
    "druid": ("_descargas/lentikula-druid/x", "Lentikula, Druid Spell Impacts · CC0"),
    "healing": ("_descargas/lentikula-healing/x", "Lentikula, Healing Spell Impacts · CC0"),
    "basic": ("Basic Spell Impacts", "Lentikula, Basic Spell Impacts · CC0"),
    "vinish": ("_descargas/vinish", "vinish.dev · CC BY 4.0"),
    "spritepilot": ("_descargas/spritepilot/x/spritepilot-sound-effects/wav", "SpritePilot · CC0"),
}

GROUPS = [
    ("fuego", "Fuego"),
    ("agua", "Agua"),
    ("vapor", "Vapor"),
    ("rayo", "Rayo y trueno"),
    ("escarcha", "Escarcha y hielo"),
    ("tierra", "Tierra y roca"),
    ("viento", "Viento"),
    ("planta", "Planta"),
    ("luz", "Luz y curación (para la magia de luz)"),
    ("oscuridad", "Oscuridad y maldiciones (para la magia oscura)"),
    ("acido", "Ácido y veneno"),
    ("magia", "Magia en general: lanzar, invocar, teletransporte"),
    ("escudos", "Escudos y barreras"),
    ("golpes", "Golpes, armas y metal (acero)"),
    ("roturas", "Cosas que se rompen y explosiones"),
    ("pasos", "Pasos y movimiento"),
    ("criaturas", "Criaturas"),
    ("ambientes", "Ambientes y clima"),
    ("interfaz", "Interfaz, objetos y cofres"),
    ("momentos", "Momentos: subir de nivel, misión cumplida, transiciones"),
    ("scifi", "Ciencia ficción (seguramente no sirve; por si acaso)"),
]

# Words in a sound's name that say which element it belongs to, checked in this order.
MAGIC_WORDS = [
    ("fire", "fuego"), ("ice", "escarcha"), ("lightning", "rayo"), ("wind", "viento"), ("earth", "tierra"),
    ("poison", "acido"), ("dark", "oscuridad"), ("curse", "oscuridad"), ("debuff", "oscuridad"),
    ("shield", "escudos"), ("holy", "luz"), ("heal", "luz"), ("buff", "luz"),
]
SOUNDRACK = {"acid": "acido", "dark": "oscuridad", "earth": "tierra", "fire": "fuego", "holy": "luz",
             "ice": "escarcha", "lighting": "rayo", "water": "agua", "wind": "viento"}
VINISH = {"magic-spells": "magic", "runs-stairs-and-ladders": "pasos", "stylised-footsteps": "pasos",
          "monsters-and-creatures": "criaturas", "ambient-places": "ambientes", "weather-ambience": "ambientes",
          "items-and-inventory": "interfaz", "breakables": "roturas", "melee-and-blocks": "golpes",
          "shields-and-force-fields": "escudos", "fire-and-burning-loops": "fuego", "electricity-and-zaps": "rayo",
          "water-and-bubbles": "agua", "risers-and-transitions": "momentos"}
SPRITEPILOT = {"ambient": "ambientes", "combat": "golpes", "creatures": "criaturas", "explosions": "roturas",
               "interface": "interfaz", "magic": "magic", "moments": "momentos", "movement": "pasos",
               "pickups": "interfaz", "scifi": "scifi"}
# Single sounds that belong somewhere other than their pack's folder says.
MOVE = {"thunder_close": "rayo", "thunder_distant": "rayo", "lightning_crack": "rayo", "boiling_pot_loop": "vapor",
        "ice_shatter": "escarcha", "rock_break": "tierra", "stone_wall_crumble": "tierra", "chain_snap": "golpes",
        "metal_bin_crash": "golpes", "shield-hit": "escudos", "shield-up": "escudos", "shield-down": "escudos",
        "force-field": "escudos", "rock-smash": "tierra", "desert-wind": "ambientes", "chest-open": "interfaz",
        "water_spell_cast_boil_loop": "vapor"}


def magic_group(name: str) -> str:
    n = name.lower()
    for w, g in MAGIC_WORDS:
        if w in n: return g
    return "magia"


def wavs(folder: str) -> list:
    out = []
    for d, _, fs in os.walk(folder):
        out += [os.path.join(d, f) for f in fs if f.lower().endswith(".wav")]
    return sorted(out)


def family_of(path: str) -> str:
    return re.sub(r"[ _-]*\(?\d{1,2}\)?(\s*HQ)?$", "", os.path.basename(path)[:-4]).strip()


def num(path: str) -> int:
    m = re.search(r"(\d+)\D*$", os.path.basename(path)[:-4])
    return int(m.group(1)) if m else 0


def group_for(pack: str, path: str, fam: str) -> str:
    if fam in MOVE: return MOVE[fam]
    if pack == "soundrack":
        if "frost" in fam: return "escarcha"
        return SOUNDRACK[fam.split("_")[0].lower()]
    if pack in ("druid", "basic"):
        return {"earth": "tierra", "plant": "planta", "wind": "viento", "fire": "fuego", "ice": "escarcha",
                "lightning": "rayo", "water": "agua"}[fam.split()[0].lower()]
    if pack == "healing": return "luz"
    folder = os.path.basename(os.path.dirname(path))
    g = (VINISH if pack == "vinish" else SPRITEPILOT)[folder]
    return magic_group(fam) if g == "magic" else g


def pretty(fam: str) -> str:
    s = re.sub(r"[_-]+", " ", fam).strip()
    s = re.sub(r"^(lighting|acid|dark|earth|fire|holy|ice|water|wind) spell (cast )?", "", s, flags=re.I)
    return (s[:1].upper() + s[1:]) if s else fam


def families() -> dict:
    """{group: [(family id, name, note, [paths])]} for every pack found in the library."""
    out = {g: [] for g, _ in GROUPS}
    seen = set()
    for pack, (rel, credit) in PACKS.items():
        root = os.path.join(LIB, rel)
        if not os.path.isdir(root):
            print(f"missing pack, skipped: {root}")
            continue
        fams = {}
        for p in wavs(root):
            b = os.path.basename(p)
            if "DEMO" in b: continue
            if pack == "soundrack" and " " in b: continue  # the holy folder repeats each sound under a second name
            fams.setdefault(family_of(p).lower(), {}).setdefault(b, p)  # the pack holds each file twice (two folders)
        for fam, files in fams.items():
            paths = sorted(files.values(), key=num)[:MAX_VARIANTS]
            fid = "n-" + pack + "-" + re.sub(r"[^a-z0-9]+", "-", fam.lower()).strip("-")
            if fid in seen: continue
            seen.add(fid)
            more = len(files) - len(paths)
            note = credit + (f" · {len(files)} variantes, aquí las {len(paths)} primeras" if more > 0 else "")
            out[group_for(pack, paths[0], fam)].append((fid, pretty(fam), note, paths))
    return out
