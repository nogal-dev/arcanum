"""The review room (Sala de revisión): one page where the owner hears or sees each thing as the game uses it and
marks it good, so-so or bad, with a comment. Sounds are its first section; other reviews (pictures, texts) can join
as more sections of the catalogue later.

Writes test/review/: index.html (copied from tools/review/index.html), catalogo.json and audio/*.mp3 (converted
from godot/assets/sounds, MP3 so every browser plays them). Publish that folder as the artifact.
Usage: python tools/review/build.py
"""
import csv
import glob
import json
import os
import re
import shutil
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import library  # noqa: E402

SRC = os.path.join("godot", "assets", "sounds")
OUT = os.path.join("test", "review")

# Each use as the game names it, what plays, and where. "files": the sound id whose variants play; "share": other uses
# that play the very same files (so the owner knows a verdict on one is a verdict on all of them); "notes": pitches.
FORMS = "bola, lanza, nova, cadena, onda, trampa, órbita, rayo, aura, canalización"
SECTIONS = [
    {"id": "sonidos", "nombre": "Sonidos del juego", "nota": (
        "Lo que suena hoy en el juego. Donde hay varias variantes, el juego elige una al azar cada vez (con un poco de "
        "tono distinto); por eso deberían parecerse. Marca cada variante por separado: las que no encajen, fuera."),
     "grupos": [
        {"titulo": "Interfaz y grimorio", "usos": [
            {"id": "ui_click", "nombre": "Pulsar un botón", "nota": "Todos los botones de los menús y del grimorio."},
            {"id": "book_open", "nombre": "Abrir el grimorio", "nota": "Esc, T, C o J: el libro sale del mago."},
            {"id": "book_close", "nombre": "Cerrar el grimorio"},
            {"id": "page", "nombre": "Cambiar de sección del grimorio", "nota": "Al saltar a otra sección con el libro ya abierto."},
            {"id": "ui_back", "nombre": "Volver atrás", "nota": "Preparado, aún no suena en ningún sitio."},
        ]},
        {"titulo": "Tu mago", "usos": [
            {"id": "step", "nombre": "Pasos", "nota": "Uno cada zancada al andar o correr; el mismo en todo suelo por ahora."},
            {"id": "cast", "nombre": "Lanzar un hechizo", "nota": "El mismo para todos los elementos y todas las formas, al soltar el hechizo."},
            {"id": "dash", "nombre": "Dash"},
            {"id": "hurt", "nombre": "Recibir un golpe"},
            {"id": "fall", "nombre": "Caer a la planta de abajo (Aguja)"},
            {"id": "level", "nombre": "Subir de nivel"},
            {"id": "learn", "nombre": "Aprender algo nuevo", "nota": "Poder lanzar un elemento o forma nuevos, o aprender una runa."},
            {"id": "chest", "nombre": "Abrir un cofre de runa"},
        ]},
        {"titulo": "Hechizos al impactar (un sonido por elemento, igual en todas las formas)", "usos": [
            {"id": "hit_fire", "nombre": "Fuego impacta"},
            {"id": "hit_water", "nombre": "Agua impacta"},
            {"id": "hit_lightning", "nombre": "Rayo impacta"},
            {"id": "hit_frost", "nombre": "Escarcha impacta"},
            {"id": "hit_earth", "nombre": "Tierra impacta"},
            {"id": "hit_steel", "nombre": "Acero impacta"},
            {"id": "hit_wind", "nombre": "Viento impacta"},
            {"id": "hit_sand", "nombre": "Arena impacta"},
            {"id": "hit_plant", "nombre": "Planta impacta"},
            {"id": "hit_steam", "nombre": "Vapor impacta"},
            {"id": "die", "nombre": "Una criatura muere", "nota": "Todas las criaturas, de momento."},
        ]},
        {"titulo": "La Aguja del Cielo", "usos": [
            {"id": "wind_loop", "nombre": "Viento de fondo", "nota": "Bucle: suena siempre en la Aguja (volumen de Ambiente)."},
            {"id": "current", "nombre": "La corriente te lleva", "nota": "Bucle mientras subes o bajas por la corriente."},
            {"id": "gust_warn", "nombre": "Una ráfaga se forma", "nota": "El aviso en el arco antes de soplar."},
            {"id": "gust", "nombre": "La ráfaga sopla"},
            {"id": "creak", "nombre": "Un molino gira", "nota": "Cruje a cada vuelta; el molino pesado suena más grave."},
            {"id": "grille", "nombre": "La rejilla se abre", "nota": "Suena junto con el cerrojo."},
            {"id": "latch", "nombre": "Cerrojo de la rejilla"},
            {"id": "drawbridge", "nombre": "El puente levadizo baja"},
            {"id": "bell", "nombre": "Las campanas del campanario", "nota": "Cada campana suena con su nota (1 a 4); una equivocada suena apagada y más baja.", "notes": [1.0, 1.189, 1.335, 1.498]},
            {"id": "rod", "nombre": "Rayo en el pararrayos", "nota": "Suena junto con el trueno."},
            {"id": "thunder", "nombre": "Trueno"},
            {"id": "waystone", "nombre": "Despertar una piedra de paso"},
        ]},
        {"titulo": "Preparados, aún sin usar", "usos": [
            {"id": "organ", "nombre": "El órgano (cuatro tonos)", "nota": "Las mismas notas que las campanas; para la segunda solución del campanario.", "files": ["organ_0", "organ_1", "organ_2", "organ_3"]},
            {"id": "burst", "nombre": "Estalla el maná de un jefe (grave)", "nota": "Para cuando el mundo se vuelve más fuerte al caer un jefe."},
            {"id": "burst_magic", "nombre": "Estalla el maná de un jefe (mágico)", "nota": "La alternativa: elige uno de los dos, o los dos juntos."},
        ]},
    ]},
]


