# ML Training for Crop Disease Detection

This directory contains the machine learning pipeline for training crop disease detection models.

## Setup

1. Install dependencies:
```bash
pip install -r requirements.txt
```

2. Download the PlantVillage dataset:
   - Download from: https://www.kaggle.com/datasets/emmarex/plantdisease
   - Extract to: `./datasets/PlantVillage/`
   - The folder structure should be:
   ```
   datasets/PlantVillage/
   ├── Apple___Apple_scab/
   ├── Apple___Black_rot/
   ├── ...
   └── Tomato___healthy/
   ```

## Training

Run the training script:
```bash
python scripts/train_model.py
```

This will:
1. Load and preprocess the PlantVillage dataset
2. Train a MobileNetV2-based model with transfer learning
3. Fine-tune the top layers
4. Save the model in both Keras (.h5) and TFLite (.tflite) formats

## Model Architecture

- **Base Model**: MobileNetV2 (pretrained on ImageNet)
- **Input Size**: 224x224 RGB
- **Output**: 38 disease classes (softmax)
- **Training**: Transfer learning + fine-tuning

## Outputs

After training, the following files will be generated in `../backend/trained_models/`:
- `crop_disease_model.h5` - Keras model for backend
- `crop_disease_model.tflite` - TFLite model for mobile app
- `disease_labels.txt` - Class labels mapping
- `training_history.png` - Training/validation curves

## Dataset Information

**PlantVillage Dataset**:
- 54,305 images of healthy and diseased plant leaves
- 38 classes covering 14 crop species
- 14 diseases categorized by crop type

## Extending to Nepal Crops

To add local Nepal crops:
1. Collect leaf images of Rice, Maize, etc.
2. Create new class folders in `datasets/`
3. Re-train the model with the expanded dataset
4. This builds the Nepal Agricultural Disease Dataset (NADD)
