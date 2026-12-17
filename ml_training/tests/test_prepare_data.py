import json

from PIL import Image

from prepare_data import (
    add_crop, add_test_only, center_square, leaf_group, prepare, split_by_group,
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
        _photo(tmp_path / "src" / "yellow rust" / f"{i}.jpg", color=(i * 5, 0, 0))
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