def mp3(src: str, dst: str) -> None:
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", src, "-c:a", "libmp3lame", "-q:a", "4", dst], check=True)


RATE = 44100
GAP = 0.3  # seconds of silence between sounds in a sprite


def pcm(src: str) -> bytes:
    # The packs' raw files (up to 96 kHz, long loops) as mono 16-bit at 44.1 kHz, at most 10 s.
    return subprocess.run(["ffmpeg", "-v", "error", "-i", src, "-map", "0:a:0", "-t", "10", "-ac", "1", "-ar", str(RATE),
                           "-f", "s16le", "-"], check=True, capture_output=True).stdout


def sprite(job: tuple) -> list:
    """One MP3 holding a whole group's sounds one after another (the artifact holds at most 512 files, the packs
    give 800); returns each sound's start and length in seconds, which the page plays as a slice."""
    srcs, dst = job
    parts, spans, t = [], [], 0.0
    silence = bytes(int(GAP * RATE) * 2)
    for src in srcs:
        d = pcm(src)
        spans.append((round(t, 3), round(len(d) / 2 / RATE, 3)))
        parts += [d, silence]
        t += len(d) / 2 / RATE + GAP
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "s16le", "-ar", str(RATE), "-ac", "1", "-i", "-",
                    "-c:a", "libmp3lame", "-b:a", "64k", dst], input=b"".join(parts), check=True)
    return spans


# The owner's recordings (a pencil on a paper book), made ready by tools/sound/recorded.py into test/libro/, grouped by
# how they sound (brightness and length measured): variants of one sound must sound alike.
RECORDED = [
    ("Golpes claros y cortos: para pulsar los botones del grimorio", "tap", ["02", "05", "07", "10", "11"]),
    ("Golpes más sordos: para volver atrás o cambiar de pestaña", "tap", ["01", "03", "06", "08", "13"]),
    ("Golpe grave: quizá para cerrar el libro", "tap", ["04"]),
    ("Páginas rápidas (0,45 a 0,7 s): para pasar de pestaña", "page", ["02", "03", "05", "07", "08", "10"]),
    ("Páginas lentas (0,8 a 1 s): para cambiar de sección o abrir el libro", "page", ["01", "04", "06", "09", "11"]),
]


