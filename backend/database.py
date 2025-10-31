# backend/database.py - CORRECTED VERSION
import os
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.ext.declarative import declarative_base

# Use absolute path to avoid directory confusion
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
DB_PATH = os.path.join(BASE_DIR, "college_management.db")
DATABASE_URL = f"sqlite:///{DB_PATH}"

print(f"🔗 Database path: {DB_PATH}")  # Debug print

engine = create_engine(DATABASE_URL)
SessionLocal = sessionmaker(autoflush=False, bind=engine)
Base = declarative_base()
