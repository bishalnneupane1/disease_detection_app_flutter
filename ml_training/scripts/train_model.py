"""Train the crop disease classifier and export it for the backend and the app.

Run prepare_data.py first. Training uses lab photos (PlantVillage) mixed with
field photos (PlantDoc). The field test photos are used only for the final score.
"""

import argparse
import json
import math
from pathlib import Path

import numpy as np
import tensorflow as tf

IMAGE_SIZE = 224
FIELD_SHARE = 0.35  # share of each training batch that comes from field photos
FIRST_UNFROZEN_LAYER = "block_10_expand"


def build_model(num_classes: int, image_size: int = IMAGE_SIZE, weights="imagenet"):
    """MobileNetV2 with a new classifier. Input pixels are in the range 0 to 1."""
    base = tf.keras.applications.MobileNetV2(
        input_shape=(image_size, image_size, 3),
        include_top=False,
        weights=weights,
        pooling="avg",
    )
    base._name = "mobilenetv2"
    base.trainable = False

    inputs = tf.keras.Input((image_size, image_size, 3))
    x = tf.keras.layers.Rescaling(2.0, offset=-1.0)(inputs)
    x = base(x, training=False)
    x = tf.keras.layers.Dropout(0.3)(x)
    outputs = tf.keras.layers.Dense(num_classes, activation="softmax")(x)
    return tf.keras.Model(inputs, outputs)


def copy_base_weights(weights_path: Path, model):
    """Reuse the base of an earlier run, even one with a different class list."""
    model.load_weights(str(weights_path), by_name=True, skip_mismatch=True)


def unfreeze_top(model):
    """Make the top of the base trainable. Batch norm stays frozen."""
    base = model.get_layer("mobilenetv2")
    base.trainable = True
    reached = False
    for layer in base.layers:
        reached = reached or layer.name == FIRST_UNFROZEN_LAYER
        is_norm = isinstance(layer, tf.keras.layers.BatchNormalization)
        layer.trainable = reached and not is_norm


def list_photos(folder: Path, classes: list):
    paths, labels = [], []
    for index, name in enumerate(classes):
        for path in sorted((folder / name).glob("*.jpg")):
            paths.append(str(path))
            labels.append(index)
    return paths, labels


def _dataset(paths, labels, image_size, num_classes, shuffle=False):
    def load(path, label):
        photo = tf.io.decode_jpeg(tf.io.read_file(path), channels=3)
        photo = tf.image.resize(photo, (image_size, image_size)) / 255.0
        return photo, tf.one_hot(label, num_classes)

    data = tf.data.Dataset.from_tensor_slices((paths, labels))
    if shuffle:
        data = data.shuffle(len(paths)).repeat()
    return data.map(load, num_parallel_calls=tf.data.AUTOTUNE)


def _augmenter():
    return tf.keras.Sequential([
        tf.keras.layers.RandomFlip("horizontal_and_vertical"),
        tf.keras.layers.RandomRotation(0.12),
        tf.keras.layers.RandomZoom((-0.3, 0.15)),
        tf.keras.layers.RandomContrast(0.3),
        tf.keras.layers.RandomBrightness(0.2, value_range=(0.0, 1.0)),
    ])


def _compile(model, learning_rate, steps):
    schedule = tf.keras.optimizers.schedules.CosineDecay(learning_rate, max(steps, 1))
    model.compile(
        optimizer=tf.keras.optimizers.Adam(schedule),
        loss=tf.keras.losses.CategoricalCrossentropy(label_smoothing=0.05),
        metrics=["accuracy"],
    )


def score(model, folder: Path, classes: list, image_size: int, batch_size: int) -> dict:
    """Accuracy over all classes, and when the crop is already known."""
    paths, labels = list_photos(folder, classes)
    if not paths:
        return {"photos": 0}
    data = _dataset(paths, labels, image_size, len(classes)).batch(batch_size)
    scores = model.predict(data, verbose=0)
    labels = np.array(labels)

    crops = np.array([name.split("___")[0] for name in classes])
    same_crop = crops[None, :] == crops[labels][:, None]
    within_crop = np.where(same_crop, scores, 0.0)

    per_class = {
        classes[i]: round(float((within_crop[labels == i].argmax(1) == i).mean()), 3)
        for i in sorted(set(labels.tolist()))
    }
    return {
        "photos": len(paths),
        "accuracy": float((scores.argmax(1) == labels).mean()),
        "accuracy_crop_known": float((within_crop.argmax(1) == labels).mean()),
        "per_class_crop_known": per_class,
    }


