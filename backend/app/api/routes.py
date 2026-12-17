"""API routes for the Crop Disease Detection service."""
from fastapi import APIRouter, UploadFile, File, Form, HTTPException, Depends
from fastapi.responses import JSONResponse
from typing import List, Optional
import uuid
from datetime import datetime
import os

from app.models.schemas import (
    PredictionResponse,
    TreatmentResponse,
    DiseaseResponse,
    DatasetSubmission,
    DatasetSubmissionResponse,
)
from app.services.prediction_service import (
    InvalidPhotoError,
    ModelUnavailableError,
    PredictionService,
    UnknownCropError,
)
from app.services.treatment_service import TreatmentService
from app.services.dataset_service import DatasetService

router = APIRouter()

# Initialize services
prediction_service = PredictionService()
treatment_service = TreatmentService()
dataset_service = DatasetService()


@router.get("/health")
async def health_check():
    """API health check."""
    return {"status": "healthy", "timestamp": datetime.utcnow().isoformat()}


@router.post("/predict", response_model=PredictionResponse)
async def predict_disease(
    image: UploadFile = File(...),
    crop_type: str = Form(...),
):
    """
    Predict disease from leaf image.
    
    - **image**: Leaf image file (JPEG, PNG)
    - **crop_type**: Type of crop (e.g., Tomato, Potato, Rice)
    
    Returns predicted disease with confidence score.
    """
    # Validate file type
    if not image.content_type or not image.content_type.startswith('image/'):
        raise HTTPException(status_code=400, detail="File must be an image")
    
    try:
        # Read image data
        image_data = await image.read()
        
        # Get prediction
        result = await prediction_service.predict(image_data, crop_type)
        
        return PredictionResponse(
            id=str(uuid.uuid4()),
            predicted_disease=result["disease"],
            confidence=result["confidence"],
            crop_type=crop_type,
            timestamp=datetime.utcnow().isoformat(),
            top_predictions=result.get("top_predictions", []),
        )
    except InvalidPhotoError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except UnknownCropError as e:
        raise HTTPException(status_code=422, detail=str(e))
    except ModelUnavailableError as e:
        raise HTTPException(status_code=503, detail=str(e))


@router.get("/treatments/{disease_name}", response_model=List[TreatmentResponse])
async def get_treatments(disease_name: str):
    """
    Get treatment recommendations for a specific disease.
    
    - **disease_name**: Name of the disease
    
    Returns list of treatment recommendations with scientific citations.
    """
    treatments = treatment_service.get_treatments(disease_name)
    if not treatments:
        raise HTTPException(status_code=404, detail=f"No treatments found for {disease_name}")
    return treatments


@router.get("/diseases", response_model=List[DiseaseResponse])
async def get_all_diseases():
    """Get list of all supported diseases with their information."""
    return treatment_service.get_all_diseases()


@router.get("/crops")
async def get_supported_crops():
    """Get list of supported crop types."""
    return {
        "crops": [
            {"name": "Rice", "icon": "🌾"},
            {"name": "Maize", "icon": "🌽"},
            {"name": "Tomato", "icon": "🍅"},
            {"name": "Potato", "icon": "🥔"},
            {"name": "Apple", "icon": "🍎"},
            {"name": "Grape", "icon": "🍇"},
            {"name": "Corn", "icon": "🌽"},
            {"name": "Pepper", "icon": "🌶️"},
            {"name": "Strawberry", "icon": "🍓"},
        ]
    }


@router.post("/dataset/submit", response_model=DatasetSubmissionResponse)
async def submit_research_data(submission: DatasetSubmission):
    """
    Submit validated diagnosis data for research dataset.
    
    This endpoint accepts farmer-verified diagnoses to build the
    Nepal Agricultural Disease Dataset (NADD).
    """
    try:
        result = await dataset_service.save_submission(submission)
        return DatasetSubmissionResponse(
            success=True,
            submission_id=result["id"],
            message="Thank you for contributing to agricultural research!",
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/dataset/stats")
async def get_dataset_statistics():
    """Get statistics about the research dataset."""
    return await dataset_service.get_statistics()
