# Crop Disease Detection

A research prototype for detecting crop diseases from leaf photos, aimed at farmers in Nepal. It has three parts: a Flutter app, a FastAPI backend, and a training script for a MobileNetV2 image classifier.

> **Do not use this app to diagnose crops or choose treatments.** No trained model is included. The disease name and confidence score on the result screen are placeholders and do not come from your photo. The treatments shown are for that placeholder disease.

## What works today

| Feature | Status |
|---------|--------|
| Take or upload a leaf photo | Works |
| Disease diagnosis | Placeholder results only |
| Crop auto-detect | Switch is in the app, but no detection runs |
| Diagnosis history | Works, stored on the device in SQLite |
| Disease library | 39 entries across 11 crops, searchable |
| Treatment recommendations | Specific advice for 7 diseases, general advice for the rest |
| Weather and disease risk | 7-day forecast from Open-Meteo, with a rule-based risk score |
| Disease heatmap | Maps your own GPS-tagged scans, which carry placeholder results |
| Spoken results | Nepali, falling back to a Hindi or English voice |
| Confirm or correct a diagnosis | Saved on the device only, not uploaded |
| Share a result | Not implemented |

### Known gaps

- The app does not call the backend yet. The API client exists but no screen uses it.
- The app does not run a TFLite model yet, so there is no on-device diagnosis.
- The main Android manifest does not request location or internet access. Scans are not GPS-tagged on Android, and weather and map tiles will not load in a release build.
- The iOS project has no camera, photo library or location usage descriptions, which iOS requires.
- The only Flutter test is the default template. It does not compile against this app.

## Project structure

```
detection_android_app/
├── mobile_app/          # Flutter app
│   ├── assets/data/     # Bundled treatment data
│   └── lib/             # Screens, services, models and state
├── backend/             # FastAPI service
│   └── app/             # Routes, services and database
└── ml_training/         # MobileNetV2 training script
```

## Getting started

### Mobile app

You need Flutter 3.38.4 or newer (the version the lock file requires). On Windows, turn on Developer Mode first, because Flutter plugins need symlink support.

```bash
cd mobile_app
flutter pub get
flutter run
```

The app runs without the backend.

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

The backend loads a model from `backend/trained_models/crop_disease_model.h5`. If that file is missing, `/predict` returns random placeholder results.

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

The script expects the 38-class PlantVillage dataset in `ml_training/datasets/PlantVillage/`, with one folder per class. See [ml_training/README.md](ml_training/README.md) for the folder layout.

```bash
cd ml_training
pip install -r requirements.txt
python scripts/train_model.py
```

No completed training run or accuracy figure has been published for this project.

## Technology

- App: Flutter, Provider, sqflite, flutter_map, flutter_tts
- Backend: FastAPI, SQLAlchemy, SQLite
- Training: TensorFlow, MobileNetV2, with export to TFLite

## Treatment sources

Each treatment names a source, such as FAO, USDA, IRRI, CIMMYT, AVRDC, Cornell University Extension or Nepal's Ministry of Agriculture and Livestock Development (MoALD). The entries do not link to specific documents yet, so check any dosage with a local agricultural office before using it.

## Planned work

- Train a model and connect it to the app
- Run diagnosis on the device without internet access
- Collect a Nepal Agricultural Disease Dataset (NADD) of geotagged, farmer-verified images. No field data has been collected yet.
- Compare CNN architectures for plant disease detection

## Developed by

Bishal Nneupane, a precision agriculture researcher from Pokhara, Nepal, and BSc Agriculture graduate working in remote sensing, GIS and agricultural data science.

- Website: https://www.bishalnneupane.com.np/
- GitHub: https://github.com/bishalnneupane1
- LinkedIn: https://www.linkedin.com/in/bishalnneupane/
- ORCID: https://orcid.org/0009-0004-0394-3570

## License

MIT License. Free to use for research and education.
