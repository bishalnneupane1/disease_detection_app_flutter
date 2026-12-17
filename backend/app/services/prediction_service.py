"""Disease prediction service using TensorFlow/TFLite model."""
import numpy as np
from PIL import Image, ImageOps
import io
import os
from typing import Any, Dict, List
import logging

logger = logging.getLogger(__name__)

# PlantVillage disease classes (38 classes)
DISEASE_CLASSES = [
    "Apple___Apple_scab",
    "Apple___Black_rot",
    "Apple___Cedar_apple_rust",
    "Apple___healthy",
    "Blueberry___healthy",
    "Cherry_(including_sour)___Powdery_mildew",
    "Cherry_(including_sour)___healthy",
    "Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot",
    "Corn_(maize)___Common_rust_",
    "Corn_(maize)___Northern_Leaf_Blight",
    "Corn_(maize)___healthy",
    "Grape___Black_rot",
    "Grape___Esca_(Black_Measles)",
    "Grape___Leaf_blight_(Isariopsis_Leaf_Spot)",
    "Grape___healthy",
    "Orange___Haunglongbing_(Citrus_greening)",
    "Peach___Bacterial_spot",
    "Peach___healthy",
    "Pepper,_bell___Bacterial_spot",
    "Pepper,_bell___healthy",
    "Potato___Early_blight",
    "Potato___Late_blight",
    "Potato___healthy",
    "Raspberry___healthy",
    "Soybean___healthy",
    "Squash___Powdery_mildew",
    "Strawberry___Leaf_scorch",
    "Strawberry___healthy",
    "Tomato___Bacterial_spot",
    "Tomato___Early_blight",
    "Tomato___Late_blight",
    "Tomato___Leaf_Mold",
    "Tomato___Septoria_leaf_spot",
    "Tomato___Spider_mites Two-spotted_spider_mite",
    "Tomato___Target_Spot",
    "Tomato___Tomato_Yellow_Leaf_Curl_Virus",
    "Tomato___Tomato_mosaic_virus",
    "Tomato___healthy",
]


# Crop names used by the app -> PlantVillage class prefix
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
    
    def __init__(self):
        self.model = None
        self.model_path = os.path.join(
            os.path.dirname(__file__), 
            '..', '..', 'trained_models', 'crop_disease_model.h5'
        )
        self.input_size = (224, 224)
        self._load_model()
    
    def _load_model(self):
        """Load the trained TensorFlow model."""
        try:
            if os.path.exists(self.model_path):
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
            i for i, name in enumerate(DISEASE_CLASSES)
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
                "disease": self._format_disease_name(DISEASE_CLASSES[i]),
                "confidence": float(scores[i]) / total,
            }
            for i in ranked
        ]
        return {**top_predictions[0], "top_predictions": top_predictions}
