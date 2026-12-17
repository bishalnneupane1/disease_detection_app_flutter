# Model training

Trains the crop disease classifier and exports it for the app and the backend.

## Data

| Dataset | Photos | Use | License |
|---------|--------|-----|---------|
| [PlantVillage](https://github.com/spMohanty/PlantVillage-Dataset) | 54,305 single leaves on plain backgrounds, 38 classes | Training and validation | CC BY-SA 3.0 |
| [PlantDoc](https://github.com/pratikkayal/PlantDoc-Dataset) | 2,578 photos taken in real conditions, 28 classes | Training, validation and the final test | CC BY 4.0 |

A model trained only on PlantVillage learns the plain backgrounds and does poorly on real photos. PlantDoc is mixed in for that reason, and its test photos are kept out of training so they can show how the model does in the field.

PlantVillage and PlantDoc have no rice, wheat or banana photos. These sets fill the gap. The first column is the folder name in `datasets/extra/`.

| Folder | Dataset | Photos | Use | License |
|--------|---------|--------|-----|---------|
| `paddy` | [Paddy Doctor](https://ieee-dataport.org/documents/paddy-doctor-visual-image-dataset-automated-paddy-disease-classification-and-benchmarking), from [this copy](https://github.com/ai-agriculture-circuits-and-systems/paddy_disease_classification) | 10,407 rice plants, India | Training, validation, test | CC BY 4.0 |
| `rice_india` | [Rice Leaf Disease India](https://huggingface.co/datasets/Project-AgML/rice_leaf_disease_classification_india) (Sethy et al.) | 5,932 rice leaves | Training, validation | CC BY 4.0 |
| `rice_close` | [Rice Disease Bangladesh](https://huggingface.co/datasets/Project-AgML/rice_disease_classification_bangladesh) | 2,769 rice leaves on white | Training, validation | CC BY 4.0 |
| `rice_bd` | [Rice Leaf Disease BD](https://huggingface.co/datasets/Project-AgML/rice_leaf_disease_classification_bd) | 773 rice leaves, Bangladesh | Test only | CC BY 4.0 |
| `rice_dhan` | [Dhan-Shomadhan](https://huggingface.co/datasets/Project-AgML/Dhan-Shomadhan_rice_leaf_disease_classification) | 1,106 rice leaves, Bangladesh | Test only | CC BY 4.0 |
| `wheat` | [Long et al. 2023](https://zenodo.org/records/7573133), John Innes Centre | 999 wheat plants outdoors | Training, validation, test | CC BY 4.0 |
| `banana` | [BananaLSD](https://huggingface.co/datasets/Project-AgML/BananaLSD_leaf_disease_classification) | 937 banana leaves | Training, validation, test | CC BY 4.0 |
| `banana_eth` | [Banana Leaf Disease](https://huggingface.co/datasets/Project-AgML/banana_leaf_disease_classification) (Hailu, 2021) | 1,288 banana leaves | Training, validation, test | CC BY 4.0 |

Public datasets copy photos from each other. `prepare_data.py` finds copies, including turned and mirrored ones, and leaves them out of the test-only sets.

Wheat and banana have no test set from a separate source, so their scores come from the same sources as the training photos. Expect lower accuracy on farms elsewhere.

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

The rice, wheat and banana photos have their own download script (about 5 GB). It needs `pyarrow`, which conflicts with the NumPy version TensorFlow uses here, so run it from a second environment:

```bash
python -m venv datasets/.fetch-venv
datasets/.fetch-venv/Scripts/pip install pyarrow      # Linux and macOS: bin/pip
datasets/.fetch-venv/Scripts/python scripts/fetch_extra_crops.py
```

`prepare_data.py` skips any of these folders that are missing.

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
