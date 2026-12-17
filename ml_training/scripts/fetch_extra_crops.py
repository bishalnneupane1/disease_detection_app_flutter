"""Download the rice, wheat and banana photos into datasets/extra (about 5 GB).

Needs pyarrow, which does not fit next to TensorFlow 2.15. Use another venv.
The licenses and authors are listed in ml_training/README.md.
"""

import io
import json
import re
import subprocess
import urllib.request
import zipfile
from pathlib import Path, PurePosixPath

HUB = "https://huggingface.co/api/datasets/Project-AgML/{}/parquet/{}/train"
# Folder in datasets/extra -> dataset and configuration on Hugging Face
HUB_DATASETS = {
    "banana": ("BananaLSD_leaf_disease_classification", "raw"),
    "banana_eth": ("banana_leaf_disease_classification", "default"),
    "rice_bd": ("rice_leaf_disease_classification_bd", "default"),
    "rice_close": ("rice_disease_classification_bangladesh", "raw"),
    "rice_dhan": ("Dhan-Shomadhan_rice_leaf_disease_classification", "default"),
    "rice_india": ("rice_leaf_disease_classification_india", "default"),
}
PADDY = "https://github.com/ai-agriculture-circuits-and-systems/paddy_disease_classification.git"
WHEAT = ("https://zenodo.org/api/records/7573133/files/"
         "Long%202023%20Plant%20Path%20999%20photos.zip/content")


def fetch_from_hub(dataset: str, config: str, out: Path) -> None:
    import pyarrow.parquet as parquet

    with urllib.request.urlopen(HUB.format(dataset, config)) as reply:
        parts = json.load(reply)
    for number, url in enumerate(parts):
        with urllib.request.urlopen(url) as reply:
            table = parquet.read_table(io.BytesIO(reply.read()))
        info = json.loads(table.schema.metadata[b"huggingface"])["info"]
        names = info["features"]["label"]["names"]
        for row, record in enumerate(table.to_pylist()):
            folder = out / names[record["label"]]
            folder.mkdir(parents=True, exist_ok=True)
            (folder / f"{number}_{row}.jpg").write_bytes(record["image"]["bytes"])


def sort_wheat_photos(archive: Path, out: Path) -> None:
    """The wheat photos carry their class in the name, like BrownRust1018.png."""
    with zipfile.ZipFile(archive) as photos:
        for entry in photos.namelist():
            name = PurePosixPath(entry).name
            match = re.fullmatch(r"([A-Za-z]+)\d+\.(png|jpe?g)", name, re.IGNORECASE)
            if match:
                folder = out / match.group(1)
                folder.mkdir(parents=True, exist_ok=True)
                (folder / name).write_bytes(photos.read(entry))


def main():
    extra = Path(__file__).resolve().parents[1] / "datasets" / "extra"
    extra.mkdir(parents=True, exist_ok=True)
    for name, (dataset, config) in HUB_DATASETS.items():
        if not (extra / name).exists():
            print(f"Fetching {name}")
            fetch_from_hub(dataset, config, extra / name)
    if not (extra / "paddy").exists():
        print("Fetching paddy")
        subprocess.run(["git", "clone", "-q", "--depth", "1", PADDY, str(extra / "paddy")],
                       check=True)
    if not (extra / "wheat").exists():
        print("Fetching wheat")
        archive = extra / "wheat.zip"
        if not archive.exists():
            urllib.request.urlretrieve(WHEAT, archive)
        sort_wheat_photos(archive, extra / "wheat")


if __name__ == "__main__":
    main()
