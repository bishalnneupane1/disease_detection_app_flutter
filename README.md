# Crop Disease Detection

A research prototype that names crop diseases from leaf photos, aimed at farmers in Nepal. It has three parts: a Flutter app that diagnoses on the phone without internet, a FastAPI backend, and the training scripts for the image classifier.

> **Check every result with a local agricultural office before you spray.** The app can name the wrong disease. Most crops are still on trial, and the app says so on the result screen.

## What works today

Tested on an Android 16 emulator with a release build. iOS has not been tested.

| Feature | Status |
|---------|--------|
| Take or upload a leaf photo | Upload tested. The camera has not been tested on a real phone |
| Disease diagnosis | Works offline for 12 crops. See the accuracy table below |
| Crop auto-detect | Works, but choosing the crop yourself is more accurate |
| Diagnosis history and statistics | Work offline, stored on the phone |
| Disease library | 62 entries across 14 crops, searchable. Covers every disease the model can name |
| Treatment recommendations | Specific advice for 17 diseases, including the main rice, wheat and banana diseases. General advice for the rest |
| Weather and disease risk | Needs internet. Shows the last saved forecast when offline |
| Disease heatmap | Maps your own GPS-tagged scans. The map needs internet |
| Spoken results | Nepali, falling back to a Hindi or English voice. Offline, the voice must be installed on the phone |
| Confirm or correct a diagnosis | Saved on the phone. Uploaded only if the app is built with a backend address |
| Share a result | Sends the result and photo through any app on the phone, with a caution. The location is not shared |

## How accurate it is

The model knows 59 classes. When it is not confident enough, the app answers "Not sure". The table counts photos the model never saw in training, with the crop chosen by the user. "Right" is the share of given answers that were correct.

| Crop | Test photos | Gives an answer | Right | Where the test photos come from |
|------|-------------|-----------------|-------|---------------------------------|
| Grape | 20 | 100% | 95% | PlantDoc, many sources |
| Apple | 29 | 69% | 95% | PlantDoc |
| Pepper | 17 | 71% | 92% | PlantDoc |
| Tomato | 69 | 57% | 72% | PlantDoc |
| Maize | 26 | 88% | 65% | PlantDoc |
| Potato | 16 | 94% | 53% | PlantDoc |
| Banana | 333 | 89% | 94% | Same collections as the training photos |
| Wheat | 149 | 74% | 92% | Same collection as the training photos |
| Rice | 1,563 | 59% | 91% | Same collection as the training photos |
| Rice | 583 | 75% | 57% | Another collection, Bangladesh |
| Rice | 655 | 66% | 50% | A third collection, Bangladesh |

Rice shows why the source matters: the score falls from 91% to about half on photos taken by other people. Wheat and banana have no such test yet, so expect them to do worse on a real farm than the table says. Peach, cherry and strawberry have no field photos of diseased leaves to test with. Apple, grape and pepper have few test photos.

The app shows an "on trial" warning for every crop except apple, grape and pepper.

## Project structure

```
detection_android_app/
├── mobile_app/          # Flutter app
│   ├── assets/          # Treatment data, fonts and the trained model
│   ├── lib/             # Screens, services, models and state
│   └── test/
├── backend/             # FastAPI service
│   ├── app/             # Routes, services and database
│   └── tests/
└── ml_training/         # Data preparation, training and tests
```

## Getting started

### Mobile app

You need Flutter 3.38.4 or newer (the version the lock file requires). On Windows, turn on Developer Mode first, because Flutter plugins need symlink support.

```bash
cd mobile_app
flutter pub get
flutter run
```

The app runs without the backend. To let users upload confirmed diagnoses, pass the address of your server:

```bash
flutter run --dart-define=API_BASE_URL=https://your-server.example/api/v1
```

### Backend

Use Python 3.9, 3.10 or 3.11. The pinned TensorFlow 2.15.0 has no packages for newer versions.

```bash
cd backend
python -m venv .venv
source .venv/bin/activate      # Windows: .venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

Interactive API docs are at http://localhost:8000/docs.

The backend loads `crop_disease_model.h5` and `disease_labels.txt` from `backend/trained_models/`. They are not in the repository; the training script writes them there. Without them, `/predict` answers with status 503.

Submissions are stored in SQLite by default. Set the `DATABASE_URL` environment variable to use another database.

| Method | Path | Purpose |
|--------|------|---------|
| GET | `/api/v1/health` | Health check |
| POST | `/api/v1/predict` | Predict a disease from an image and crop type |
| GET | `/api/v1/treatments/{disease_name}` | Treatments for a disease |
| GET | `/api/v1/diseases` | List diseases |
| GET | `/api/v1/crops` | List crops |
| POST | `/api/v1/dataset/submit` | Submit a diagnosis record |
| GET | `/api/v1/dataset/stats` | Submission statistics |

### Model training

The model is a MobileNetV2 trained on free public photos. [ml_training/README.md](ml_training/README.md) lists the datasets with their licenses and explains how to download them, prepare them and train.

### Tests

```bash
cd mobile_app && flutter test
cd backend && pip install -r requirements-dev.txt && python -m pytest
cd ml_training && python -m pytest
```

## Technology

- App: Flutter, Provider, sqflite, tflite_flutter, flutter_map, flutter_tts
- Backend: FastAPI, SQLAlchemy, SQLite
- Training: TensorFlow, MobileNetV2, with export to TFLite

## Treatment sources

Each treatment names a source, such as FAO, USDA, IRRI, CIMMYT, AVRDC, Cornell University Extension, ProMusa and IITA, or Nepal's Ministry of Agriculture and Livestock Development (MoALD). The entries do not link to specific documents yet, so check any dosage with a local agricultural office before using it.

## Planned work

- Improve rice, potato and maize, which are the weakest crops
- Test wheat and banana on photos from other farms
- Collect a Nepal Agricultural Disease Dataset (NADD) of geotagged, farmer-verified images. No field data has been collected yet.
- Compare CNN architectures for plant disease detection

## Developed by

Bishal Nneupane, a precision agriculture researcher from Pokhara, Nepal, and BSc Agriculture graduate working in remote sensing, GIS and agricultural data science.

- Website: https://www.bishalnneupane.com.np/
- GitHub: https://github.com/bishalnneupane1
- LinkedIn: https://www.linkedin.com/in/bishalnneupane/
- ORCID: https://orcid.org/0009-0004-0394-3570

## License

The code is under the MIT License. The training photos belong to their authors and keep their own licenses (CC BY 4.0, and CC BY-SA 3.0 for PlantVillage). They are credited in [ml_training/README.md](ml_training/README.md).
