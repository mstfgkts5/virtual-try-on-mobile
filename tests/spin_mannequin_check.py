"""360° dönen manken uçtan uca denemesi: çalışan backend'e (127.0.0.1:8001) video olmadan iş gönderir.

  backend\\venv\\Scripts\\python.exe tests\\spin_mannequin_check.py
Çıktı: _claude\\spin_check\\sheet_<kıyafet>.jpg ve timings.json
"""
import base64
import io
import json
import os
import time

import httpx as requests
from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
OUT = os.path.join(ROOT, "_claude", "spin_check")
os.makedirs(OUT, exist_ok=True)
API = "http://127.0.0.1:8001/api/v1/spin"
GARMENTS = [("sweater-wave", "upper"), ("trousers-m", "lower")]
GENDERS = ["female", "male"]


def run(gname, cat, gender):
    path = os.path.join(ROOT, "see_it_on", "assets", "images", "garments", f"{gname}.jpg")
    with open(path, "rb") as f:
        files = {"garment_front": ("front.jpg", f.read(), "image/jpeg")}
    t0 = time.perf_counter()
    r = requests.post(API, files=files, data={"category": cat, "person_set": f"mannequin_{gender}"}, timeout=60)
    r.raise_for_status()
    job, total = r.json()["job_id"], r.json()["total"]
    frames, first = [], None
    while True:
        s = requests.get(f"{API}/{job}", params={"since": len(frames)}, timeout=30).json()
        for fr in s["frames"]:
            frames.append(fr)
            if first is None:
                first = time.perf_counter() - t0
        if s["status"] in ("done", "failed", "cancelled"):
            break
        time.sleep(2)
    total_s = time.perf_counter() - t0
    imgs = [Image.open(io.BytesIO(base64.b64decode(f["image_base64"]))).convert("RGB") for f in frames]
    if imgs:
        tw, th = 192, 256
        cols = 10
        rows = (len(imgs) + cols - 1) // cols
        sheet = Image.new("RGB", (tw * cols, th * rows), "white")
        for i, im in enumerate(imgs):
            sheet.paste(im.resize((tw, th)), ((i % cols) * tw, (i // cols) * th))
        sheet.save(os.path.join(OUT, f"sheet_{gender}_{gname}.jpg"), quality=88)
    res = {"gender": gender, "garment": gname, "status": s["status"], "error": s.get("error"), "total": total,
           "frames": len(frames), "keys": sum(f["kind"] == "key" for f in frames),
           "first_frame_s": round(first or 0, 1), "total_s": round(total_s, 1),
           "views": [f["view"] for f in frames if f["kind"] == "key"]}
    print(res, flush=True)
    return res


if __name__ == "__main__":
    results = [run(g, c, s) for s in GENDERS for g, c in GARMENTS]
    with open(os.path.join(OUT, "timings.json"), "w", encoding="utf-8") as f:
        json.dump(results, f, indent=2, ensure_ascii=False)
    print("BITTI", flush=True)
