from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from typing import List
from core.dependencies import get_db, get_current_user, get_current_teacher_user, check_classroom_permission
from schemas import SubjectData, SubjectCreate
import models

router = APIRouter()

@router.get("/{classroom_id}/subjects", response_model=List[SubjectData])
def get_classroom_subjects(
    classroom_id: int,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get all subjects in a classroom"""
    membership = db.query(models.ClassroomMember).filter(
        models.ClassroomMember.classroom_id == classroom_id,
        models.ClassroomMember.user_id == current_user.id
    ).first()

    if not membership:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You are not a member of this classroom"
        )

    subjects = db.query(models.Subject).filter(
        models.Subject.classroom_id == classroom_id
    ).all()
    return subjects

@router.post("/{classroom_id}/subjects")
def create_subject(
    classroom_id: int,
    subject: SubjectCreate,
    current_user: models.User = Depends(get_current_teacher_user),
    db: Session = Depends(get_db)
):
    # Check permission
    membership = db.query(models.ClassroomMember).filter(
        models.ClassroomMember.classroom_id == classroom_id,
        models.ClassroomMember.user_id == current_user.id,
        models.ClassroomMember.role == "teacher"
    ).first()
    
    if not membership:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You don't have permission to add subjects to this classroom"
        )
    
    new_subject = models.Subject(
        name=subject.name,
        description=subject.description,
        classroom_id=classroom_id,
        teacher_id=subject.teacher_id
    )
    
    db.add(new_subject)
    db.commit()
    db.refresh(new_subject)
    
    return new_subject

@router.delete("/{classroom_id}/subjects/{subject_id}")
def delete_subject(
    classroom_id: int,
    subject_id: int,
    current_user: models.User = Depends(get_current_teacher_user),
    db: Session = Depends(get_db)
):
    """Delete a subject"""
    subject = db.query(models.Subject).filter(
        models.Subject.id == subject_id,
        models.Subject.classroom_id == classroom_id
    ).first()

    if not subject:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Subject not found"
        )

    if subject.teacher_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You can only delete subjects you teach"
        )

    try:
        db.query(models.Content).filter(
            models.Content.subject_id == subject_id
        ).delete()

        db.delete(subject)
        db.commit()
        return {"message": "Subject deleted successfully"}

    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Failed to delete subject: {str(e)}"
        )
