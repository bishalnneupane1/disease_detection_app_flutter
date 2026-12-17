# Model training

Trains the crop disease classifier and exports it for the app and the backend.

## Data

| Dataset | Photos | Use | License |
|---------|--------|-----|---------|
| [PlantVillage](https://github.com/spMohanty/PlantVillage-Dataset) | 54,305 single leaves on plain backgrounds, 38 classes | Training and validation | CC BY-SA 3.0 |
| [PlantDoc](https://github.com/pratikkayal/PlantDoc-Dataset) | 2,578 photos taken in real conditions, 28 classes | Training, validation and the final test | CC BY 4.0 |

A model trained only on PlantVillage learns the plain backgrounds and does poorly on real photos. PlantDoc is mixed in for that reason, and its test photos are kept out of training so they can show how the model does in the field.

## Setup

Use Python 3.9, 3.10 or 3.11.

```bash
cd ml_training
python -m venv .venv
source .venv/bin/activate      # Windows: .venv\Scripts\activate
pip install -r requirements.txt
```

Download the photos. The first dataset is about 1 GB and needs Git.

```bash
mkdir datasets
cd datasets
git clone --depth 1 --filter=blob:none --sparse https://github.com/spMohanty/PlantVillage-Dataset.git source
git -C source sparse-checkout set raw/color
```

Then download PlantDoc as a ZIP from GitHub and extract it to `datasets/PlantDoc-Dataset-master/`. Some of its file names contain characters that Windows does not allow. If your unzip tool stops on them, rename those files.

## Train

```bash
python scripts/prepare_data.py
python scripts/train_model.py
```

`prepare_data.py` crops and resizes the photos into `datasets/prepared/`. PlantVillage has several photos of each leaf, so it splits them by leaf. The same leaf is never in both training and validation.

`train_model.py` trains a MobileNetV2 that was pretrained on ImageNet. It first trains a new classifier, then fine-tunes the upper layers. It writes these files to `backend/trained_models/`:

- `crop_disease_model.h5` for the backend
- `crop_disease_model.tflite` for the app
- `disease_labels.txt`, one class per line
- `metrics.json` with the scores

To use a new model in the app, copy the `.tflite` and labels files to `mobile_app/assets/models/`.

## Test

```bash
python -m pytest
```
