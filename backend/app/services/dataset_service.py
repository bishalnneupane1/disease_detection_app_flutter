"""Dataset service for managing research data submissions."""
from typing import Dict, Any
from datetime import datetime
import json
import os
from sqlalchemy.orm import Session

from app.models.schemas import DatasetSubmission
from app.database.database import get_db, Submission


class DatasetService:
    """Service for managing the Nepal Agricultural Disease Dataset (NADD)."""
    
    def __init__(self):
        self.data_dir = os.path.join(
            os.path.dirname(__file__),
            '..', '..', '..', 'research_data'
        )
        os.makedirs(self.data_dir, exist_ok=True)
    
    async def save_submission(self, submission: DatasetSubmission) -> Dict[str, Any]:
        """Save a research data submission."""
        try:
            # Get database session  
            db = next(get_db())
            
            # Create database entry
            db_submission = Submission(
                id=submission.id,
                image_path=submission.image_path,
                predicted_disease=submission.predicted_disease,
                confidence=submission.confidence,
                crop_type=submission.crop_type,
                timestamp=datetime.fromisoformat(submission.timestamp),
                latitude=submission.latitude,
                longitude=submission.longitude,
                farmer_confirmed_label=submission.farmer_confirmed_label,
                is_validated=submission.is_validated,
                environmental_metadata=json.dumps(submission.environmental_metadata) if submission.environmental_metadata else None
            )
            
            # The app sends a scan again when its label is corrected
            db.merge(db_submission)
            db.commit()
            
            return {"id": submission.id, "status": "saved"}
            
        except Exception as e:
            # Fallback to JSON file storage
            return await self._save_to_json(submission)
    
    async def _save_to_json(self, submission: DatasetSubmission) -> Dict[str, Any]:
        """Fallback: Save submission to JSON file."""
        submissions_file = os.path.join(self.data_dir, 'submissions.json')
        
        # Load existing submissions
        submissions = []
        if os.path.exists(submissions_file):
            with open(submissions_file, 'r') as f:
                submissions = json.load(f)
        
        # Add new submission
        submissions.append(submission.model_dump())
        
        # Save back
        with open(submissions_file, 'w') as f:
            json.dump(submissions, f, indent=2, default=str)
        
        return {"id": submission.id, "status": "saved_to_json"}
    
    async def get_statistics(self) -> Dict[str, Any]:
        """Get statistics about the research dataset."""
        try:
            db = next(get_db())
            
            total = db.query(Submission).count()
            validated = db.query(Submission).filter(Submission.is_validated == True).count()
            gps_tagged = db.query(Submission).filter(Submission.latitude.isnot(None)).count()
            
            # Disease distribution
            from sqlalchemy import func
            disease_dist = dict(
                db.query(
                    Submission.predicted_disease,
                    func.count(Submission.id)
                ).group_by(Submission.predicted_disease).all()
            )
            
            # Crop distribution
            crop_dist = dict(
                db.query(
                    Submission.crop_type,
                    func.count(Submission.id)
                ).group_by(Submission.crop_type).all()
            )
            
            return {
                "total_submissions": total,
                "validated_submissions": validated,
                "gps_tagged_count": gps_tagged,
                "disease_distribution": disease_dist,
                "crop_distribution": crop_dist,
                "dataset_name": "Nepal Agricultural Disease Dataset (NADD)"
            }
            
        except Exception:
            # Fallback to JSON stats
            return await self._get_json_statistics()
    
    async def _get_json_statistics(self) -> Dict[str, Any]:
        """Get statistics from JSON file storage."""
        submissions_file = os.path.join(self.data_dir, 'submissions.json')
        
        if not os.path.exists(submissions_file):
            return {
                "total_submissions": 0,
                "validated_submissions": 0,
                "gps_tagged_count": 0,
                "disease_distribution": {},
                "crop_distribution": {},
                "dataset_name": "Nepal Agricultural Disease Dataset (NADD)"
            }
        
        with open(submissions_file, 'r') as f:
            submissions = json.load(f)
        
        disease_dist = {}
        crop_dist = {}
        validated = 0
        gps_tagged = 0
        
        for sub in submissions:
            disease = sub.get('predicted_disease', 'Unknown')
            crop = sub.get('crop_type', 'Unknown')
            
            disease_dist[disease] = disease_dist.get(disease, 0) + 1
            crop_dist[crop] = crop_dist.get(crop, 0) + 1
            
            if sub.get('is_validated'):
                validated += 1
            if sub.get('latitude'):
                gps_tagged += 1
        
        return {
            "total_submissions": len(submissions),
            "validated_submissions": validated,
            "gps_tagged_count": gps_tagged,
            "disease_distribution": disease_dist,
            "crop_distribution": crop_dist,
            "dataset_name": "Nepal Agricultural Disease Dataset (NADD)"
        }