def recorded_section() -> dict:
    src = os.path.join("test", "libro")
    if not os.path.isdir(src): return {}
    s = {"id": "grabaciones", "nombre": "Tus grabaciones", "nota": (
        "Tus golpes de lápiz en el libro y tus páginas, recortados, sin el zumbido grave y nivelados (los golpes al "
        "mismo pico, las páginas al mismo volumen medio, que en un roce es lo que se oye). Las páginas 01 y 06 se "
        "cortaban al final: llevan un desvanecido. Los he agrupado por cómo suenan, medido: cada grupo sería las variantes de un sonido, "
        "así que deberían parecerse. Marca cada uno, y dime si los grupos o sus usos te encajan."), "grupos": []}
    for title, kind, ns in RECORDED:
        gg = {"titulo": title, "usos": []}
        for n in ns:
            f = os.path.join(src, f"{kind}_{n}.ogg")
            if not os.path.exists(f): continue
            mp3(f, os.path.join(OUT, "audio", f"rec_{kind}_{n}.mp3"))
            gg["usos"].append({"id": f"rec-{n}" if kind == "tap" else f"rec-{kind}-{n}",
                               "nombre": f"{'Golpe' if kind == 'tap' else 'Página'} {n}", "nota": "",
                               "medios": [{"nombre": "Escuchar", "url": f"audio/rec_{kind}_{n}.mp3"}]})
        s["grupos"].append(gg)
    return s


def library_section() -> tuple:
    """The "Sonidos nuevos" tab from the downloaded packs (tools/review/library.py): one sprite per group."""
    found = library.families()
    s = {"id": "nuevos", "nombre": "Sonidos nuevos", "nota": (
        "Todo lo que hemos descargado, ordenado por lo que podría ser en el juego. Una fila junta los archivos que el "
        "autor numeró con el mismo nombre, pero a veces no se parecen nada: marca cada variante por separado. Lo que "
        "marques «Bien» para un mismo uso será el juego de variantes de ese sonido. Cada fila dice de quién es, para "
        "los créditos."), "grupos": []}
    jobs = []
    for g, title in library.GROUPS:
        fams = found[g]
        if not fams: continue
        url = f"audio/n/{g}.mp3"
        gg = {"titulo": f"{title} ({len(fams)})", "usos": []}
        srcs = []
        for fid, name, note, paths in fams:
            media = []
            for k, p in enumerate(paths):
                media.append({"nombre": f"Variante {k + 1}" if len(paths) > 1 else "Escuchar", "url": url, "i": len(srcs)})
                srcs.append(p)
            gg["usos"].append({"id": fid, "nombre": name, "nota": note, "medios": media})
        s["grupos"].append(gg)
        jobs.append((gg, (srcs, os.path.join(OUT, "audio", "n", f"{g}.mp3"))))
    return s, jobs


# Where the game's texts live, in the order the book and the world show them; the debug panel last (only for you).
TEXT_FILES = [
    ("Menús, opciones y controles", ["ui/menus.gd", "ui/kit.gd", "core/controls.gd", "core/save.gd", "core/sound.gd"]),
    ("El grimorio", ["ui/book.gd", "ui/book_pages.gd", "ui/rune_circle.gd", "ui/hud.gd"]),
    ("Razas y nombres", ["data/races_data.gd", "data/names.gd"]),
    ("Magia: elementos, formas, maestrías y combos", ["data/magic_data.gd", "data/magic.gd", "core/rules.gd"]),
    ("Runas", ["data/rune_data.gd", "core/runes.gd"]),
    ("Combate y criaturas", ["world/combat.gd", "world/creatures.gd", "world/enemy.gd", "world/conjure.gd", "world/marks.gd"]),
    ("El mundo: zonas, gente y misiones", ["data/world_data.gd", "world/quests.gd", "world/game_world.gd", "world/zone.gd"]),
    ("Troubles", ["data/troubles_data.gd", "world/troubles.gd"]),
    ("Karma y reputación", ["data/karma_data.gd"]),
    ("Gremios", ["data/guild_data.gd", "data/guild_ash_data.gd", "world/guild.gd"]),
    ("Bandidos", ["data/bandit_data.gd", "world/bandits.gd"]),
    ("La Aguja del Cielo", ["data/spire_data.gd"]),
]
TEXT_OTHER = ("Otros (se montan desde varias piezas o ya no se usan)", "Panel de pruebas (F1, solo para ti)")


