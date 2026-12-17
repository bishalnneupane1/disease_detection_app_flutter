import io

import numpy as np
from PIL import Image

from app.api import routes
from app.services.prediction_service import DISEASE_CLASSES


class FakeModel:
    """Returns fixed scores and remembers the input it was given."""

    def __init__(self, **scores):
        self.scores = scores
        self.seen = None

    def predict(self, batch, verbose=0):
        self.seen = batch
        row = np.zeros(len(DISEASE_CLASSES))
        for name, value in self.scores.items():
            row[DISEASE_CLASSES.index(name)] = value
        return row[None, :]


def photo(size=(300, 100)):
    image = Image.new("RGB", size, (0, 0, 0))
    image.paste((255, 0, 0), (100, 0, 200, 100))
    data = io.BytesIO()
    image.save(data, "PNG")
    return {"image": ("leaf.png", data.getvalue(), "image/png")}


def submission(**changes):
    return {
        "id": "scan-1",
        "image_path": "leaf.jpg",
        "predicted_disease": "Late Blight",
        "confidence": 0.9,
        "crop_type": "Tomato",
        "timestamp": "2026-12-17T10:00:00",
        "latitude": 28.2,
        "longitude": 83.9,
        **changes,
    }


def test_predict_without_a_model_says_so_instead_of_guessing(client):
    response = client.post("/api/v1/predict", files=photo(), data={"crop_type": "Tomato"})
    assert response.status_code == 503


def test_predict_only_considers_the_given_crop(client, monkeypatch):
    model = FakeModel(Potato___Early_blight=0.6, Tomato___Late_blight=0.3, Tomato___healthy=0.1)
    monkeypatch.setattr(routes.prediction_service, "model", model)
    response = client.post("/api/v1/predict", files=photo(), data={"crop_type": "Tomato"})
    body = response.json()
    assert body["predicted_disease"] == "Late Blight"
    assert abs(body["confidence"] - 0.75) < 1e-6


def test_predict_crops_the_middle_square_like_training(client, monkeypatch):
    model = FakeModel(Tomato___healthy=1.0)
    monkeypatch.setattr(routes.prediction_service, "model", model)
    client.post("/api/v1/predict", files=photo(), data={"crop_type": "Tomato"})
    assert model.seen.shape == (1, 224, 224, 3)
    inside = model.seen[0, 2:-2, 2:-2]  # edges blend slightly when resized
    assert inside[..., 0].min() > 0.99
    assert inside[..., 1].max() < 0.01


def test_predict_rejects_a_crop_the_model_does_not_know(client, monkeypatch):
    monkeypatch.setattr(routes.prediction_service, "model", FakeModel(Tomato___healthy=1.0))
    response = client.post("/api/v1/predict", files=photo(), data={"crop_type": "Rice"})
    assert response.status_code == 422


def test_predict_rejects_a_file_that_is_not_a_photo(client, monkeypatch):
    monkeypatch.setattr(routes.prediction_service, "model", FakeModel(Tomato___healthy=1.0))
    files = {"image": ("leaf.png", b"not a photo", "image/png")}
    response = client.post("/api/v1/predict", files=files, data={"crop_type": "Tomato"})
    assert response.status_code == 400


def test_a_submission_is_counted_once_even_when_sent_again(client):
    assert client.post("/api/v1/dataset/submit", json=submission()).status_code == 200
    again = submission(farmer_confirmed_label="Early Blight", is_validated=True)
    assert client.post("/api/v1/dataset/submit", json=again).status_code == 200

    stats = client.get("/api/v1/dataset/stats").json()
    assert stats["total_submissions"] == 1
    assert stats["validated_submissions"] == 1
    assert stats["gps_tagged_count"] == 1


def test_treatments_name_their_source(client):
    treatments = client.get("/api/v1/treatments/Late Blight").json()
    assert treatments and all(t["source_citation"] for t in treatments)


def test_unknown_disease_has_no_treatments(client):
    assert client.get("/api/v1/treatments/Unknown").status_code == 404
