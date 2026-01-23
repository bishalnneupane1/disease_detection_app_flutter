"""Pydantic schemas for API request/response models."""
from pydantic import BaseModel, Field
from typing import List, Optional
from datetime import datetime


class PredictionResponse(BaseModel):
    """Response model for disease prediction."""
    id: str
    predicted_disease: str
    confidence: float = Field(ge=0, le=1)
    crop_type: str
    timestamp: str
    top_predictions: List[dict] = []


class TreatmentResponse(BaseModel):
    """Response model for treatment recommendations."""
    id: str
    disease_id: str
    name: str
    type: str  # organic, chemical, cultural
    description: str
    dosage: Optional[str] = None
    application_method: Optional[str] = None
    frequency: Optional[str] = None
    precautions: List[str] = []
    source_citation: str


class DiseaseResponse(BaseModel):
    """Response model for disease information."""
    id: str
    name: str
    crop: str
    description: str
    symptoms: List[str]
    causes: List[str]
    severity: float = Field(ge=0, le=1)


class DatasetSubmission(BaseModel):
    """Request model for dataset submissions."""
    id: str
    image_path: str
    predicted_disease: str
    confidence: float
    crop_type: str
    timestamp: str
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    farmer_confirmed_label: Optional[str] = None
    is_validated: bool = False
    environmental_metadata: Optional[dict] = None


class DatasetSubmissionResponse(BaseModel):
    """Response model for dataset submission."""
    success: bool
    submission_id: str
    message: str


class DatasetStats(BaseModel):
    """Statistics about the research dataset."""
    total_submissions: int
    validated_submissions: int
    disease_distribution: dict
    crop_distribution: dict
    gps_tagged_count: int