def texts_section() -> dict:
    """Every text of the game in English and Spanish (godot/i18n/strings.csv), grouped by where it appears and in the
    order it appears there, to give each its final approval. A text's id comes from its English words, so a text that
    changes comes back unreviewed."""
    import hashlib
    rows = list(csv.reader(open(os.path.join("godot", "i18n", "strings.csv"), encoding="utf-8")))[1:]
    src = {}
    for f in glob.glob(os.path.join("godot", "**", "*.gd"), recursive=True) + glob.glob(os.path.join("godot", "**", "*.tscn"), recursive=True):
        rel = os.path.relpath(f, "godot").replace(os.sep, "/")
        if not rel.startswith((".godot", "tests")): src[rel] = open(f, encoding="utf-8").read()
    where = {}
    for k, en, es in rows:
        lits = {'"' + k + '"', '"' + k.replace("\n", "\\n") + '"'}
        hits = [(f, t.find(lit)) for f, t in src.items() for lit in lits if lit in t]
        # where the player meets it, rather than the debug panel, when a text is in both
        hits.sort(key=lambda h: h[0] == "ui/debug_panel.gd")
        if hits: where[k] = hits[0]
    groups = {title: [] for title, _ in TEXT_FILES}
    groups[TEXT_OTHER[0]], groups[TEXT_OTHER[1]] = [], []
    order = {f: (i, title) for i, (title, fs) in enumerate(TEXT_FILES) for f in fs}
    for k, en, es in rows:
        f, at = where.get(k, (None, 0))
        title = TEXT_OTHER[1] if f == "ui/debug_panel.gd" else order.get(f, (0, TEXT_OTHER[0]))[1]
        rank = [x for _, fs in TEXT_FILES for x in fs].index(f) if f in order else 0
        uid = "t-" + hashlib.sha1(k.encode("utf-8")).hexdigest()[:12]
        groups[title].append(((rank, at), {"id": uid, "nombre": en, "textos": {"en": en, "es": es}, "medios": []}))
    s = {"id": "textos", "nombre": "Textos del juego", "buscar": True,
         "veredictos": [["bien", "Definitivo"], ["regular", "Retocar"], ["mal", "Mal"]],
         "nota": ("Todos los textos del juego, en inglés y en español, agrupados por dónde salen y en el orden en que "
                  "salen. Todos tienen ya tu primer aprobado; aquí les das el definitivo antes de publicar. «Retocar» o "
                  "«Mal» con un comentario y lo cambio. Si un texto cambia después, vuelve a salir sin revisar."),
         "grupos": []}
    for title in [t for t, _ in TEXT_FILES] + list(TEXT_OTHER):
        us = [u for _, u in sorted(groups[title], key=lambda x: x[0])]
        if us: s["grupos"].append({"titulo": f"{title} ({len(us)})", "usos": us})
    return s


# The menus and the grimoire as pictures (godot/tests/pages.gd writes them to test/pages/; run it first):
# (shot name, page name, what I saw when I looked at it first).
PAGES = [
    ("Menús", [
        ("00-title", "Pantalla de título", ""),
        ("01-slots", "Cargar partida", ""),
        ("02-options", "Opciones", "Corregido: los controles y los nombres de las teclas (Espacio, Esc, Mayús…) ya salen en español, y los créditos también; ahora nombran además los sonidos (Kenney y Sonniss)."),
        ("03-newgame", "Un nuevo mago", ""),
    ]),
    ("Grimorio: portada", [("10-cover", "Portada (Esc)", "")]),
    ("Grimorio: Hechizos", [
        ("11-spells-make", "Hechizos", "Corregido: «Clic izquierdo · 1» ya tiene su espacio. Desde v0.74 cada forma se queda con su parte de la probabilidad de crítico (la lanza el 80%), y pasar del 100% da sobrecríticos."),
        ("12-spells-el", "Elementos", ""),
        ("13-spells-fo", "Formas", ""),
        ("14-spells-in", "Perspicacia", ""),
    ]),
    ("Grimorio: Yo", [
        ("15-self-profile", "Perfil", "Desde v0.74 muestra la probabilidad de crítico de cada uno de tus hechizos, con su forma aplicada, en vez del 5% de base."),
        ("16-self-tree", "Árbol del personaje", "Corregido: la pestaña ya no se corta detrás del círculo de puntos."),
        ("17-self-mirror", "Espejo", "Corregido: el título «Grimorio en la» es ahora «Mano del grimorio» (en inglés, «Grimoire hand»)."),
    ]),
    ("Grimorio: Diario", [
        ("18-journal-quests", "Misiones", ""),
        ("19-journal-deeds", "Hazañas", "Con esta partida aún no hay hazañas escritas, así que la página sale vacía; si quieres verla llena, la saco con una partida que tenga alguna."),
        ("20-journal-notes", "Notas de campo", ""),
        ("21-journal-combos", "Combos", ""),
        ("22-journal-seals", "Sellos", ""),
        ("23-journal-know", "Conocimiento", ""),
    ]),
]


