"""Yeni üretilen hazır kıyafet görselleri (keskin, 3:4) ile eskilerin karşılaştırması.
Eski sonuçlar tests/garment_quality_sweep.py çıktısından (_claude/garment_sweep/<kişi>_<kıyafet>_old.jpg).
  backend\\venv\\Scripts\\python.exe tests\\new_garment_check.py
"""
import os
import sys
import time

from PIL import Image, ImageDraw

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
sys.path.insert(0, os.path.join(ROOT, "backend"))
from engine import CatVTONEngine  # noqa: E402

SW = os.path.join(ROOT, "_claude", "garment_sweep")
NEW = os.path.join(ROOT, "_claude", "new_garments")
OLD = os.path.join(ROOT, "see_it_on", "assets", "images", "garments")
PEOPLE = [("gercek", os.path.join(ROOT, "real_test.jpg")), ("madrid", os.path.join(ROOT, "madrid_test.jpg")),
          ("manken", os.path.join(ROOT, "see_it_on", "assets", "images", "mannequins", "m-m.jpg"))]
GARMENTS = ["hoodie", "turtleneck", "shirt-stripe", "blazer"]
TW, TH = 300, 400


def tile(im, label):
    t = Image.new("RGB", (TW, TH), "white")
    im = im.copy()
    im.thumbnail((TW, TH))
    t.paste(im, ((TW - im.width) // 2, (TH - im.height) // 2))
    d = ImageDraw.Draw(t)
    d.rectangle((0, 0, TW, 16), fill=(0, 0, 0))
    d.text((4, 2), label, fill=(255, 255, 255))
    return t


engine = CatVTONEngine()
for pname, ppath in PEOPLE:
    person = Image.open(ppath).convert("RGB")
    rows = []
    for g in GARMENTS:
        new_g = Image.open(os.path.join(NEW, f"{g}.jpg")).convert("RGB")
        t = time.perf_counter()
        out = engine.run(person, new_g, "upper")
        print(pname, g, f"{time.perf_counter() - t:.1f}", flush=True)
        out.image.save(os.path.join(SW, f"{pname}_{g}_newimg.jpg"), quality=92)
        old_res = Image.open(os.path.join(SW, f"{pname}_{g}_old.jpg"))
        rows.append([tile(Image.open(os.path.join(OLD, f"{g}.jpg")), f"{g} eski gorsel"), tile(old_res, "eski sonuc"),
                     tile(new_g, "YENI gorsel"), tile(out.image, "YENI sonuc")])
    grid = Image.new("RGB", (TW * 4, TH * len(rows)), "white")
    for r, row in enumerate(rows):
        for c, im in enumerate(row):
            grid.paste(im, (c * TW, r * TH))
    grid.save(os.path.join(SW, f"newimg_{pname}.jpg"), quality=90)
print("BITTI", flush=True)
