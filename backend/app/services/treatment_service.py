"""Treatment recommendation service with scientific citations."""
from typing import List, Optional, Dict
from app.models.schemas import TreatmentResponse, DiseaseResponse


class TreatmentService:
    """Service for treatment recommendations with scientific backing."""
    
    def __init__(self):
        self._treatments = self._load_treatments()
        self._diseases = self._load_diseases()
    
    def _load_treatments(self) -> Dict[str, List[dict]]:
        """Load treatment database."""
        return {
            "late blight": [
                {
                    "id": "lb_1",
                    "disease_id": "late_blight",
                    "name": "Copper Fungicide (Bordeaux Mixture)",
                    "type": "chemical",
                    "description": "Apply copper-based fungicide as preventive treatment",
                    "dosage": "1% Bordeaux mixture (1kg CuSO4 + 1kg lime per 100L water)",
                    "application_method": "Foliar spray, ensure complete coverage",
                    "frequency": "Every 7-10 days during wet conditions",
                    "precautions": ["Wear protective equipment", "Avoid spraying during heat"],
                    "source_citation": "FAO Plant Protection Guidelines"
                },
                {
                    "id": "lb_2",
                    "disease_id": "late_blight",
                    "name": "Metalaxyl + Mancozeb",
                    "type": "chemical",
                    "description": "Systemic + contact fungicide combination",
                    "dosage": "2.5g per liter of water",
                    "application_method": "Foliar spray at first sign of disease",
                    "frequency": "7-10 day intervals",
                    "precautions": ["Rotate with other fungicides", "Observe pre-harvest interval"],
                    "source_citation": "USDA Integrated Pest Management"
                },
                {
                    "id": "lb_3",
                    "disease_id": "late_blight",
                    "name": "Resistant Varieties",
                    "type": "cultural",
                    "description": "Plant late blight resistant varieties",
                    "application_method": "Select resistant cultivars from certified sources",
                    "precautions": ["Verify resistance in local conditions"],
                    "source_citation": "Nepal MoALD - Agricultural Extension"
                },
            ],
            "early blight": [
                {
                    "id": "eb_1",
                    "disease_id": "early_blight",
                    "name": "Mancozeb Fungicide",
                    "type": "chemical",
                    "description": "Contact fungicide for early blight control",
                    "dosage": "2.5g per liter of water",
                    "application_method": "Foliar spray at 10-day intervals",
                    "precautions": ["Start before disease appears"],
                    "source_citation": "FAO Integrated Pest Management"
                },
                {
                    "id": "eb_2",
                    "disease_id": "early_blight",
                    "name": "Crop Rotation",
                    "type": "cultural",
                    "description": "Avoid planting solanaceous crops consecutively",
                    "application_method": "Rotate with cereals or legumes for 2-3 years",
                    "source_citation": "Cornell University Extension"
                },
            ],
            "powdery mildew": [
                {
                    "id": "pm_1",
                    "disease_id": "powdery_mildew",
                    "name": "Sulfur Fungicide",
                    "type": "chemical",
                    "description": "Apply sulfur-based fungicide for control",
                    "dosage": "2-3g per liter of water",
                    "application_method": "Foliar spray in early morning or evening",
                    "frequency": "Every 7-14 days",
                    "precautions": ["Do not apply when temperature exceeds 30°C"],
                    "source_citation": "USDA Extension Services"
                },
                {
                    "id": "pm_2",
                    "disease_id": "powdery_mildew",
                    "name": "Neem Oil Solution",
                    "type": "organic",
                    "description": "Organic alternative using neem oil",
                    "dosage": "5ml neem oil per liter + few drops liquid soap",
                    "application_method": "Spray on affected leaves",
                    "frequency": "Weekly application",
                    "source_citation": "Organic Farming Guidelines - FAO"
                },
            ],
            "bacterial spot": [
                {
                    "id": "bs_1",
                    "disease_id": "bacterial_spot",
                    "name": "Copper Hydroxide",
                    "type": "chemical",
                    "description": "Copper-based bactericide",
                    "dosage": "2g per liter of water",
                    "application_method": "Preventive spray before disease onset",
                    "frequency": "7-10 day intervals",
                    "source_citation": "AVRDC Vegetable Research"
                },
            ],
            "rice blast": [
                {
                    "id": "rb_1",
                    "disease_id": "rice_blast",
                    "name": "Tricyclazole Fungicide",
                    "type": "chemical",
                    "description": "Systemic fungicide for rice blast control",
                    "dosage": "0.6g per liter of water",
                    "application_method": "Foliar spray at disease onset",
                    "frequency": "Two applications, 7-10 days apart",
                    "precautions": ["Follow pre-harvest interval"],
                    "source_citation": "IRRI Rice Knowledge Bank"
                },
            ],
            "maize rust": [
                {
                    "id": "mr_1",
                    "disease_id": "maize_rust",
                    "name": "Triazole Fungicide",
                    "type": "chemical",
                    "description": "Apply propiconazole or tebuconazole",
                    "dosage": "1ml per liter of water",
                    "application_method": "Foliar spray when symptoms appear",
                    "source_citation": "CIMMYT Maize Disease Guide"
                },
            ],
            "apple scab": [
                {
                    "id": "as_1",
                    "disease_id": "apple_scab",
                    "name": "Captan Fungicide",
                    "type": "chemical",
                    "description": "Protective fungicide for apple scab",
                    "dosage": "2g per liter of water",
                    "application_method": "Spray during wet periods",
                    "source_citation": "Penn State Extension"
                },
            ],
            "healthy": [
                {
                    "id": "h_1",
                    "disease_id": "healthy",
                    "name": "Preventive Care",
                    "type": "cultural",
                    "description": "Continue regular monitoring and maintenance",
                    "application_method": "Regular inspection, proper watering, balanced nutrition",
                    "source_citation": "General Agricultural Practice"
                },
            ],
        }
    
    def _load_diseases(self) -> List[dict]:
        """Load disease information database."""
        return [
            {
                "id": "late_blight",
                "name": "Late Blight",
                "crop": "Tomato/Potato",
                "description": "A devastating disease caused by Phytophthora infestans",
                "symptoms": ["Dark water-soaked spots", "White fuzzy growth", "Rapid plant death"],
                "causes": ["Cool wet conditions", "Infected seed tubers", "Airborne spores"],
                "severity": 0.95
            },
            {
                "id": "early_blight",
                "name": "Early Blight",
                "crop": "Tomato/Potato",
                "description": "Caused by Alternaria solani fungus",
                "symptoms": ["Dark concentric rings", "Yellow halos", "Lower leaves affected first"],
                "causes": ["Warm humid conditions", "Overwintering in debris"],
                "severity": 0.7
            },
            {
                "id": "powdery_mildew",
                "name": "Powdery Mildew",
                "crop": "Various",
                "description": "Fungal disease appearing as white powdery coating",
                "symptoms": ["White powder on leaves", "Leaf curling", "Stunted growth"],
                "causes": ["High humidity", "Poor air circulation"],
                "severity": 0.5
            },
            {
                "id": "rice_blast",
                "name": "Rice Blast",
                "crop": "Rice",
                "description": "Caused by Magnaporthe oryzae fungus",
                "symptoms": ["Diamond-shaped lesions", "Gray-green centers", "Neck rot"],
                "causes": ["High nitrogen", "Dense planting", "Humid conditions"],
                "severity": 0.85
            },
            {
                "id": "maize_rust",
                "name": "Maize Rust",
                "crop": "Maize",
                "description": "Caused by Puccinia sorghi",
                "symptoms": ["Reddish-brown pustules", "Chlorosis around pustules"],
                "causes": ["Wind-dispersed spores", "Moderate temperatures"],
                "severity": 0.7
            },
        ]
    
    def get_treatments(self, disease_name: str) -> List[TreatmentResponse]:
        """Get treatments for a specific disease."""
        normalized_name = disease_name.lower().strip()
        treatments = self._treatments.get(normalized_name, [])
        
        if not treatments:
            # Try partial match
            for key in self._treatments:
                if key in normalized_name or normalized_name in key:
                    treatments = self._treatments[key]
                    break
        
        return [TreatmentResponse(**t) for t in treatments]
    
    def get_all_diseases(self) -> List[DiseaseResponse]:
        """Get all supported diseases."""
        return [DiseaseResponse(**d) for d in self._diseases]
