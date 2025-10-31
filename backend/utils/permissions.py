from fastapi import HTTPException, status
from sqlalchemy.orm import Session
import models

def check_classroom_access(
    classroom_id: int, 
    user_id: int, 
    db: Session, 
    required_role: str = None
) -> bool:
    """Check if user has access to classroom with optional role requirement"""
    membership = db.query(models.ClassroomMember).filter(
        models.ClassroomMember.classroom_id == classroom_id,
        models.ClassroomMember.user_id == user_id
    ).first()
    
    if not membership:
        return False
    
    if required_role and membership.role != required_role:
        return False
    
    return True

def check_subject_access(
    subject_id: int, 
    user_id: int, 
    db: Session
) -> bool:
    """Check if user has access to subject"""
    subject = db.query(models.Subject).filter(models.Subject.id == subject_id).first()
    if not subject:
        return False
    
    return check_classroom_access(subject.classroom_id, user_id, db)

def check_content_ownership(
    content_id: int, 
    user_id: int, 
    db: Session
) -> bool:
    """Check if user owns the content"""
    content = db.query(models.Content).filter(
        models.Content.id == content_id,
        models.Content.created_by == user_id
    ).first()
    
    return content is not None

def check_project_ownership(
    project_id: int, 
    user_id: int, 
    db: Session
) -> bool:
    """Check if user owns the project"""
    project = db.query(models.ProjectPost).filter(
        models.ProjectPost.id == project_id,
        models.ProjectPost.created_by == user_id
    ).first()
    
    return project is not None

def check_event_ownership(
    event_id: int, 
    user_id: int, 
    db: Session
) -> bool:
    """Check if user owns the event"""
    event = db.query(models.Event).filter(
        models.Event.id == event_id,
        models.Event.organized_by == user_id
    ).first()
    
    return event is not None
