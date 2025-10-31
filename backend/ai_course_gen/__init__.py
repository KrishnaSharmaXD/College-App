# backend/ai_course_gen/__init__.py
"""
AI Course Generator Module

This module handles AI-powered course curriculum generation
with structured output and progress tracking.
"""

from .course_generator import CourseGeneratorAI, get_course_generator
from .curriculum_models import Topic, Unit, Curriculum

__all__ = [
    "CourseGeneratorAI",
    "get_course_generator", 
    "Topic",
    "Unit",
    "Curriculum"
]
