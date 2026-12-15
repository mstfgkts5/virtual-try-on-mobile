import asyncio
import base64
import glob
import io
import os
import sys
from contextlib import asynccontextmanager

from fastapi import FastAPI, File, Form, HTTPException, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from PIL import Image, ImageOps, UnidentifiedImageError

import spin_frames
from spin_jobs import SpinJobManager

sys.stdout.reconfigure(encoding="utf-8")  # Windows konsolunda Türkçe log'lar için

MAX_UPLOAD_BYTES = 15 * 1024 * 1024
# Canlı deneme profili. Telefon testi (2026-12-14): 384x512 · 3 adımda kıyafet dağılıyordu.
# tests/live_quality_sweep.py: 480x640 · 6 adım net (~3,8–4,1 sn, şarjda); 8 adım farkı küçük.
PREVIEW_SIZE = (480, 640)
PREVIEW_STEPS = 6
# Telefon testi (2. tur): yüz ve arka plan da 480x640'a inip bulanıklaşıyordu. Model yine 480x640'ta
# çalışır, sonuç 960 piksel yüksekliğindeki kamera karesine geri yapıştırılır (yalnız kıyafet modelden).
# tests/live_quality_sweep2/3.py: 576x768 kolları bozdu (uzun kollu kazak kısa kollu), 768x1024 · 4–5 adım
# 8–12 sn ve daha kötü; tam sonuçta 12/16 adım 8 adımdan görünür farklı değil (+5/+11 sn)
PREVIEW_CANVAS_HEIGHT = 960
# Hazır manken dönüşü (video gerekmez): spin_person/<male|female>/ içinde ön 3/4, yan, arka görselleri;
# aynalanarak tam tura tamamlanır
SPIN_PERSON_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "spin_person")
SPIN_SIZE = (576, 768)  # 360° karelerinde hız öncelikli (12 kare x ~5 sn)
engine = None  # CatVTONEngine, sunucu açılırken yüklenir
engine_error = None
spin_manager = None  # SpinJobManager, model yüklenince kurulur


@asynccontextmanager
async def lifespan(_: FastAPI):
    global engine, engine_error, spin_manager
    try:
        from engine import CatVTONEngine
        print("[SeeItOn] CatVTON modeli GPU'ya yükleniyor...")
        engine = await asyncio.to_thread(
            CatVTONEngine,
            # Tam sonuç CatVTON'un eğitildiği çözünürlükte: 576x768'de gerçek fotoğraflarda desen
            # ve kumaş bozuluyordu (tanı: report_figures/diag_*.jpg, 2026-11-14)
            int(os.getenv("TRYON_WIDTH", "768")),
            int(os.getenv("TRYON_HEIGHT", "1024")),
        )
        print(f"[SeeItOn] Model hazır: {engine.gpu_info()}")

        def run_frame(person, garment, category):
            out = engine.run(person, garment, category, size=SPIN_SIZE, crop_person=False)  # 12 kare: hızlı profil
            return out.image, out.render_time_sec

        spin_manager = SpinJobManager(run_frame, engine.is_back_view, interpolate=engine.interpolate)
    except Exception as e:
        engine_error = str(e)
        print(f"[HATA] Model yüklenemedi: {e}")
    yield