def export_tflite(model, path: Path):
    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    converter.optimizations = [tf.lite.Optimize.DEFAULT]
    converter.target_spec.supported_types = [tf.float16]
    path.write_bytes(converter.convert())


def train(data_dir: Path, out_dir: Path, epochs: int, fine_tune_epochs: int,
          batch_size: int = 32, image_size: int = IMAGE_SIZE, weights="imagenet",
          verbose: int = 2, start_from: Path = None) -> dict:
    """Train, save the best weights, export both model formats and the scores."""
    data_dir, out_dir = Path(data_dir), Path(out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    tf.keras.utils.set_random_seed(7)

    classes = sorted(p.name for p in (data_dir / "train_lab").iterdir() if p.is_dir())
    (out_dir / "disease_labels.txt").write_text("\n".join(classes) + "\n")

    lab = list_photos(data_dir / "train_lab", classes)
    field = list_photos(data_dir / "train_field", classes)
    augment = _augmenter()
    training = (
        tf.data.Dataset.sample_from_datasets(
            [_dataset(*lab, image_size, len(classes), shuffle=True),
             _dataset(*field, image_size, len(classes), shuffle=True)],
            weights=[1 - FIELD_SHARE, FIELD_SHARE],
            seed=7,
        )
        .batch(batch_size)
        .map(lambda x, y: (tf.clip_by_value(augment(x, training=True), 0.0, 1.0), y),
             num_parallel_calls=tf.data.AUTOTUNE)
        .prefetch(2)
    )
    steps = math.ceil(len(lab[0]) / (1 - FIELD_SHARE) / batch_size)

    # Repeat the few field photos so both kinds count about equally.
    val_lab = list_photos(data_dir / "val_lab", classes)
    val_field = list_photos(data_dir / "val_field", classes)
    repeats = max(1, round(len(val_lab[0]) / max(1, len(val_field[0]))))
    validation = _dataset(
        val_lab[0] + val_field[0] * repeats, val_lab[1] + val_field[1] * repeats,
        image_size, len(classes),
    ).batch(batch_size).prefetch(2)

    model = build_model(len(classes), image_size, weights)
    if start_from:
        copy_base_weights(start_from, model)
    best = tf.keras.callbacks.ModelCheckpoint(
        str(out_dir / "best.weights.h5"), monitor="val_accuracy",
        save_best_only=True, save_weights_only=True, verbose=verbose,
    )

    _compile(model, 1e-3, steps * epochs)
    model.fit(training, steps_per_epoch=steps, epochs=epochs,
              validation_data=validation, callbacks=[best], verbose=verbose)

    unfreeze_top(model)
    _compile(model, 2e-4, steps * fine_tune_epochs)
    model.fit(training, steps_per_epoch=steps, epochs=fine_tune_epochs,
              validation_data=validation, callbacks=[best], verbose=verbose)

    model.load_weights(str(out_dir / "best.weights.h5"))
    model.save(out_dir / "crop_disease_model.h5", include_optimizer=False)
    export_tflite(model, out_dir / "crop_disease_model.tflite")

    lab_score = score(model, data_dir / "val_lab", classes, image_size, batch_size)
    field_score = score(model, data_dir / "field_test", classes, image_size, batch_size)
    metrics = {
        "lab_accuracy": lab_score.get("accuracy"),
        "field_accuracy": field_score.get("accuracy"),
        "field_accuracy_crop_known": field_score.get("accuracy_crop_known"),
        "lab": lab_score,
        "field": field_score,
    }
    for folder in sorted(data_dir.glob("field_test_*")):
        crop = folder.name.removeprefix("field_test_")
        metrics[crop] = score(model, folder, classes, image_size, batch_size)
    (out_dir / "metrics.json").write_text(json.dumps(metrics, indent=2))
    return metrics


def main():
    root = Path(__file__).resolve().parents[2]
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--data", type=Path, default=root / "ml_training" / "datasets" / "prepared")
    parser.add_argument("--out", type=Path, default=root / "backend" / "trained_models")
    parser.add_argument("--epochs", type=int, default=3)
    parser.add_argument("--fine-tune-epochs", type=int, default=8)
    parser.add_argument("--batch-size", type=int, default=32)
    parser.add_argument("--start-from", type=Path, help="weights of an earlier run")
    args = parser.parse_args()
    if not (args.data / "train_lab").is_dir():
        parser.error(f"No prepared photos in {args.data}. Run prepare_data.py first.")
    metrics = train(args.data, args.out, args.epochs, args.fine_tune_epochs,
                    args.batch_size, start_from=args.start_from)
    print(json.dumps(metrics, indent=2))


if __name__ == "__main__":
    main()