def pages_section() -> dict | None:
    src = os.path.join("test", "pages")
    if not os.path.isdir(src): return None
    from PIL import Image
    os.makedirs(os.path.join(OUT, "img", "pages"), exist_ok=True)
    s = {"id": "paginas", "nombre": "Grimorio en capturas", "nota": (
        "Cada página de los menús y del grimorio, en español y en inglés, tal como se ve en el juego (con una partida "
        "avanzada). Mira si cada texto cabe, se lee bien y tiene sentido donde está; si una página tiene scroll, sale "
        "también el final. Pulsa una imagen para verla en grande. Donde vi algo raro, lo dice la nota."),
        "grupos": []}
    for title, pages in PAGES:
        g = {"titulo": title, "usos": []}
        for shot, name, note in pages:
            media = []
            for lang, lname in (("es", "Español"), ("en", "Inglés")):
                for end, ename in (("", ""), ("-end", " (final de la página)")):
                    f = os.path.join(src, f"{lang}-{shot}{end}.png")
                    if not os.path.exists(f): continue
                    out = f"img/pages/{lang}-{shot}{end}.webp"
                    Image.open(f).convert("RGB").save(os.path.join(OUT, out), "WEBP", quality=82)
                    media.append({"nombre": lname + ename, "img": out})
            if media: g["usos"].append({"id": "p-" + shot, "nombre": name, "nota": (("Lo que vi: " + note) if note else ""), "medios": media})
        s["grupos"].append(g)
    return s


def files_of(fid: str) -> list:
    fs = glob.glob(os.path.join(SRC, f"{fid}_*.ogg"))
    fs = [f for f in fs if re.fullmatch(re.escape(fid) + r"_\d+\.ogg", os.path.basename(f))]
    return sorted(fs, key=lambda f: int(re.findall(r"_(\d+)\.ogg$", f)[0]))


def main() -> None:
    # Empty the folder but keep it: a shell or server sitting in it would lock it on Windows.
    os.makedirs(OUT, exist_ok=True)
    for f in os.listdir(OUT):
        p = os.path.join(OUT, f)
        shutil.rmtree(p) if os.path.isdir(p) else os.remove(p)
    os.makedirs(os.path.join(OUT, "audio"))
    shutil.copy(os.path.join("tools", "review", "index.html"), os.path.join(OUT, "index.html"))
    cat = {"secciones": []}
    rec = recorded_section()
    if rec: cat["secciones"].append(rec)
    n = 0
    for sec in SECTIONS:
        s = {"id": sec["id"], "nombre": sec["nombre"], "nota": sec.get("nota", ""), "grupos": []}
        for g in sec["grupos"]:
            gg = {"titulo": g["titulo"], "usos": []}
            for u in g["usos"]:
                media = []
                for fid in u.get("files", [u["id"]]):
                    for f in files_of(fid):
                        name = os.path.basename(f)[:-4] + ".mp3"
                        mp3(f, os.path.join(OUT, "audio", name))
                        n += 1
                        label = f"Tono {int(fid[-1]) + 1}" if fid.startswith("organ_") else f"Variante {len(media) + 1}"
                        media.append({"nombre": label, "url": "audio/" + name})
                if u.get("notes"):
                    for k, p in enumerate(u["notes"]):
                        media.append({"nombre": f"Nota {k + 1}", "url": media[0]["url"], "rate": p})
                gg["usos"].append({"id": u["id"], "nombre": u["nombre"], "nota": u.get("nota", ""), "medios": media})
            s["grupos"].append(gg)
        cat["secciones"].append(s)
    cat["secciones"].append(texts_section())
    pg = pages_section()
    if pg: cat["secciones"].append(pg)
    lib, jobs = library_section()
    if jobs:
        os.makedirs(os.path.join(OUT, "audio", "n"))
        with ThreadPoolExecutor(8) as ex: spans = list(ex.map(lambda j: sprite(j[1]), jobs))
        for (gg, _), sp in zip(jobs, spans):
            for u in gg["usos"]:
                for m in u["medios"]:
                    m["start"], m["dur"] = sp[m.pop("i")]
                    n += 1
        cat["secciones"].append(lib)
    json.dump(cat, open(os.path.join(OUT, "catalogo.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print(f"wrote {OUT}: {n} sounds")


if __name__ == "__main__":
    main()
