# Crop Disease Detection System

A research-oriented mobile AI system for detecting crop diseases from leaf images with scientifically grounded treatment recommendations.

## 🌿 Overview

A research prototype for crop disease detection in Nepal. It has a Flutter app, a FastAPI backend and a training script for a MobileNetV2 image classifier.

### Current Status

No trained model is included in this repository. The diagnosis screen shows placeholder results: the disease name and confidence score do not come from the photo. Do not use them to diagnose crops or choose treatments.

The training script is in `ml_training/`. The backend looks for a trained model at `backend/trained_models/crop_disease_model.h5` and returns random placeholder results if the file is missing. The app does not run a TFLite model yet.

### Key Features

- **Disease Detection (in progress)**: training script for a MobileNetV2 model on the PlantVillage dataset
- **Treatment Recommendations**: Scientifically validated treatments with citations from FAO, USDA, IRRI
- **Research Dataset Building (planned)**: designed to help build a Nepal Agricultural Disease Dataset (NADD); no field data has been collected yet
- **Offline Support (planned)**: TFLite model for on-device inference
- **GPS Tagging**: Geolocated disease data for research

## 📁 Project Structure

```
detection_android_app/
├── mobile_app/          # Flutter mobile application
├── backend/             # FastAPI Python backend
├── ml_training/         # ML training pipeline
└── research_data/       # NADD dataset exports (no data yet)
```

## 🚀 Quick Start

### Mobile App (Flutter)

```bash
cd mobile_app
flutter pub get
flutter run
```

### Backend (Python)

```bash
cd backend
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

API Documentation: http://localhost:8000/docs

### ML Training

```bash
cd ml_training
pip install -r requirements.txt
# Download PlantVillage dataset first
python scripts/train_model.py
```

## 📱 App Screens

| Screen | Description |
|--------|-------------|
| Home Dashboard | Quick stats and feature access |
| Scan Leaf | Camera/gallery image capture |
| Diagnosis Result | Disease prediction with treatments |
| Disease History | Past diagnoses timeline |
| Disease Library | Encyclopedia of diseases |
| Research Contribution | Validate data for the planned NADD |

## 🔬 Planned Research Output

None of this exists yet. The project aims to produce:

1. **Nepal Agricultural Disease Dataset (NADD)**
   - Geotagged crop disease images
   - Farmer-verified labels
   - Environmental metadata

2. **Research Paper Topics**
   - Mobile-based crop disease detection for smallholder farmers
   - Building agricultural datasets through citizen science
   - CNN architecture comparison for plant disease detection

## 🛠️ Technology Stack

- **Mobile**: Flutter (Dart)
- **Backend**: FastAPI (Python)
- **ML**: TensorFlow, MobileNetV2
- **Database**: SQLite / PostgreSQL
- **Model**: TFLite for mobile deployment

## 📚 Scientific Sources

Treatment recommendations cite:
- FAO Plant Protection Guidelines
- USDA Extension Services
- Nepal MoALD Guidelines
- IRRI Rice Knowledge Bank
- CIMMYT Maize Disease Guide
- AVRDC Vegetable Research

## 📄 License

MIT License - Feel free to use for research and educational purposes.

---

Built for agricultural research in Nepal 🇳🇵
