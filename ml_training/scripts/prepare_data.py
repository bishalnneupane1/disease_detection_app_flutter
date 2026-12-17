"""Build the training folders from PlantVillage (lab) and PlantDoc (field) photos.

Rice, wheat and banana photos from `datasets/extra` are added when present.

PlantVillage has several photos of each leaf, so photos are split by leaf.
Splitting by photo would put the same leaf in training and validation and
make accuracy look better than it is.
"""

import argparse
import hashlib
import json
import random
from collections import defaultdict
from pathlib import Path
from typing import Iterable, Optional

from PIL import Image, ImageOps

PHOTO_SIZE = 256
PHOTO_SUFFIXES = {".jpg", ".jpeg", ".png"}
COPY_DISTANCE = 24  # of 256 bits; re-saved copies of a photo differ by less

# PlantDoc folder -> PlantVillage class
FIELD_CLASSES = {
    "Apple Scab Leaf": "Apple___Apple_scab",
    "Apple leaf": "Apple___healthy",
    "Apple rust leaf": "Apple___Cedar_apple_rust",
    "Bell_pepper leaf": "Pepper,_bell___healthy",
    "Bell_pepper leaf spot": "Pepper,_bell___Bacterial_spot",
    "Blueberry leaf": "Blueberry___healthy",
    "Cherry leaf": "Cherry_(including_sour)___healthy",
    "Corn Gray leaf spot": "Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot",
    "Corn leaf blight": "Corn_(maize)___Northern_Leaf_Blight",
    "Corn rust leaf": "Corn_(maize)___Common_rust_",
    "Peach leaf": "Peach___healthy",
    "Potato leaf early blight": "Potato___Early_blight",
    "Potato leaf late blight": "Potato___Late_blight",
    "Raspberry leaf": "Raspberry___healthy",
    "Soyabean leaf": "Soybean___healthy",
    "Squash Powdery mildew leaf": "Squash___Powdery_mildew",
    "Strawberry leaf": "Strawberry___healthy",
    "Tomato Early blight leaf": "Tomato___Early_blight",
    "Tomato Septoria leaf spot": "Tomato___Septoria_leaf_spot",
    "Tomato leaf": "Tomato___healthy",
    "Tomato leaf bacterial spot": "Tomato___Bacterial_spot",
    "Tomato leaf late blight": "Tomato___Late_blight",
    "Tomato leaf mosaic virus": "Tomato___Tomato_mosaic_virus",
    "Tomato leaf yellow virus": "Tomato___Tomato_Yellow_Leaf_Curl_Virus",
    "Tomato mold leaf": "Tomato___Leaf_Mold",
    "Tomato two spotted spider mites leaf": "Tomato___Spider_mites Two-spotted_spider_mite",
    "grape leaf": "Grape___healthy",
    "grape leaf black rot": "Grape___Black_rot",
}

# Folder in datasets/extra -> photo folder -> class.
# TESTED_SOURCES keep 15% of their photos for a test of their own. TRAIN_ONLY_SOURCES
# add variety: their photos are too alike for a held-out test to be fair.
TESTED_SOURCES = {
    "paddy": ("field_test_rice_india", "data/origin/train_images", {
        "bacterial_leaf_blight": "Rice___Bacterial_leaf_blight",
        "bacterial_leaf_streak": "Rice___Bacterial_leaf_streak",
        "bacterial_panicle_blight": "Rice___Bacterial_panicle_blight",
        "blast": "Rice___Blast",
        "brown_spot": "Rice___Brown_spot",
        "dead_heart": "Rice___Dead_heart",
        "downy_mildew": "Rice___Downy_mildew",
        "hispa": "Rice___Hispa",
        "normal": "Rice___healthy",
        "tungro": "Rice___Tungro",
    }),
    "wheat": ("field_test_wheat", ".", {
        "BrownRust": "Wheat___Brown_rust",
        "Healthy": "Wheat___healthy",
        "Mildew": "Wheat___Powdery_mildew",
        "Septoria": "Wheat___Septoria",
        "YellowRust": "Wheat___Yellow_rust",
    }),
    "banana": ("field_test_banana", ".", {
        "cordana": "Banana___Cordana",
        "healthy": "Banana___healthy",
        "pestalotiopsis": "Banana___Pestalotiopsis",
        "sigatoka": "Banana___Sigatoka",
    }),
    "banana_eth": ("field_test_banana", ".", {
        "healthy": "Banana___healthy",
        "segatoka": "Banana___Sigatoka",
        "xamthomonas": "Banana___Xanthomonas_wilt",
    }),
}
TRAIN_ONLY_SOURCES = {
    "rice_india": {
        "Bacterialblight": "Rice___Bacterial_leaf_blight",
        "Blast": "Rice___Blast",
        "Brownspot": "Rice___Brown_spot",
        "Tungro": "Rice___Tungro",
    },
    "rice_close": {
        "Healthy": "Rice___healthy",
        "Leaf Scald": "Rice___Leaf_scald",
        "Rice Blast": "Rice___Blast",
        "Rice Tungro": "Rice___Tungro",
    },
}
# Photos by other people in another country. They are never trained on.
TEST_ONLY_SOURCES = {
    "rice_bd": ("field_test_rice_bangladesh", {
        "bacterial_leaf_blight": "Rice___Bacterial_leaf_blight",
        "brown_spot": "Rice___Brown_spot",
        "healthy": "Rice___healthy",
        "leaf_blast": "Rice___Blast",
        "leaf_scald": "Rice___Leaf_scald",
    }),
    "rice_dhan": ("field_test_rice_dhan", {
        "Brown Spot": "Rice___Brown_spot",
        "Browon Spot": "Rice___Brown_spot",
        "Leaf Scaled": "Rice___Leaf_scald",
        "Rice Blast": "Rice___Blast",
        "Rice Tungro": "Rice___Tungro",
        "Rice Turgro": "Rice___Tungro",
    }),
}


