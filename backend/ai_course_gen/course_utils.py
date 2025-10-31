# backend/ai_course_gen/course_utils.py
from typing import Dict, List
from .curriculum_models import Curriculum

def calculate_course_stats(curriculum: Curriculum) -> Dict:
    """Calculate statistics about the course"""
    return {
        "total_units": len(curriculum.units),
        "total_topics": sum(len(unit.topics) for unit in curriculum.units),
        "difficulty_distribution": _get_difficulty_distribution(curriculum),
        "estimated_hours": _estimate_course_hours(curriculum)
    }

def _get_difficulty_distribution(curriculum: Curriculum) -> Dict[str, int]:
    """Get distribution of difficulty levels"""
    distribution = {"beginner": 0, "intermediate": 0, "advanced": 0}
    
    for unit in curriculum.units:
        level = unit.difficulty_level.lower()
        if level in distribution:
            distribution[level] += 1
    
    return distribution

def _estimate_course_hours(curriculum: Curriculum) -> int:
    """Rough estimation of course hours based on units and topics"""
    base_hours_per_topic = 2
    return curriculum.get_total_topics() * base_hours_per_topic

def format_curriculum_summary(curriculum: Curriculum) -> str:
    """Generate a formatted summary of the curriculum"""
    stats = calculate_course_stats(curriculum)
    
    summary = f"""
📚 Course: {curriculum.course_title}
📖 Description: {curriculum.description}
⏱️  Duration: {curriculum.total_duration}
📊 Difficulty: {curriculum.difficulty_level}
🎯 Units: {stats['total_units']}
📝 Topics: {stats['total_topics']}
⏳ Estimated Hours: {stats['estimated_hours']}
"""
    
    return summary
