"""A listening sheet: every sound of the game on one page, grouped, with its variants, so the owner can hear them
and pick. Writes test/sounds.html with the sounds inside (opens anywhere, the app's file pane included).
Usage: python tools/sound/sheet.py
"""
import base64
import glob
import os
import re

SRC = os.path.join("godot", "assets", "sounds")
OUT = os.path.join("test", "sounds.html")
GROUPS = [
    ("Interface and the grimoire", ["ui_click", "ui_back", "book_open", "book_close", "page"]),
    ("You", ["step", "cast", "dash", "hurt", "fall", "level", "learn", "chest"]),
    ("Spells striking", ["hit_fire", "hit_water", "hit_lightning", "hit_frost", "hit_earth", "hit_steel", "hit_wind", "hit_sand", "hit_plant", "hit_steam", "die"]),
    ("The Sky Spire", ["wind_loop", "gust_warn", "gust", "creak", "grille", "latch", "drawbridge", "bell", "rod", "thunder", "waystone", "current"]),
    ("The belfry's tune (bells at their pitch) and the organ", ["organ_0", "organ_1", "organ_2", "organ_3"]),
    ("A master's mana bursting out", ["burst", "burst_magic"]),
]
PITCH = [1.0, 1.189, 1.335, 1.498]


def main() -> None:
    rows = []
    for title, ids in GROUPS:
        rows.append(f"<h2>{title}</h2>")
        for sid in ids:
            files = sorted(glob.glob(os.path.join(SRC, f"{sid}_*.ogg")), key=lambda f: int(re.findall(r"_(\d+)\.ogg$", f)[0]))
            btns = []
            for f in files:
                b64 = base64.b64encode(open(f, "rb").read()).decode()
                btns.append(f'<button data-src="data:audio/ogg;base64,{b64}">{len(btns) + 1}</button>')
            if sid == "bell":
                b64 = base64.b64encode(open(files[0], "rb").read()).decode()
                for k, p in enumerate(PITCH):
                    btns.append(f'<button class="note" data-rate="{p}" data-src="data:audio/ogg;base64,{b64}">bell {k + 1}</button>')
            rows.append(f'<div class="row"><code>{sid}</code>{"".join(btns)}</div>')
    html = """<!DOCTYPE html><html><head><meta charset="utf-8"><title>Arcanum: sounds</title><style>
body{background:#17132e;color:#e9e4ff;font:15px system-ui;margin:28px;max-width:900px}
h1{font-weight:600}h2{color:#cbb8ff;font-weight:600;margin-top:26px}
.row{display:flex;gap:6px;align-items:center;margin:6px 0;flex-wrap:wrap}
code{width:120px;color:#ffd76a}
button{background:#2a2350;color:#e9e4ff;border:1px solid #4b3f86;border-radius:6px;padding:5px 11px;cursor:pointer}
button:hover{background:#3a2f70}button.note{border-color:#8a7a3a}
</style></head><body><h1>Arcanum: every sound</h1>
<p>Click a number to hear that variant (the game picks one at random each time, and varies the pitch a little).
Loops play a few seconds.</p>""" + "\n".join(rows) + """
<script>
let cur=null;
document.querySelectorAll('button').forEach(b=>b.onclick=()=>{
  if(cur){cur.pause()}
  const a=new Audio(b.dataset.src); a.preservesPitch=false; a.playbackRate=+(b.dataset.rate||1); a.play(); cur=a;
  setTimeout(()=>{if(cur===a&&a.duration>6)a.pause()},6000);
});
</script></body></html>"""
    os.makedirs("test", exist_ok=True)
    open(OUT, "w", encoding="utf-8").write(html)
    print(f"wrote {OUT} ({os.path.getsize(OUT) // 1024} KB)")


if __name__ == "__main__":
    main()