def leaf_group(file_name: str, class_name: str, leaf_map: dict) -> str:
    """Return an id shared by all photos of the same leaf."""
    key = Path(file_name).stem.split("___")[-1].strip().lower()
    for group in leaf_map.get(key, []):
        if group.startswith(class_name + ":::"):
            return group
    return f"{class_name}:::{key}"


def split_by_group(items, val_fraction: float, seed: int):
    """Split (photo, group) pairs so that no group is in both splits."""
    groups = defaultdict(list)
    for photo, group in items:
        groups[group].append(photo)
    names = sorted(groups)
    random.Random(seed).shuffle(names)

    target = round(len(items) * val_fraction)
    train, val = [], []
    for name in names:
        (val if len(val) < target else train).extend(groups[name])
    return train, val


def center_square(photo: Image.Image, size: int) -> Image.Image:
    """Crop the middle square and resize it. The app does the same."""
    return ImageOps.fit(photo, (size, size), Image.BILINEAR)


def photo_hash(path: Path) -> int:
    """Fingerprint a photo so that resized or re-saved copies can be found."""
    return _fingerprint(_gray_square(path))


def photo_hashes_all_ways(path: Path) -> list:
    """Fingerprints of the photo turned and mirrored in all eight ways."""
    photo = _gray_square(path)
    return [
        _fingerprint(side.rotate(angle))
        for side in (photo, ImageOps.mirror(photo)) for angle in (0, 90, 180, 270)
    ]


def _gray_square(path: Path) -> Image.Image:
    with Image.open(path) as image:
        return center_square(ImageOps.exif_transpose(image).convert("L"), PHOTO_SIZE)


def _fingerprint(photo: Image.Image) -> int:
    pixels = list(photo.resize((17, 16), Image.BILINEAR).getdata())
    bits = 0
    for row in range(16):
        for column in range(16):
            at = row * 17 + column
            bits = bits << 1 | (pixels[at + 1] > pixels[at])
    return bits


def is_copy(fingerprint: int, others) -> bool:
    return any(bin(fingerprint ^ other).count("1") <= COPY_DISTANCE for other in others)


def group_copies(photos) -> list:
    """Return (photo, group) pairs where copies of one photo share a group."""
    groups = []  # fingerprints seen in each group
    items = []
    for photo in photos:
        fingerprint = photo_hash(photo)
        for number, members in enumerate(groups):
            if is_copy(fingerprint, members):
                members.append(fingerprint)
                break
        else:
            number = len(groups)
            groups.append([fingerprint])
        items.append((photo, number))
    return items


def _photos(folder: Path):
    return sorted(p for p in folder.iterdir() if p.suffix.lower() in PHOTO_SUFFIXES)


def _photos_below(folder: Path):
    return sorted(p for p in Path(folder).rglob("*") if p.suffix.lower() in PHOTO_SUFFIXES)


def _write(photos, folder: Path) -> int:
    folder.mkdir(parents=True, exist_ok=True)
    written = 0
    for source in photos:
        name = hashlib.sha1(str(source).encode()).hexdigest()[:16] + ".jpg"
        try:
            with Image.open(source) as image:
                photo = ImageOps.exif_transpose(image).convert("RGB")
            center_square(photo, PHOTO_SIZE).save(folder / name, "JPEG", quality=92)
            written += 1
        except OSError as error:
            print(f"Skipped unreadable photo {source}: {error}")
    return written


