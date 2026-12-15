import base64
import io

import pytest
from fastapi.testclient import TestClient
from PIL import Image

import main
import spin_frames
from spin_jobs import SpinJobManager
from tests.videos import make_video


class FakeEngine:
    @staticmethod
    def normalize_category(category):
        if category not in ("upper", "lower", "overall"):
            raise ValueError(f"Geçersiz kategori: '{category}'.")
        return category


def png_bytes(color="red"):
    buf = io.BytesIO()
    Image.new("RGB", (8, 8), color).save(buf, format="PNG")
    return buf.getvalue()


@pytest.fixture
def api(monkeypatch):
    manager = SpinJobManager(lambda p, g, c: (p.copy(), 1.0), lambda p: False, start_thread=False)
    monkeypatch.setattr(main, "engine", FakeEngine())
    monkeypatch.setattr(main, "spin_manager", manager)
    return TestClient(main.app), manager


def post(client, video=None, frames=None, category="upper", back=True):
    files = {
        "video": ("turn.mp4", video if video is not None else make_video(64, 112, 2), "video/mp4"),
        "garment_front": ("front.png", png_bytes(), "image/png"),
    }
    if back:
        files["garment_back"] = ("back.png", png_bytes("blue"), "image/png")
    data = {"category": category}
    if frames is not None:
        data["frames"] = str(frames)
    return client.post("/api/v1/spin", files=files, data=data)


def test_post_returns_job_and_total(api):
    client, _ = api
    r = post(client)
    assert r.status_code == 200, r.text
    assert r.json()["total"] == 12 and r.json()["job_id"]


def test_post_without_back_image(api):
    client, _ = api
    assert post(client, back=False).status_code == 200


def test_post_frames_param(api):
    client, _ = api
    assert post(client, frames=4).json()["total"] == 4
    assert post(client, frames=3).status_code == 400
    assert post(client, frames=16).json()["total"] == 16
    assert post(client, frames=17).status_code == 400


def test_post_bad_category_400(api):
    client, _ = api
    assert post(client, category="hat").status_code == 400


def test_post_bad_video_400_with_hint(api):
    client, _ = api
    r = post(client, video=b"not a video")
    assert r.status_code == 400
    assert "En Uyumlu" in r.json()["detail"]


def test_post_too_large_400(api, monkeypatch):
    client, _ = api
    monkeypatch.setattr(spin_frames, "MAX_VIDEO_BYTES", 1000)
    r = post(client, video=b"x" * 2000)
    assert r.status_code == 400


def test_post_engine_missing_503(api, monkeypatch):
    client, _ = api
    monkeypatch.setattr(main, "engine", None)
    assert post(client).status_code == 503


def test_get_returns_base64_frames_since(api):
    client, manager = api
    job = post(client, frames=4).json()["job_id"]
    manager.step()
    manager.step()
    r = client.get(f"/api/v1/spin/{job}", params={"since": 1})
    body = r.json()
    assert body["status"] == "running" and body["done"] == 2 and body["total"] == 4
    assert [f["index"] for f in body["frames"]] == [1]
    frame = body["frames"][0]
    assert frame["view"] == "front" and frame["render_time"] == 1.0 and frame["kind"] == "key"
    decoded = Image.open(io.BytesIO(base64.b64decode(frame["image_base64"])))
    assert decoded.format == "JPEG"  # kareler hafif olsun diye JPEG


def test_get_unknown_404(api):
    client, _ = api
    assert client.get("/api/v1/spin/nope").status_code == 404


def post_mannequin(client, **data):
    files = {"garment_front": ("front.png", png_bytes(), "image/png")}
    return client.post("/api/v1/spin", files=files, data={"category": "upper", "person_set": "mannequin", **data})


def test_post_mannequin_set_without_video(api, tmp_path, monkeypatch):
    client, manager = api
    for gender, color in (("male", "white"), ("female", "pink")):
        (tmp_path / gender).mkdir()
        for name in ("01_front34.png", "02_side.png", "03_back.png"):
            Image.new("RGB", (60, 80), color).save(tmp_path / gender / name)
    monkeypatch.setattr(main, "SPIN_PERSON_DIR", str(tmp_path))
    r = post_mannequin(client)  # eski istemci: "mannequin" = erkek
    assert r.status_code == 200, r.text
    # ön34, yan, arka + aynalanmış yan, ön34 = 5 ana kare; frames parametresi yok sayılır
    assert r.json()["total"] == 5
    assert post_mannequin(client, frames="99").json()["total"] == 5
    for person_set, color in (("mannequin_male", (255, 255, 255)), ("mannequin_female", (255, 192, 203))):
        job = post_mannequin(client, person_set=person_set).json()["job_id"]
        assert manager._jobs[job].frames[0].getpixel((10, 10)) == color


def test_mannequin_turn_mirrors_half_turn(tmp_path):
    for i, c in enumerate(["red", "green", "blue"]):
        im = Image.new("RGB", (60, 80), c)
        im.paste((0, 0, 0), (0, 0, 30, 80))  # sol yarı siyah: aynalanınca sağa geçer
        im.save(tmp_path / f"0{i}.png")
    views = main.mannequin_turn(str(tmp_path))
    assert len(views) == 5 and all(v.size == (768, 1024) for v in views)
    # sıra: ön34(kırmızı), yan(yeşil), arka(mavi), yan'(yeşil, aynalı), ön34'(kırmızı, aynalı)
    assert views[1].getpixel((100, 512)) == (0, 0, 0) and views[3].getpixel((100, 512))[1] > 100
    assert views[3].getpixel((700, 512)) == (0, 0, 0)
    assert views[4].getpixel((100, 512))[0] > 200 and views[4].getpixel((700, 512)) == (0, 0, 0)


def test_post_without_video_or_set_400(api):
    client, _ = api
    files = {"garment_front": ("front.png", png_bytes(), "image/png")}
    assert client.post("/api/v1/spin", files=files, data={"category": "upper"}).status_code == 400
    assert post_mannequin(client, person_set="robot").status_code == 400


def test_bundled_mannequin_views_exist():
    for gender in ("male", "female"):
        assert len(main.mannequin_turn(main.os.path.join(main.SPIN_PERSON_DIR, gender))) == 5


def test_delete_unknown_404(api):
    client, _ = api
    assert client.delete("/api/v1/spin/nope").status_code == 404


def test_delete_cancels(api):
    client, _ = api
    job = post(client).json()["job_id"]
    assert client.delete(f"/api/v1/spin/{job}").json() == {"status": "cancelled"}
    assert client.get(f"/api/v1/spin/{job}").json()["status"] == "cancelled"
