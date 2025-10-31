from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from typing import List, Optional
from core.dependencies import get_db, get_current_user, get_current_teacher_user
from schemas import ContentData, ContentCreate, CircularData, CircularCreate
import models

router = APIRouter()

# CONTENT MANAGEMENT
@router.get("/subjects/{subject_id}/contents", response_model=List[ContentData])
def get_subject_contents(
    subject_id: int,
    content_type: Optional[str] = None,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get all content for a subject"""
    subject = db.query(models.Subject).filter(models.Subject.id == subject_id).first()
    if not subject:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Subject not found"
        )

    membership = db.query(models.ClassroomMember).filter(
        models.ClassroomMember.classroom_id == subject.classroom_id,
        models.ClassroomMember.user_id == current_user.id
    ).first()

    if not membership:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You don't have access to this subject"
        )

    query = db.query(models.Content).filter(models.Content.subject_id == subject_id)
    if content_type:
        query = query.filter(models.Content.content_type == content_type)

    contents = query.order_by(models.Content.created_at.desc()).all()
    return contents

@router.post("/subjects/{subject_id}/contents", response_model=ContentData)
def create_content(
    subject_id: int,
    content: ContentCreate,
    current_user: models.User = Depends(get_current_teacher_user),
    db: Session = Depends(get_db)
):
    """Create new content for subject"""
    subject = db.query(models.Subject).filter(models.Subject.id == subject_id).first()
    if not subject:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Subject not found"
        )

    membership = db.query(models.ClassroomMember).filter(
        models.ClassroomMember.classroom_id == subject.classroom_id,
        models.ClassroomMember.user_id == current_user.id,
        models.ClassroomMember.role == "teacher"
    ).first()

    if not membership and subject.teacher_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You don't have permission to create content for this subject"
        )

    if content.content_type not in ['note', 'assignment', 'announcement']:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Content type must be 'note', 'assignment', or 'announcement'"
        )

    new_content = models.Content(
        title=content.title,
        description=content.description,
        content_type=content.content_type,
        due_date=content.due_date,
        subject_id=subject_id,
        created_by=current_user.id
    )

    db.add(new_content)
    db.commit()
    db.refresh(new_content)
    return new_content

@router.delete("/subjects/{subject_id}/contents/{content_id}")
def delete_content(
    subject_id: int,
    content_id: int,
    current_user: models.User = Depends(get_current_teacher_user),
    db: Session = Depends(get_db)
):
    """Delete content"""
    subject = db.query(models.Subject).filter(models.Subject.id == subject_id).first()
    if not subject:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Subject not found"
        )

    content = db.query(models.Content).filter(
        models.Content.id == content_id,
        models.Content.subject_id == subject_id
    ).first()

    if not content:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Content not found"
        )

    if content.created_by != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You can only delete content you created"
        )

    db.delete(content)
    db.commit()
    return {"message": "Content deleted successfully"}

# CIRCULAR MANAGEMENT
@router.get("/classrooms/{classroom_id}/circulars", response_model=List[CircularData])
def get_classroom_circulars(
    classroom_id: int,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get all circulars for classroom"""
    membership = db.query(models.ClassroomMember).filter(
        models.ClassroomMember.classroom_id == classroom_id,
        models.ClassroomMember.user_id == current_user.id
    ).first()

    if not membership:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You are not a member of this classroom"
        )

    circulars = db.query(models.Circular).filter(
        models.Circular.classroom_id == classroom_id
    ).order_by(models.Circular.created_at.desc()).all()
    return circulars

@router.post("/classrooms/{classroom_id}/circulars", response_model=CircularData)
def create_circular(
    classroom_id: int,
    circular: CircularCreate,
    current_user: models.User = Depends(get_current_teacher_user),
    db: Session = Depends(get_db)
):
    """Create new circular"""
    from core.dependencies import check_classroom_permission
    check_classroom_permission(classroom_id, current_user, db, "teacher")

    new_circular = models.Circular(
        title=circular.title,
        description=circular.description,
        classroom_id=classroom_id,
        created_by=current_user.id
    )

    db.add(new_circular)
    db.commit()
    db.refresh(new_circular)
    return new_circular

@router.delete("/classrooms/{classroom_id}/circulars/{circular_id}")
def delete_circular(
    classroom_id: int,
    circular_id: int,
    current_user: models.User = Depends(get_current_teacher_user),
    db: Session = Depends(get_db)
):
    """Delete circular"""
    from core.dependencies import check_classroom_permission
    check_classroom_permission(classroom_id, current_user, db, "teacher")

    circular = db.query(models.Circular).filter(
        models.Circular.id == circular_id,
        models.Circular.classroom_id == classroom_id
    ).first()

    if not circular:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Circular not found"
        )

    if circular.created_by != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You can only delete circulars you created"
        )

    db.delete(circular)
    db.commit()
    return {"message": "Circular deleted successfully"}
