"""Canlı deneme ve tam sonuç kalite taraması, 2. tur (telefon testi: "kalite hâlâ eksik").

Önizleme: model çözünürlüğü/adım/renk düzeltme ve sonucun net kamera karesine geri yapıştırılması
(canvas_height). Tam sonuç: 768x1024'te 8 / 12 / 16 adım. Backend kapalıyken çalıştırılır.

  backend\\venv\\Scripts\\python.exe tests\\live_quality_sweep2.py
Çıktı: _claude\\live_sweep2\\ (grid_*.jpg, timings.json)
"""
import json
import os
import sys
import time

from PIL import Image, ImageDraw

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
sys.path.insert(0, os.path.join(ROOT, "backend"))
from engine import CatVTONEngine  # noqa: E402

OUT = os.path.join(ROOT, "_claude", "live_sweep2")
os.makedirs(OUT, exist_ok=True)
ASSETS = os.path.join(ROOT, "see_it_on", "assets", "images")

# (etiket, kwargs)
PREVIEW = [
    ("simdiki 480x640 6", dict(steps=6, size=(480, 640), crop_person=False, color_fix=False)),
    ("480x640 6 net", dict(steps=6, size=(480, 640), crop_person=False, color_fix=False, canvas_height=960)),
    ("480x640 8 net+renk", dict(steps=8, size=(480, 640), crop_person=False, color_fix=True, canvas_height=960)),
    ("576x768 6 net", dict(steps=6, size=(576, 768), crop_person=False, color_fix=False, canvas_height=960)),
    ("576x768 8 net+renk", dict(steps=8, size=(576, 768), crop_person=False, color_fix=True, canvas_height=960)),
]
FULL = [
    ("tam 8 adim (simdiki)", dict(steps=8)),
    ("tam 12 adim", dict(steps=12)),
    ("tam 16 adim", dict(steps=16)),
]
TW, TH = 450, 600


def half_body(path):
    im = Image.open(path).convert("RGB")
    w, h = im.size
    return im.crop((0, 0, w, int(h * 0.55)))


def sweep(engine, tag, person, garment, cat, settings, timings):
    tiles = []
    for label, kw in settings:
        engine.run(person, garment, cat, **kw)  # ısınma
        runs = []
        for _ in range(3):
            t = time.perf_counter()
            out = engine.run(person, garment, cat, **kw)
            runs.append(time.perf_counter() - t)
        sec = sorted(runs)[1]
        timings.append({"case": tag, "setting": label, "median_s": round(sec, 3), "out": list(out.image.size)})
        print(f"{tag:32s} {label:22s} {sec:.2f} s {out.image.size}", flush=True)
        tile = out.image.resize((TW, TH), Image.LANCZOS)
        d = ImageDraw.Draw(tile)
        d.rectangle((0, 0, TW, 34), fill=(0, 0, 0))
        d.text((6, 3), label, fill=(255, 255, 255))
        d.text((6, 18), f"{sec:.2f} s", fill=(255, 220, 120))
        tiles.append(tile)
    grid = Image.new("RGB", (TW * len(tiles), TH), "white")
    for i, t in enumerate(tiles):
        grid.paste(t, (TW * i, 0))
    grid.save(os.path.join(OUT, f"grid_{tag}.jpg"), quality=92)


def main():
    people = [("manken_yakin", half_body(os.path.join(ASSETS, "mannequins", "m-m.jpg")))]
    real = os.path.join(ROOT, "real_test.jpg")
    if os.path.exists(real):
        people.append(("gercek_foto", Image.open(real).convert("RGB")))
    garments = [("shirt-stripe", "upper"), ("sweater-wave", "upper")]
    engine = CatVTONEngine()
    timings = []
    for pname, person in people:
        for gname, cat in garments:
            garment = Image.open(os.path.join(ASSETS, "garments", f"{gname}.jpg")).convert("RGB")
            sweep(engine, f"onizleme_{pname}_{gname}", person, garment, cat, PREVIEW, timings)
    full_person = Image.open(os.path.join(ASSETS, "mannequins", "m-m.jpg")).convert("RGB")
    for gname in ("shirt-stripe", "sweater-wave"):
        garment = Image.open(os.path.join(ASSETS, "garments", f"{gname}.jpg")).convert("RGB")
        sweep(engine, f"tam_manken_{gname}", full_person, garment, "upper", FULL, timings)
    if os.path.exists(real):
        garment = Image.open(os.path.join(ASSETS, "garments", "shirt-stripe.jpg")).convert("RGB")
        sweep(engine, "tam_gercek_shirt-stripe", Image.open(real).convert("RGB"), garment, "upper", FULL, timings)
    with open(os.path.join(OUT, "timings.json"), "w", encoding="utf-8") as f:
        json.dump(timings, f, indent=2)
    print("BITTI", flush=True)


if __name__ == "__main__":
    main()
