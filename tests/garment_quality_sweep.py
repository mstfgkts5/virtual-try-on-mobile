"""Hazır kıyafetlerde sonuç kalitesi: kıyafet görseli hazırlama (prepare_garment) açık/kapalı.

Telefon testi: mavi kazak (karenin tamamını dolduran görsel) iyi, diğer hazır kıyafetler bulanık.
  backend\\venv\\Scripts\\python.exe tests\\garment_quality_sweep.py
Çıktı: _claude\\garment_sweep\\grid_<kişi>.jpg, timings.json
"""
import json
import os
import sys
import time

from PIL import Image, ImageDraw

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
sys.path.insert(0, os.path.join(ROOT, "backend"))
from engine import CatVTONEngine  # noqa: E402
from person_crop import prepare_garment  # noqa: E402

OUT = os.path.join(ROOT, "_claude", "garment_sweep")
os.makedirs(OUT, exist_ok=True)
G = os.path.join(ROOT, "see_it_on", "assets", "images", "garments")
PEOPLE = [("gercek", os.path.join(ROOT, "real_test.jpg")), ("madrid", os.path.join(ROOT, "madrid_test.jpg")),
          ("model", os.path.join(ROOT, "model_test.jpg")),
          ("manken", os.path.join(ROOT, "see_it_on", "assets", "images", "mannequins", "m-m.jpg"))]
GARMENTS = [("shirt-stripe", "upper"), ("turtleneck", "upper"), ("hoodie", "upper"), ("blazer", "upper"),
            ("trousers-m", "lower")]
TW, TH = 360, 480


def tile(im, label):
    t = Image.new("RGB", (TW, TH), "white")
    im = im.copy()
    im.thumbnail((TW, TH))
    t.paste(im, ((TW - im.width) // 2, (TH - im.height) // 2))
    d = ImageDraw.Draw(t)
    d.rectangle((0, 0, TW, 18), fill=(0, 0, 0))
    d.text((4, 3), label, fill=(255, 255, 255))
    return t


def main():
    engine = CatVTONEngine()
    timings = []
    for pname, ppath in PEOPLE:
        if not os.path.exists(ppath):
            continue
        person = Image.open(ppath).convert("RGB")
        rows = []
        for gname, cat in GARMENTS:
            garment = Image.open(os.path.join(G, f"{gname}.jpg")).convert("RGB")
            row = [tile(garment, f"{gname} (ham)"), tile(prepare_garment(garment), "hazirlanmis")]
            for prep in (False, True):
                t = time.perf_counter()
                out = engine.run(person, garment, cat, prepare=prep)
                sec = time.perf_counter() - t
                timings.append({"person": pname, "garment": gname, "prepare": prep, "s": round(sec, 2)})
                print(pname, gname, prep, f"{sec:.1f}", flush=True)
                row.append(tile(out.image, f"{'YENI hazirlama' if prep else 'eski'} {sec:.1f}s"))
                out.image.save(os.path.join(OUT, f"{pname}_{gname}_{'new' if prep else 'old'}.jpg"), quality=92)
            rows.append(row)
        grid = Image.new("RGB", (TW * 4, TH * len(rows)), "white")
        for r, row in enumerate(rows):
            for c, t in enumerate(row):
                grid.paste(t, (c * TW, r * TH))
        grid.save(os.path.join(OUT, f"grid_{pname}.jpg"), quality=90)
    with open(os.path.join(OUT, "timings.json"), "w", encoding="utf-8") as f:
        json.dump(timings, f, indent=2)
    print("BITTI", flush=True)


if __name__ == "__main__":
    main()
