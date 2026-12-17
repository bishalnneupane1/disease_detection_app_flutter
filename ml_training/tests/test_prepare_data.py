import itertools
import json
import random

from PIL import Image

from prepare_data import (
    add_crop, add_extra_crops, add_test_only, center_square, is_copy, leaf_group, photo_hash, prepare,
    split_by_group,
)


def _photo(path, size=(60, 40), color=(40, 160, 40)):
    path.parent.mkdir(parents=True, exist_ok=True)
    Image.new("RGB", size, color).save(path, "JPEG")


def test_leaf_group_uses_the_entry_for_the_images_own_class():
    leaf_map = {"rs_hl 1": ["Tomato___healthy:::9", "Potato___healthy:::4"]}
    group = leaf_group("uuid___RS_HL 1.JPG", "Potato___healthy", leaf_map)
    assert group == "Potato___healthy:::4"


def test_leaf_group_falls_back_to_the_image_itself():
    group = leaf_group("uuid___RS_HL 1.JPG", "Potato___healthy", {})
    assert group == "Potato___healthy:::rs_hl 1"


def test_photos_of_one_leaf_never_land_in_both_splits():
    items = [(f"photo{i}", f"leaf{i // 4}") for i in range(200)]
    train, val = split_by_group(items, val_fraction=0.2, seed=1)
    groups = dict(items)
    assert {groups[p] for p in train}.isdisjoint({groups[p] for p in val})
    assert len(train) + len(val) == 200
    assert 20 <= len(val) <= 60


def test_center_square_keeps_the_middle_of_the_photo():
    photo = Image.new("RGB", (300, 100), (0, 0, 0))
    photo.paste((255, 0, 0), (100, 0, 200, 100))
    result = center_square(photo, 50)
    assert result.size == (50, 50)
    assert result.getpixel((2, 25)) == (255, 0, 0)
    assert result.getpixel((47, 25)) == (255, 0, 0)


def test_prepare_keeps_field_test_photos_out_of_training(tmp_path):
    lab = tmp_path / "lab"
    for i in range(20):
        _photo(lab / "Apple___healthy" / f"id{i}___A {i}.JPG")
    field = tmp_path / "field"
    for i in range(10):
        _photo(field / "train" / "Apple leaf" / f"t{i}.jpg")
    _photo(field / "test" / "Apple leaf" / "held_out.jpg", color=(250, 0, 0))
    leaf_map = tmp_path / "leaf-map.json"
    leaf_map.write_text(json.dumps({}))

    out = tmp_path / "out"
    prepare(lab, leaf_map, field, out, max_train=100, max_val=100)

    assert len(list((out / "field_test" / "Apple___healthy").iterdir())) == 1
    for split in ("train_lab", "train_field", "val_lab", "val_field"):
        photos = list((out / split / "Apple___healthy").iterdir())
        assert photos
        for photo in photos:
            red, green, _ = Image.open(photo).getpixel((128, 128))
            assert green > red, f"the red test photo leaked into {split}"


def test_extra_crops_are_split_into_train_val_and_their_own_test_folder(tmp_path):
    for i in range(40):
        _noise(tmp_path / "src" / "yellow rust" / f"{i}.jpg", seed=i)
    out = tmp_path / "out"
    add_crop(tmp_path / "src", {"yellow rust": "Wheat___Yellow_rust"}, out,
             test_split="field_test_wheat", max_train=20, max_val=3)

    def count(split):
        return len(list((out / split / "Wheat___Yellow_rust").glob("*.jpg")))

    assert (count("train_lab"), count("val_lab"), count("field_test_wheat")) == (20, 3, 6)


def test_a_separate_source_can_be_used_only_for_testing(tmp_path):
    for i in range(4):
        _photo(tmp_path / "bd" / "Tungro" / f"{i}.jpg")
    out = tmp_path / "out"
    add_test_only(tmp_path / "bd", {"Tungro": "Rice___Tungro"}, out, "field_test_rice")
    assert len(list((out / "field_test_rice" / "Rice___Tungro").iterdir())) == 4
    assert not (out / "train_lab").exists()


def _noise(path, seed, quality=95):
    path.parent.mkdir(parents=True, exist_ok=True)
    grid = Image.new("L", (12, 12))
    grid.putdata([random.Random(seed * 1000 + i).randrange(256) for i in range(144)])
    grid.resize((240, 240), Image.BICUBIC).convert("RGB").save(path, "JPEG", quality=quality)


def test_test_photos_that_are_copies_of_training_photos_are_dropped(tmp_path):
    _noise(tmp_path / "train" / "a.jpg", seed=1)
    _noise(tmp_path / "bd" / "Blast" / "copy_of_a.jpg", seed=1, quality=60)
    _noise(tmp_path / "bd" / "Blast" / "new.jpg", seed=2)
    out = tmp_path / "out"
    counts = add_test_only(tmp_path / "bd", {"Blast": "Rice___Blast"}, out,
                           "field_test_rice", known=[tmp_path / "train"])
    assert counts == {"field_test_rice": 1}


def test_copies_inside_one_dataset_stay_on_one_side_of_the_split(tmp_path):
    for i in range(20):
        _noise(tmp_path / "src" / "rust" / f"{i}.jpg", seed=i)
        _noise(tmp_path / "src" / "rust" / f"{i}_copy.jpg", seed=i, quality=60)
    out = tmp_path / "out"
    add_crop(tmp_path / "src", {"rust": "Wheat___Yellow_rust"}, out,
             test_split="field_test_wheat", max_train=100, max_val=100)
    hashes = {split: {photo_hash(p) for p in (out / split).rglob("*.jpg")}
              for split in ("train_lab", "val_lab", "field_test_wheat")}
    for a, b in itertools.combinations(hashes.values(), 2):
        assert a and b
        assert all(not is_copy(x, b) for x in a)


def test_extra_datasets_are_mixed_in_and_missing_ones_are_skipped(tmp_path, capsys):
    extra = tmp_path / "extra"
    for i in range(20):
        _noise(extra / "wheat" / "Septoria" / f"{i}.jpg", seed=i)
        _noise(extra / "rice_india" / "Blast" / f"{i}.jpg", seed=100 + i)
    _noise(extra / "rice_bd" / "leaf_blast" / "copy.jpg", seed=100, quality=60)
    _noise(extra / "rice_bd" / "leaf_blast" / "new.jpg", seed=500)
    out = tmp_path / "out"

    add_extra_crops(extra, out, max_train=100, max_val=100)

    def count(split, name):
        return len(list((out / split / name).glob("*.jpg")))

    assert count("field_test_wheat", "Wheat___Septoria") == 3
    assert count("train_lab", "Wheat___Septoria") == 14
    assert count("train_lab", "Rice___Blast") + count("val_lab", "Rice___Blast") == 20
    assert count("field_test_rice_bangladesh", "Rice___Blast") == 1
    assert "paddy" in capsys.readouterr().out


def test_turned_and_mirrored_copies_are_dropped_too(tmp_path):
    _noise(tmp_path / "train" / "a.jpg", seed=1)
    original = Image.open(tmp_path / "train" / "a.jpg")
    folder = tmp_path / "bd" / "Blast"
    folder.mkdir(parents=True)
    original.rotate(90).save(folder / "turned.jpg")
    original.transpose(Image.FLIP_LEFT_RIGHT).save(folder / "mirrored.jpg")
    counts = add_test_only(tmp_path / "bd", {"Blast": "Rice___Blast"}, tmp_path / "out",
                           "field_test_rice", known=[tmp_path / "train"])
    assert counts == {"field_test_rice": 0}
