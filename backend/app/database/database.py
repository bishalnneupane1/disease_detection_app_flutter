"""Database configuration and models."""
from sqlalchemy import create_engine, Column, String, Float, Boolean, DateTime, Text
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker
import os

# Database URL
DATABASE_URL = os.getenv("DATABASE_URL", "sqlite:///./research_data/nadd.db")

# Create engine
engine = create_engine(
    DATABASE_URL,
    connect_args={"check_same_thread": False} if "sqlite" in DATABASE_URL else {}
)

# Session factory
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

# Base class for models
Base = declarative_base()


class Submission(Base):
    """Database model for research data submissions."""
    __tablename__ = "submissions"
    
    id = Column(String, primary_key=True, index=True)
    image_path = Column(String, nullable=False)
    predicted_disease = Column(String, nullable=False, index=True)
    confidence = Column(Float, nullable=False)
    crop_type = Column(String, nullable=False, index=True)
    timestamp = Column(DateTime, nullable=False)
    latitude = Column(Float, nullable=True)
    longitude = Column(Float, nullable=True)
    farmer_confirmed_label = Column(String, nullable=True)
    is_validated = Column(Boolean, default=False, index=True)
    environmental_metadata = Column(Text, nullable=True)


def init_db():
    """Initialize database tables."""
    # Ensure directory exists
    db_dir = os.path.dirname(DATABASE_URL.replace("sqlite:///", ""))
    if db_dir:
        os.makedirs(db_dir, exist_ok=True)
    
    Base.metadata.create_all(bind=engine)


def get_db():
    """Get database session."""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
