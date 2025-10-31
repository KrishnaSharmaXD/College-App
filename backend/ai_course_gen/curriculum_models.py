# backend/ai_course_gen/curriculum_models.py
from pydantic import BaseModel
from typing import List

class Topic(BaseModel):
    """Individual topic within a unit"""
    title: str
    description: str

class Unit(BaseModel):
    """Course unit containing multiple topics"""
    title: str
    description: str
    difficulty_level: str = "beginner"
    duration: str
    topics: List[Topic]

class Curriculum(BaseModel):
    """Complete course curriculum"""
    course_title: str
    description: str
    total_duration: str
    difficulty_level: str
    units: List[Unit]
    
    def get_total_topics(self) -> int:
        """Get total number of topics across all units"""
        return sum(len(unit.topics) for unit in self.units)
    
    def get_total_units(self) -> int:
        """Get total number of units"""
        return len(self.units)
