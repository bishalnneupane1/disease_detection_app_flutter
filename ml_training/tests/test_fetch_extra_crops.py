import zipfile

from fetch_extra_crops import sort_wheat_photos


def test_wheat_photos_are_sorted_by_the_class_in_their_name(tmp_path):
    archive = tmp_path / "wheat.zip"
    with zipfile.ZipFile(archive, "w") as photos:
        for name in ("BrownRust12.png", "Healthy0.png", "sub/Mildew7.jpeg", "../evil.txt"):
            photos.writestr(name, b"x")

    sort_wheat_photos(archive, tmp_path / "wheat")

    found = sorted(p.relative_to(tmp_path / "wheat").as_posix()
                   for p in (tmp_path / "wheat").rglob("*") if p.is_file())
    assert found == ["BrownRust/BrownRust12.png", "Healthy/Healthy0.png", "Mildew/Mildew7.jpeg"]
