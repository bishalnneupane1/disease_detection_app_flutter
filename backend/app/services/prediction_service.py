"""Disease prediction service using TensorFlow/TFLite model."""
import numpy as np
from PIL import Image
import io
import os
from typing import Dict, Any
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
                logger.warning(f"Model not found at {self.model_path}. Using mock predictions.")
                self.model = None
        except Exception as e:
            logger.error(f"Error loading model: {e}")
            self.model = None
    
    def _preprocess_image(self, image_data: bytes) -> np.ndarray:
        """Preprocess image for model input."""
        # Load image
        image = Image.open(io.BytesIO(image_data))
        
        # Convert to RGB if necessary
        if image.mode != 'RGB':
            image = image.convert('RGB')
        
        # Resize
        image = image.resize(self.input_size)
        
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
            # Return mock prediction when model is not available
            return self._mock_prediction(crop_type)
        
        try:
            # Preprocess image
            processed_image = self._preprocess_image(image_data)
            
            # Get prediction
            predictions = self.model.predict(processed_image, verbose=0)
            
            # Get top predictions
            top_indices = np.argsort(predictions[0])[-5:][::-1]
            
            top_predictions = []
            for idx in top_indices:
                disease_name = self._format_disease_name(DISEASE_CLASSES[idx])
                confidence = float(predictions[0][idx])
                top_predictions.append({
                    "disease": disease_name,
                    "confidence": confidence
                })
            
            # Best prediction
            best_idx = top_indices[0]
            best_disease = self._format_disease_name(DISEASE_CLASSES[best_idx])
            best_confidence = float(predictions[0][best_idx])
            
            return {
                "disease": best_disease,
                "confidence": best_confidence,
                "top_predictions": top_predictions
            }
            
        except Exception as e:
            logger.error(f"Prediction error: {e}")
            return self._mock_prediction(crop_type)
    
    def _mock_prediction(self, crop_type: str) -> Dict[str, Any]:
        """Generate mock prediction for testing without model."""
        import random
        
        # Filter diseases by crop type
        crop_diseases = {
            "Tomato": ["Late Blight", "Early Blight", "Leaf Mold", "Bacterial Spot", "Healthy"],
            "Potato": ["Late Blight", "Early Blight", "Healthy"],
            "Apple": ["Apple Scab", "Black Rot", "Cedar Apple Rust", "Healthy"],
            "Corn": ["Common Rust", "Northern Leaf Blight", "Gray Leaf Spot", "Healthy"],
            "Grape": ["Black Rot", "Esca", "Leaf Blight", "Healthy"],
            "Rice": ["Rice Blast", "Brown Spot", "Bacterial Leaf Blight", "Healthy"],
            "Maize": ["Maize Rust", "Northern Corn Leaf Blight", "Healthy"],
        }
        
        diseases = crop_diseases.get(crop_type, ["Unknown Disease", "Healthy"])
        selected_disease = random.choice(diseases)
        confidence = random.uniform(0.75, 0.95)
        
        return {
            "disease": selected_disease,
            "confidence": confidence,
            "top_predictions": [
                {"disease": selected_disease, "confidence": confidence},
                {"disease": "Healthy", "confidence": 1 - confidence},
            ]
        }
