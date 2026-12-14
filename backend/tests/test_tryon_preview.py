import base64
import io
import types

import pytest
from fastapi.testclient import TestClient
from PIL import Image

import main


def png(color="red"):
    buf = io.BytesIO()
    Image.new("RGB", (8, 8), color).save(buf, format="PNG")
    return buf.getvalue()


class RecordingEngine:
    def __init__(self):
        self.calls = []

    @staticmethod
    def normalize_category(category):
        if category not in ("upper", "lower", "overall"):
            raise ValueError("Geçersiz kategori")
        return category

    def run(self, person, garment, category, steps=8, guidance_scale=2.5, seed=42, size=None, crop_person=True,
            canvas_height=None):
        self.calls.append({"steps": steps, "size": size})
        self.canvas_height = canvas_height
        self.crop = crop_person
        img = Image.new("RGB", size or (576, 768), "blue")
        return types.SimpleNamespace(image=img, person=img, category=category, render_time_sec=0.5)


@pytest.fixture
def client(monkeypatch):
    eng = RecordingEngine()
    monkeypatch.setattr(main, "engine", eng)
    return TestClient(main.app), eng


def post(c, **data):
    files = {"person_image": ("p.png", png(), "image/png"), "garment_image": ("g.png", png("blue"), "image/png")}
    return c.post("/api/v1/tryon", files=files, data=data)


def test_preview_uses_fast_profile(client):
    c, eng = client
    r = post(c, category="upper", preview="true")
    assert r.status_code == 200, r.text
    # Canlı deneme: DPM++ 6 adım · 480x640 (tarama 2026-12-14: 3 adımda kıyafet dağılıyordu)
    assert eng.calls[-1] == {"steps": 6, "size": (480, 640)}
    assert eng.crop is False  # önizlemede kişi kırpma yok (hız)
    assert eng.canvas_height == 960  # yüz ve arka plan net kameradan
    assert r.json()["width"] == 480 and r.json()["preview"] is True
    # Ağda hızlı gitsin: JPEG ve kişi fotoğrafı yok
    assert base64.b64decode(r.json()["image_base64"])[:2] == bytes([0xFF, 0xD8])
    assert "person_base64" not in r.json()


def test_full_quality_by_default(client):
    c, eng = client
    r = post(c, category="upper")
    assert r.status_code == 200
    assert eng.calls[-1] == {"steps": 8, "size": None}
    assert eng.crop is True
    assert eng.canvas_height is None
    assert r.json()["preview"] is False
    assert base64.b64decode(r.json()["image_base64"])[:4] == bytes([0x89]) + b"PNG"
    assert "person_base64" in r.json()