def prepare(lab: Path, leaf_map_path: Path, field: Path, out: Path,
            max_train: int, max_val: int, seed: int = 7) -> dict:
    """Write train, validation and field test folders. Returns photo counts."""
    leaf_map = json.loads(Path(leaf_map_path).read_text())
    counts = defaultdict(int)

    for folder in sorted(p for p in Path(lab).iterdir() if p.is_dir()):
        items = [(p, leaf_group(p.name, folder.name, leaf_map)) for p in _photos(folder)]
        train, val = split_by_group(items, val_fraction=0.15, seed=seed)
        random.Random(seed).shuffle(train)
        random.Random(seed).shuffle(val)
        counts["train_lab"] += _write(train[:max_train], out / "train_lab" / folder.name)
        counts["val_lab"] += _write(val[:max_val], out / "val_lab" / folder.name)

    for folder_name, class_name in FIELD_CLASSES.items():
        source = Path(field) / "train" / folder_name
        if source.is_dir():
            items = [(p, p.name) for p in _photos(source)]
            train, val = split_by_group(items, val_fraction=0.15, seed=seed)
            counts["train_field"] += _write(train, out / "train_field" / class_name)
            counts["val_field"] += _write(val, out / "val_field" / class_name)
        source = Path(field) / "test" / folder_name
        if source.is_dir():
            counts["field_test"] += _write(_photos(source), out / "field_test" / class_name)
    return dict(counts)


def add_crop(source: Path, classes: dict, out: Path, test_split: Optional[str],
             max_train: int, max_val: int, seed: int = 7) -> dict:
    """Split one extra dataset into training, validation and its own test folder.

    Without a `test_split` no photos are held out for testing.
    """
    held_out = 0.15 if test_split else 0
    counts = defaultdict(int)
    for folder_name, class_name in classes.items():
        items = group_copies(_photos(Path(source) / folder_name))
        rest, test = split_by_group(items, val_fraction=held_out, seed=seed)
        groups = dict(items)
        train, val = split_by_group(
            [(photo, groups[photo]) for photo in rest], val_fraction=0.15 / (1 - held_out), seed=seed
        )
        counts["train_lab"] += _write(train[:max_train], out / "train_lab" / class_name)
        counts["val_lab"] += _write(val[:max_val], out / "val_lab" / class_name)
        if test_split:
            counts[test_split] += _write(test, out / test_split / class_name)
    return dict(counts)


def add_test_only(source: Path, classes: dict, out: Path, test_split: str,
                  known: Iterable[Path] = ()) -> dict:
    """Use a dataset from another place only to score the model.

    Public datasets copy photos from each other. Photos that are also in the
    `known` folders are left out, because the model may have trained on them.
    """
    seen = [photo_hash(p) for folder in known for p in _photos_below(folder)]
    written = 0
    for folder_name, class_name in classes.items():
        photos = [p for p in _photos(Path(source) / folder_name)
                  if not any(is_copy(h, seen) for h in photo_hashes_all_ways(p))]
        written += _write(photos, out / test_split / class_name)
    return {test_split: written}


def add_extra_crops(extra: Path, out: Path, max_train: int, max_val: int) -> dict:
    """Add every dataset found in `extra`. Returns photo counts."""
    counts = defaultdict(int)

    def add(new):
        for split, number in new.items():
            counts[split] += number

    def present(name, folder):
        if not folder.is_dir():
            print(f"Skipped {name}: {folder} not found")
        return folder.is_dir()

    def found(folder, classes):
        return {name: target for name, target in classes.items() if (folder / name).is_dir()}

    trained_on = []
    for name, (test_split, below, classes) in TESTED_SOURCES.items():
        folder = Path(extra) / name / below
        if present(name, folder):
            add(add_crop(folder, found(folder, classes), out, test_split, max_train, max_val))
            trained_on.append(folder)
    for name, classes in TRAIN_ONLY_SOURCES.items():
        folder = Path(extra) / name
        if present(name, folder):
            add(add_crop(folder, found(folder, classes), out, None, max_train, max_val))
            trained_on.append(folder)
    for name, (test_split, classes) in TEST_ONLY_SOURCES.items():
        folder = Path(extra) / name
        if present(name, folder):
            add(add_test_only(folder, found(folder, classes), out, test_split, trained_on))
    return dict(counts)


def main():
    data = Path(__file__).resolve().parents[1] / "datasets"
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--lab", type=Path, default=data / "source" / "raw" / "color")
    parser.add_argument("--leaf-map", type=Path, default=data / "source" / "leaf-map.json")
    parser.add_argument("--field", type=Path, default=data / "PlantDoc-Dataset-master")
    parser.add_argument("--extra", type=Path, default=data / "extra")
    parser.add_argument("--max-extra-train", type=int, default=300,
                        help="photos per class from each extra dataset")
    parser.add_argument("--out", type=Path, default=data / "prepared")
    parser.add_argument("--max-train", type=int, default=600, help="lab photos per class")
    parser.add_argument("--max-val", type=int, default=60, help="lab photos per class")
    args = parser.parse_args()
    if args.out.exists():
        parser.error(f"{args.out} already exists. Delete it to prepare the data again.")
    print(prepare(args.lab, args.leaf_map, args.field, args.out, args.max_train, args.max_val))
    print(add_extra_crops(args.extra, args.out, args.max_extra_train, args.max_val))


if __name__ == "__main__":
    main()
