"""Canlı deneme (önizleme) kalite/hız taraması.

Aynı kişi ve kıyafetle farklı çözünürlük/adım ayarlarını çalıştırır, süreleri ölçer ve
karşılaştırma görseli kaydeder. Çalışan backend kapalıyken çalıştırılır (GPU tek model alır).

  backend\\venv\\Scripts\\python.exe tests\\live_quality_sweep.py
Çıktı: _claude\\live_sweep\\ (grid_*.jpg, timings.json)
"""
import json
import os
import sys
import time

from PIL import Image, ImageDraw

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
sys.path.insert(0, os.path.join(ROOT, "backend"))
from engine import CatVTONEngine  # noqa: E402

OUT = os.path.join(ROOT, "_claude", "live_sweep")
os.makedirs(OUT, exist_ok=True)
ASSETS = os.path.join(ROOT, "see_it_on", "assets", "images")

# (etiket, genişlik, yükseklik, adım, renk düzeltme)
SETTINGS = [
    ("simdiki 384x512 3 adim", 384, 512, 3, False),
    ("384x512 6 adim", 384, 512, 6, False),
    ("432x576 6 adim", 432, 576, 6, False),
    ("480x640 6 adim", 480, 640, 6, False),
    ("480x640 6 adim +renk", 480, 640, 6, True),
    ("480x640 8 adim", 480, 640, 8, False),
]


def half_body(path):
    """Canlı denemedeki gibi yakın kadraj: kişinin üst yarısı (baş + gövde)."""
    im = Image.open(path).convert("RGB")
    w, h = im.size
    return im.crop((0, 0, w, int(h * 0.55)))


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
            tiles = []
            for label, w, h, steps, color in SETTINGS:
                engine.run(person, garment, cat, steps=steps, size=(w, h), crop_person=False, color_fix=color)  # ısınma
                runs = []
                for _ in range(3):
                    t = time.perf_counter()
                    out = engine.run(person, garment, cat, steps=steps, size=(w, h), crop_person=False, color_fix=color)
                    runs.append(time.perf_counter() - t)
                sec = sorted(runs)[1]
                timings.append({"person": pname, "garment": gname, "setting": label, "median_s": round(sec, 3)})
                print(f"{pname:13s} {gname:13s} {label:22s} {sec:.2f} s", flush=True)
                tile = out.image.resize((300, 400), Image.LANCZOS)
                d = ImageDraw.Draw(tile)
                d.rectangle((0, 0, 300, 34), fill=(0, 0, 0))
                d.text((6, 3), label, fill=(255, 255, 255))
                d.text((6, 18), f"{sec:.2f} s", fill=(255, 220, 120))
                tiles.append(tile)
            grid = Image.new("RGB", (300 * len(tiles), 400), "white")
            for i, t in enumerate(tiles):
                grid.paste(t, (300 * i, 0))
            grid.save(os.path.join(OUT, f"grid_{pname}_{gname}.jpg"), quality=90)
    with open(os.path.join(OUT, "timings.json"), "w", encoding="utf-8") as f:
        json.dump(timings, f, indent=2)
    print("BITTI", flush=True)


if __name__ == "__main__":
    main()
