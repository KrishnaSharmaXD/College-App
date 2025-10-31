from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from typing import List
from core.dependencies import get_db, get_current_user, get_current_teacher_user, check_classroom_permission
from schemas import ClassroomData, ClassroomCreate, InviteCodeData, InviteCodeCreate, JoinClassroomRequest
import models
import random
import string

router = APIRouter()

@router.post("")
def create_classroom(
    classroom: ClassroomCreate,
    current_user: models.User = Depends(get_current_teacher_user),
    db: Session = Depends(get_db)
):
    """Create a new classroom and auto-enroll students"""
    new_classroom = models.Classroom(
        name=classroom.name,
        description=classroom.description,
        created_by=current_user.id,
        course_id=classroom.course_id,
        semester=classroom.semester,
        year=classroom.year
    )
    db.add(new_classroom)
    db.commit()
    db.refresh(new_classroom)

    membership = models.ClassroomMember(
        classroom_id=new_classroom.id,
        user_id=current_user.id,
        role="teacher"
    )
    db.add(membership)
    db.commit()

    # Auto-enroll all matching students
    course_obj = db.query(models.Course).filter(models.Course.id == new_classroom.course_id).first()
    matched_students = db.query(models.User).filter(
        models.User.role == "student",
        models.User.course == course_obj.name,
        models.User.year == new_classroom.year,
        models.User.semester == new_classroom.semester
    ).all()
    for student in matched_students:
        already_member = db.query(models.ClassroomMember).filter_by(
            classroom_id=new_classroom.id,
            user_id=student.id
        ).first()
        if not already_member:
            db.add(models.ClassroomMember(
                classroom_id=new_classroom.id,
                user_id=student.id,
                role="student"
            ))
    db.commit()

    return {
        "id": new_classroom.id,
        "name": new_classroom.name,
        "description": new_classroom.description,
        "created_by": new_classroom.created_by,
        "created_at": new_classroom.created_at,
        "updated_at": None,
        "semester": new_classroom.semester,
        "year": new_classroom.year,
        "user_role": "teacher"
    }

@router.get("/courses/")
def get_courses(db: Session = Depends(get_db)):
    return db.query(models.Course).all()


@router.get("")
def get_user_classrooms(
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get user's classrooms WITH ROLES"""
    memberships = db.query(models.ClassroomMember).filter(
        models.ClassroomMember.user_id == current_user.id
    ).all()
    classroom_ids = [m.classroom_id for m in memberships]
    if not classroom_ids:
        return []
    classrooms = db.query(models.Classroom).filter(
        models.Classroom.id.in_(classroom_ids)
    ).all()
    result = []
    for classroom in classrooms:
        membership = next((m for m in memberships if m.classroom_id == classroom.id), None)
        result.append({
            "id": classroom.id,
            "name": classroom.name,
            "description": classroom.description,
            "created_by": classroom.created_by,
            "created_at": classroom.created_at.isoformat(),
            "updated_at": None,
            "semester": classroom.semester,
            "year": classroom.year,
            "user_role": membership.role if membership else None
        })
    return result

@router.get("/{classroom_id}")
def get_classroom_details(
    classroom_id: int,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get classroom details WITH USER'S ROLE"""
    membership = db.query(models.ClassroomMember).filter(
        models.ClassroomMember.classroom_id == classroom_id,
        models.ClassroomMember.user_id == current_user.id
    ).first()
    if not membership:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You are not a member of this classroom"
        )
    classroom = db.query(models.Classroom).filter(
        models.Classroom.id == classroom_id
    ).first()
    if not classroom:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Classroom not found"
        )
    return {
        "id": classroom.id,
        "name": classroom.name,
        "description": classroom.description,
        "created_by": classroom.created_by,
        "created_at": classroom.created_at,
        "updated_at": None,
        "semester": classroom.semester,
        "year": classroom.year,
        "user_role": membership.role
    }

@router.post("/{classroom_id}/invite-codes", response_model=InviteCodeData)
def generate_invite_code(
    classroom_id: int,
    invite_request: InviteCodeCreate,
    current_user: models.User = Depends(get_current_teacher_user),
    db: Session = Depends(get_db)
):
    """Generate invite code for teachers only"""
    check_classroom_permission(classroom_id, current_user, db, "teacher")
    if invite_request.role != "teacher":
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invite codes only allowed for teachers."
        )
    prefix = "TCH"
    code_part = ''.join(random.choices(string.ascii_uppercase + string.digits, k=6))
    code = f"{prefix}-{code_part}"
    while db.query(models.InviteCode).filter(models.InviteCode.code == code).first():
        code_part = ''.join(random.choices(string.ascii_uppercase + string.digits, k=6))
        code = f"{prefix}-{code_part}"
    invite_code = models.InviteCode(
        code=code,
        classroom_id=classroom_id,
        role="teacher",
        created_by=current_user.id
    )
    db.add(invite_code)
    db.commit()
    db.refresh(invite_code)
    return invite_code

@router.post("/join")
def join_classroom(
    join_request: JoinClassroomRequest,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Join classroom using invite code (teachers only)"""
    if current_user.role != "teacher":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Only teachers can join classrooms via invite code."
        )
    code_obj = db.query(models.InviteCode).filter(
        models.InviteCode.code == join_request.invite_code.upper(),
        models.InviteCode.is_active == True
    ).first()
    if not code_obj:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Invalid or expired invite code"
        )
    classroom = db.query(models.Classroom).filter(
        models.Classroom.id == code_obj.classroom_id
    ).first()
    if not classroom:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Classroom not found"
        )
    existing_membership = db.query(models.ClassroomMember).filter(
        models.ClassroomMember.classroom_id == code_obj.classroom_id,
        models.ClassroomMember.user_id == current_user.id
    ).first()
    if existing_membership:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="You are already a member of this classroom"
        )
    membership = models.ClassroomMember(
        classroom_id=code_obj.classroom_id,
        user_id=current_user.id,
        role="teacher"
    )
    db.add(membership)
    db.commit()
    return {
        "message": "Successfully joined classroom",
        "classroom_name": classroom.name,
        "role": "teacher"
    }

@router.delete("/{classroom_id}")
def delete_classroom(
    classroom_id: int,
    current_user: models.User = Depends(get_current_teacher_user),
    db: Session = Depends(get_db)
):
    """Delete classroom (creator only, cleans up all data)"""
    classroom = db.query(models.Classroom).filter(models.Classroom.id == classroom_id).first()
    if not classroom:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Classroom not found"
        )
    if classroom.created_by != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Only the creator can delete this classroom"
        )
    try:
        db.query(models.ClassroomMember).filter(
            models.ClassroomMember.classroom_id == classroom_id
        ).delete()
        db.query(models.InviteCode).filter(
            models.InviteCode.classroom_id == classroom_id
        ).delete()
        db.query(models.Circular).filter(
            models.Circular.classroom_id == classroom_id
        ).delete()
        subjects = db.query(models.Subject).filter(
            models.Subject.classroom_id == classroom_id
        ).all()
        for subject in subjects:
            db.query(models.Content).filter(
                models.Content.subject_id == subject.id
            ).delete()
        db.query(models.Subject).filter(
            models.Subject.classroom_id == classroom_id
        ).delete()
        db.delete(classroom)
        db.commit()
        return {"message": "Classroom deleted successfully"}
    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Failed to delete classroom: {str(e)}"
        )