app = FastAPI(
    title="SeeItOn - Local Try-On Backend",
    description="CatVTON ile yerel GPU üzerinde üst, alt ve tam kıyafet sanal deneme.",
    version="4.0.0",
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/")
def root():
    return {"status": "online", "service": "SeeItOn", "engine": "CatVTON (local GPU)"}


@app.get("/health")
def health():
    if engine is None:
        return {"status": "loading" if engine_error is None else "error", "detail": engine_error}
    return {"status": "ok", "engine": "CatVTON", "gpu": engine.gpu_info()}


async def _read_image(upload: UploadFile, label: str) -> Image.Image:
    data = await upload.read()
    if not data:
        raise HTTPException(status_code=400, detail=f"{label} boş yüklendi.")
    if len(data) > MAX_UPLOAD_BYTES:
        raise HTTPException(status_code=413, detail=f"{label} 15 MB sınırını aşıyor.")
    try:
        image = Image.open(io.BytesIO(data))
        image.load()
        return image
    except UnidentifiedImageError:
        raise HTTPException(status_code=400, detail=f"{label} geçerli bir görsel değil.")


@app.post("/api/v1/tryon")
async def process_tryon(
    person_image: UploadFile = File(...),
    garment_image: UploadFile = File(...),
    category: str = Form("upper"),
    steps: int = Form(8),
    seed: int = Form(42),
    preview: bool = Form(False),
):
    if engine is None:
        raise HTTPException(status_code=503, detail=engine_error or "Model henüz yükleniyor, birazdan tekrar deneyin.")

    try:
        engine.normalize_category(category)
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    if not 4 <= steps <= 50:
        raise HTTPException(status_code=400, detail="steps 4 ile 50 arasında olmalı.")

    person = await _read_image(person_image, "Kişi fotoğrafı")
    garment = await _read_image(garment_image, "Kıyafet fotoğrafı")

    # Canlı deneme önizlemesi: DPM++ 6 adım · 480x640, net kareye geri yapıştırılır; kaydederken tam kalite
    size = PREVIEW_SIZE if preview else None
    if preview:
        steps = PREVIEW_STEPS
    print(f"[SeeItOn] İstek -> kategori: {category}, adım: {steps}{' (önizleme)' if preview else ''}")
    try:
        output = await asyncio.to_thread(
            engine.run, person, garment, category, steps, 2.5, seed, size, not preview,
            **({"canvas_height": PREVIEW_CANVAS_HEIGHT} if preview else {}),
        )
    except Exception as e:
        print(f"[HATA] Çıkarım hatası: {e}")
        raise HTTPException(status_code=500, detail=f"Model çalıştırılamadı: {e}")

    print(f"[SeeItOn] Tamamlandı ({output.render_time_sec} sn)")
    # Kırpılmış kişi fotoğrafı da dönülür; uygulama önce/sonra karşılaştırmasını
    # orijinal (kırpılmamış) fotoğrafla yaparsa iki görsel üst üste oturmaz
    # Önizleme ağda hızlı gitsin diye küçük JPEG'tir (PNG'nin ~1/10'u); kişi fotoğrafı gerekmez
    result = {
        "image_base64": _encode(output.image, "JPEG", 90) if preview else _encode(output.image, "PNG"),
        "category": output.category,
        "render_time": output.render_time_sec,
        "width": output.image.width,
        "height": output.image.height,
        "preview": preview,
    }
    if not preview:
        result["person_base64"] = _encode(output.person, "JPEG")
    return result


@app.post("/api/v1/check_photo")
async def check_photo(person_image: UploadFile = File(...), category: str = Form("upper")):
    """Deneme öncesi fotoğraf kontrolü: kişi yok / küçük / arkası dönük / birden fazla kişi..."""
    if engine is None:
        raise HTTPException(status_code=503, detail=engine_error or "Model henüz yükleniyor, birazdan tekrar deneyin.")
    try:
        engine.normalize_category(category)
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    person = await _read_image(person_image, "Kişi fotoğrafı")
    warnings = await asyncio.to_thread(engine.check_photo, person, category)
    if warnings:
        print(f"[SeeItOn] Fotoğraf uyarıları: {', '.join(warnings)}")
    return {"warnings": warnings}


def _require_engine() -> None:
    if engine is None or spin_manager is None:
        raise HTTPException(status_code=503, detail=engine_error or "Model henüz yükleniyor, birazdan tekrar deneyin.")


def mannequin_turn(folder: str | None = None) -> list[Image.Image]:
    """Hazır manken dönüşü: klasördeki görseller ada göre (ön 3/4, yan, arka), ardından son kare hariç
    aynalanmış kopyaları ters sırada (yan', ön 3/4') eklenir; tools/make_spin_set.py --mirror ile aynı tur."""
    folder = folder or os.path.join(SPIN_PERSON_DIR, "male")
    paths = sorted(p for p in glob.glob(os.path.join(folder, "*")) if p.lower().endswith((".png", ".jpg", ".jpeg")))
    if not paths:
        raise HTTPException(status_code=500, detail="Hazır manken dönüş görselleri bulunamadı.")
    views = [ImageOps.fit(Image.open(p).convert("RGB"), (768, 1024), method=Image.LANCZOS) for p in paths]
    return views + [v.transpose(Image.FLIP_LEFT_RIGHT) for v in reversed(views[:-1])]


@app.post("/api/v1/spin")
async def start_spin(
    video: UploadFile | None = File(None),
    garment_front: UploadFile = File(...),
    garment_back: UploadFile | None = File(None),
    category: str = Form("upper"),
    frames: int = Form(12),
    person_set: str | None = Form(None),
):
    """360° dönüş: videodan `frames` kare alınır (ya da person_set=mannequin ile hazır manken dönüşü
    kullanılır), her biri sırayla giydirilir; iş numarası döner."""
    _require_engine()
    try:
        engine.normalize_category(category)
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    # "mannequin" eski istemciler için erkek manken demektir
    genders = {"mannequin": "male", "mannequin_male": "male", "mannequin_female": "female"}
    if person_set not in (None, "", *genders):
        raise HTTPException(status_code=400, detail="person_set: mannequin_male ya da mannequin_female olmalı.")
    gender = genders.get(person_set or "")
    if gender is None and not 4 <= frames <= 16:
        raise HTTPException(status_code=400, detail="frames 4 ile 16 arasında olmalı.")

    data = None
    if gender is None:
        if video is None:
            raise HTTPException(status_code=400, detail="Dönüş videosu ya da hazır manken seçilmeli.")
        data = await video.read()
        if not data:
            raise HTTPException(status_code=400, detail="Video boş yüklendi.")
        if len(data) > spin_frames.MAX_VIDEO_BYTES:
            raise HTTPException(status_code=400, detail="Video 60 MB sınırını aşıyor.")
    front = (await _read_image(garment_front, "Kıyafet ön görseli")).convert("RGB")
    back = (await _read_image(garment_back, "Kıyafet arka görseli")).convert("RGB") if garment_back else None
    if data is None:
        people = await asyncio.to_thread(mannequin_turn, os.path.join(SPIN_PERSON_DIR, gender))
    else:
        try:
            people = await asyncio.to_thread(spin_frames.extract_frames, data, frames)
        except spin_frames.VideoError as e:
            raise HTTPException(status_code=400, detail=str(e))

    job_id = spin_manager.submit(people, front, back, category)
    print(f"[SeeItOn] Dönüş işi {job_id[:8]} -> {len(people)} kare, kategori: {category}, arka görsel: {back is not None}")
    return {"job_id": job_id, "total": spin_manager.status(job_id)["total"]}


@app.get("/api/v1/spin/{job_id}")
def spin_status(job_id: str, since: int = 0):
    _require_engine()
    try:
        s = spin_manager.status(job_id, since)
    except KeyError:
        raise HTTPException(status_code=404, detail="Dönüş işi bulunamadı.")
    s["frames"] = [
        # JPEG: kare başına PNG'nin ~1/5'i; zayıf Wi-Fi'da sorgular zaman aşımına düşmesin
        {"index": f["index"], "kind": f.get("kind", "key"), "view": f["view"],
         "image_base64": _encode(f["image"], "JPEG", quality=90), "render_time": f["render_time"]}
        for f in s["frames"]
    ]
    return s


@app.delete("/api/v1/spin/{job_id}")
def cancel_spin(job_id: str):
    _require_engine()
    try:
        spin_manager.cancel(job_id)
    except KeyError:
        raise HTTPException(status_code=404, detail="Dönüş işi bulunamadı.")
    print(f"[SeeItOn] Dönüş işi {job_id[:8]} iptal edildi")
    return {"status": "cancelled"}


def _encode(image: Image.Image, fmt: str, quality: int = 95) -> str:
    buffer = io.BytesIO()
    image.convert("RGB").save(buffer, format=fmt, **({"quality": quality} if fmt == "JPEG" else {}))
    return base64.b64encode(buffer.getvalue()).decode("ascii")


if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=8000)
