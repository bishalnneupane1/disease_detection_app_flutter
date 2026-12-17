"""Disease prediction service using TensorFlow/TFLite model."""
import numpy as np
from PIL import Image, ImageOps
import io
import os
from pathlib import Path
from typing import Any, Dict, List
import logging

logger = logging.getLogger(__name__)

# Crop names used by the app -> class prefix, where they differ
CROP_PREFIXES = {
    "Cherry": "Cherry_(including_sour)",
    "Citrus": "Orange",
    "Corn": "Corn_(maize)",
    "Maize": "Corn_(maize)",
    "Pepper": "Pepper,_bell",
}


class ModelUnavailableError(Exception):
    """No trained model is installed."""


class UnknownCropError(ValueError):
    """The model was not trained on this crop."""


class InvalidPhotoError(ValueError):
    """The uploaded file could not be read as a photo."""


class PredictionService:
    """Service for disease prediction using ML model."""
    
    def __init__(self, model_dir=None):
        folder = Path(model_dir or Path(__file__).resolve().parents[2] / 'trained_models')
        self.model = None
        self.classes: List[str] = []
        self.model_path = str(folder / 'crop_disease_model.h5')
        # Written by the training script, in the order of the model's scores
        self.labels_path = folder / 'disease_labels.txt'
        self.input_size = (224, 224)
        self._load_model()
    
    def _load_model(self):
        """Load the trained TensorFlow model."""
        try:
            if self.labels_path.exists():
                self.classes = self.labels_path.read_text(encoding='utf-8').splitlines()
            if self.classes and os.path.exists(self.model_path):
                import tensorflow as tf
                self.model = tf.keras.models.load_model(self.model_path)
                logger.info("Model loaded successfully")
            else:
                logger.warning(f"Model not found at {self.model_path}. Predictions are unavailable.")
                self.model = None
        except Exception as e:
            logger.error(f"Error loading model: {e}")
            self.model = None
    
    def _preprocess_image(self, image_data: bytes) -> np.ndarray:
        """Preprocess image for model input."""
        try:
            image = Image.open(io.BytesIO(image_data))
            image = ImageOps.exif_transpose(image).convert('RGB')
        except (OSError, Image.DecompressionBombError) as error:
            raise InvalidPhotoError("This file could not be read as a photo") from error
        
        # Crop the middle square, as in training and in the app
        image = ImageOps.fit(image, self.input_size, Image.BILINEAR)
        
        # Convert to array and normalize
        img_array = np.array(image) / 255.0
        
        # Add batch dimension
        img_array = np.expand_dims(img_array, axis=0)
        
        return img_array
    
    def _format_disease_name(self, raw_name: str) -> str:
        """Format disease name for display."""
        # Remove crop prefix and clean up
        parts = raw_name.split("___")
        if len(parts) > 1:
            disease = parts[1].replace("_", " ").strip()
            return disease.title()
        return raw_name.replace("_", " ").title()
    
    def _class_indices(self, crop_type: str) -> List[int]:
        """Indices of the classes that belong to a crop."""
        prefix = CROP_PREFIXES.get(crop_type, crop_type)
        indices = [
            i for i, name in enumerate(self.classes)
            if name.split("___")[0] == prefix
        ]
        if not indices:
            raise UnknownCropError(f"The model does not know the crop '{crop_type}'")
        return indices
    
    async def predict(self, image_data: bytes, crop_type: str) -> Dict[str, Any]:
        """
        Predict disease from image data.
        
        Args:
            image_data: Raw image bytes
            crop_type: Type of crop
            
        Returns:
            Dictionary with prediction results
        """
        if self.model is None:
            raise ModelUnavailableError("No trained model is installed on this server")
        
        indices = self._class_indices(crop_type)
        scores = self.model.predict(self._preprocess_image(image_data), verbose=0)[0]
        
        # Share of the score within the chosen crop
        total = max(float(sum(scores[i] for i in indices)), 1e-9)
        ranked = sorted(indices, key=lambda i: scores[i], reverse=True)[:5]
        top_predictions = [
            {
                "disease": self._format_disease_name(self.classes[i]),
                "confidence": float(scores[i]) / total,
            }
            for i in ranked
        ]
        return {**top_predictions[0], "top_predictions": top_predictions}
