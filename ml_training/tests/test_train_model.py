import json

import numpy as np
import pytest
from PIL import Image

tf = pytest.importorskip("tensorflow")

from train_model import build_model, copy_base_weights, train


@pytest.fixture
def tiny_dataset(tmp_path):
    rng = np.random.default_rng(0)
    for split in ("train_lab", "train_field", "val_lab", "val_field", "field_test"):
        for name, color in (("Apple___healthy", 1), ("Potato___Late_blight", 0)):
            folder = tmp_path / "data" / split / name
            folder.mkdir(parents=True)
            for i in range(4):
                pixels = rng.integers(0, 60, (64, 64, 3), dtype=np.uint8)
                pixels[..., color] += 180
                Image.fromarray(pixels).save(folder / f"{i}.jpg")
    return tmp_path / "data"


def test_new_model_starts_with_a_frozen_base():
    model = build_model(2, image_size=96, weights=None)
    base = model.get_layer("mobilenetv2")
    assert not base.trainable_weights


def test_training_writes_model_labels_and_metrics_to_a_new_folder(tiny_dataset, tmp_path):
    out = tmp_path / "not" / "created" / "yet"
    train(tiny_dataset, out, epochs=1, fine_tune_epochs=1, batch_size=4,
          image_size=96, weights=None)

    assert (out / "crop_disease_model.h5").exists()
    labels = (out / "disease_labels.txt").read_text().splitlines()
    assert labels == ["Apple___healthy", "Potato___Late_blight"]
    metrics = json.loads((out / "metrics.json").read_text())
    assert {"lab_accuracy", "field_accuracy", "field_accuracy_crop_known"} <= set(metrics)

    lite = tf.lite.Interpreter(model_path=str(out / "crop_disease_model.tflite"))
    lite.allocate_tensors()
    image = np.full((1, 96, 96, 3), 0.5, dtype=np.float32)
    lite.set_tensor(lite.get_input_details()[0]["index"], image)
    lite.invoke()
    lite_scores = lite.get_tensor(lite.get_output_details()[0]["index"])
    keras_scores = tf.keras.models.load_model(out / "crop_disease_model.h5").predict(image, verbose=0)
    np.testing.assert_allclose(lite_scores, keras_scores, atol=0.02)


def test_an_earlier_run_can_start_a_model_with_more_classes(tmp_path):
    old = build_model(2, image_size=96, weights=None)
    old.save_weights(str(tmp_path / "old.weights.h5"))
    new = build_model(3, image_size=96, weights=None)

    copy_base_weights(tmp_path / "old.weights.h5", new)

    for before, after in zip(old.get_layer("mobilenetv2").get_weights(),
                             new.get_layer("mobilenetv2").get_weights()):
        np.testing.assert_array_equal(before, after)


def test_scores_each_extra_field_test_folder(tiny_dataset, tmp_path):
    source = tiny_dataset / "field_test" / "Apple___healthy"
    (tiny_dataset / "field_test_rice" / "Apple___healthy").mkdir(parents=True)
    for photo in source.iterdir():
        target = tiny_dataset / "field_test_rice" / "Apple___healthy" / photo.name
        target.write_bytes(photo.read_bytes())
    metrics = train(tiny_dataset, tmp_path / "out", epochs=1, fine_tune_epochs=1,
                    batch_size=4, image_size=96, weights=None)
    assert metrics["rice"]["photos"] == 4
