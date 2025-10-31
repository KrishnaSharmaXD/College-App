from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from typing import List, Optional
from datetime import datetime
from core.dependencies import get_db, get_current_user
from schemas import ProjectPostData, ProjectPostCreate, ProjectInterestData, ProjectInterestCreate
import models

router = APIRouter()

@router.get("", response_model=List[ProjectPostData])
def get_project_posts(
    skip: int = 0,
    limit: int = 20,
    technology: Optional[str] = None,
    duration: Optional[str] = None,
    experience_level: Optional[str] = None,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get all project posts with filtering"""
    query = db.query(models.ProjectPost).filter(
        models.ProjectPost.is_active == True,
        models.ProjectPost.expires_at > datetime.utcnow(),
    )

    if technology:
        query = query.filter(models.ProjectPost.technologies.contains([technology]))
    if duration:
        query = query.filter(models.ProjectPost.duration == duration)
    if experience_level:
        query = query.filter(models.ProjectPost.experience_level == experience_level)

    projects = query.order_by(models.ProjectPost.created_at.desc()).offset(skip).limit(limit).all()

    result = []
    for project in projects:
        creator = db.query(models.User).filter(models.User.id == project.created_by).first()
        interest_count = db.query(models.ProjectInterest).filter(
            models.ProjectInterest.project_id == project.id
        ).count()

        project_data = ProjectPostData(
            **project.__dict__,
            creator_name=creator.full_name if creator else "Unknown",
            creator_course=creator.course if creator else "Unknown",
            interest_count=interest_count
        )
        result.append(project_data)

    return result

@router.post("", response_model=ProjectPostData)
def create_project_post(
    project: ProjectPostCreate,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Create new project post"""
    existing_post = db.query(models.ProjectPost).filter(
        models.ProjectPost.created_by == current_user.id,
        models.ProjectPost.is_active == True,
        models.ProjectPost.expires_at > datetime.utcnow()
    ).first()

    if existing_post:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="You already have an active project post. Delete it first to create a new one."
        )

    if not project.technologies or not project.looking_for:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Technologies and looking_for fields cannot be empty"
        )

    new_project = models.ProjectPost(
        title=project.title,
        description=project.description,
        technologies=project.technologies,
        looking_for=project.looking_for,
        duration=project.duration,
        experience_level=project.experience_level,
        created_by=current_user.id
    )

    db.add(new_project)
    db.commit()
    db.refresh(new_project)

    return ProjectPostData(
        **new_project.__dict__,
        creator_name=current_user.full_name,
        creator_course=current_user.course,
        interest_count=0
    )

@router.get("/my-post", response_model=Optional[ProjectPostData])
def get_my_project_post(
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get user's active project post"""
    project = db.query(models.ProjectPost).filter(
        models.ProjectPost.created_by == current_user.id,
        models.ProjectPost.is_active == True,
        models.ProjectPost.expires_at > datetime.utcnow()
    ).first()

    if not project:
        return None

    interest_count = db.query(models.ProjectInterest).filter(
        models.ProjectInterest.project_id == project.id
    ).count()

    return ProjectPostData(
        **project.__dict__,
        creator_name=current_user.full_name,
        creator_course=current_user.course,
        interest_count=interest_count
    )

@router.get("/my-post/interests", response_model=List[ProjectInterestData])
def get_my_project_interests(
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get interests on user's project post"""
    project = db.query(models.ProjectPost).filter(
        models.ProjectPost.created_by == current_user.id,
        models.ProjectPost.is_active == True,
        models.ProjectPost.expires_at > datetime.utcnow()
    ).first()

    if not project:
        return []

    interests = db.query(models.ProjectInterest).filter(
        models.ProjectInterest.project_id == project.id
    ).order_by(models.ProjectInterest.created_at.desc()).all()

    result = []
    for interest in interests:
        user = db.query(models.User).filter(models.User.id == interest.user_id).first()
        if user:
            interest_data = ProjectInterestData(
                **interest.__dict__,
                user_name=user.full_name,
                user_email=user.email,
                user_course=user.course
            )
            result.append(interest_data)

    return result

@router.post("/{project_id}/interest", response_model=ProjectInterestData)
def show_interest_in_project(
    project_id: int,
    interest: ProjectInterestCreate,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Show interest in a project"""
    project = db.query(models.ProjectPost).filter(
        models.ProjectPost.id == project_id,
        models.ProjectPost.is_active == True,
        models.ProjectPost.expires_at > datetime.utcnow()
    ).first()

    if not project:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Project not found or no longer active"
        )

    if project.created_by == current_user.id:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="You cannot show interest in your own project"
        )

    existing_interest = db.query(models.ProjectInterest).filter(
        models.ProjectInterest.project_id == project_id,
        models.ProjectInterest.user_id == current_user.id
    ).first()

    if existing_interest:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="You have already shown interest in this project"
        )

    new_interest = models.ProjectInterest(
        project_id=project_id,
        user_id=current_user.id,
        message=interest.message
    )

    db.add(new_interest)
    db.commit()
    db.refresh(new_interest)

    return ProjectInterestData(
        **new_interest.__dict__,
        user_name=current_user.full_name,
        user_email=current_user.email,
        user_course=current_user.course
    )

@router.delete("/{project_id}")
def delete_project_post(
    project_id: int,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Delete project post"""
    project = db.query(models.ProjectPost).filter(
        models.ProjectPost.id == project_id
    ).first()

    if not project:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Project with ID {project_id} not found"
        )

    if project.created_by != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You don't have permission to delete this project"
        )

    try:
        db.query(models.ProjectInterest).filter(
            models.ProjectInterest.project_id == project_id
        ).delete()

        db.delete(project)
        db.commit()
        return {"message": "Project post deleted successfully"}

    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Database error: {str(e)}"
        )
