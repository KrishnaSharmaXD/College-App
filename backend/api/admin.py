from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from typing import List, Optional
from core.dependencies import get_db, get_current_admin_user
from schemas import UserData, UserCreate
from schemas import CourseCreate, CourseData
from sqlalchemy.exc import IntegrityError
import models
import auth

router = APIRouter()

@router.post("/users", response_model=UserData, status_code=status.HTTP_201_CREATED)
def create_user(
    user: UserCreate,
    db: Session = Depends(get_db),
    admin_user: models.User = Depends(get_current_admin_user)
):
    """Create a new user (Admin only)"""

    existing_user = db.query(models.User).filter(models.User.email == user.email).first()
    if existing_user:
        raise HTTPException(status_code=400, detail="Email already registered")
    if user.enrollment_number:
        existing_enrollment = db.query(models.User).filter(
            models.User.enrollment_number == user.enrollment_number
        ).first()
        if existing_enrollment:
            raise HTTPException(status_code=400, detail="Enrollment number already registered")

    # Strict academic info check for students
    if user.role == "student":
        if not user.course or not user.year or not user.semester:
            raise HTTPException(status_code=400, detail="Student creation must include course, year, and semester.")
        valid_course = db.query(models.Course).filter(models.Course.name == user.course).first()
        if not valid_course:
            raise HTTPException(status_code=400, detail="Course does not exist.")

    hashed_password = auth.hash_password(user.password)
    new_user = models.User(
        email=user.email,
        full_name=user.full_name,
        hashed_password=hashed_password,
        role=user.role,
        enrollment_number=user.enrollment_number,
        phone_number=user.phone_number,
        course=user.course,
        year=user.year,
        semester=user.semester,
        attendance_theory=user.attendance_theory,
        attendance_lab=user.attendance_lab,
        fee_status=user.fee_status,
        overall_cpi=user.overall_cpi
    )
    db.add(new_user)
    db.commit()
    db.refresh(new_user)
    return new_user

@router.get("/users", response_model=List[UserData])
def get_all_users(
    role: Optional[str] = None,
    admin_user: models.User = Depends(get_current_admin_user),
    db: Session = Depends(get_db)
):
    """Get all users with optional role filtering"""
    query = db.query(models.User)
    if role:
        query = query.filter(models.User.role == role)
    users = query.all()
    return users

@router.get("/users/{user_id}", response_model=UserData)
def get_user_by_id(
    user_id: int,
    admin_user: models.User = Depends(get_current_admin_user),
    db: Session = Depends(get_db)
):
    """Get user by ID"""
    user = db.query(models.User).filter(models.User.id == user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    return user

@router.put("/users/{user_id}", response_model=UserData)
def update_user(
    user_id: int,
    user_update: UserCreate,
    admin_user: models.User = Depends(get_current_admin_user),
    db: Session = Depends(get_db)
):
    """Update user information"""
    user = db.query(models.User).filter(models.User.id == user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")

    # Strict academic requirements for students
    if user_update.role == "student":
        if not user_update.course or not user_update.year or not user_update.semester:
            raise HTTPException(status_code=400, detail="Student update must include course, year, and semester.")
        valid_course = db.query(models.Course).filter(models.Course.name == user_update.course).first()
        if not valid_course:
            raise HTTPException(status_code=400, detail="Course does not exist.")

    # Email & enrollment uniqueness (skip if not changed)
    if user_update.email and user_update.email != user.email:
        if db.query(models.User).filter(models.User.email == user_update.email).first():
            raise HTTPException(status_code=400, detail="Email already registered")
        user.email = user_update.email
    if user_update.enrollment_number and user_update.enrollment_number != user.enrollment_number:
        if db.query(models.User).filter(models.User.enrollment_number == user_update.enrollment_number).first():
            raise HTTPException(status_code=400, detail="Enrollment number already registered")
        user.enrollment_number = user_update.enrollment_number

    user.full_name = user_update.full_name
    user.role = user_update.role
    user.phone_number = user_update.phone_number
    user.course = user_update.course
    user.year = user_update.year
    user.semester = user_update.semester
    user.attendance_theory = user_update.attendance_theory
    user.attendance_lab = user_update.attendance_lab
    user.fee_status = user_update.fee_status
    user.overall_cpi = user_update.overall_cpi

    if user_update.password:
        user.hashed_password = auth.hash_password(user_update.password)
    db.commit()
    db.refresh(user)
    return user

@router.delete("/users/{user_id}")
def delete_user(
    user_id: int,
    admin_user: models.User = Depends(get_current_admin_user),
    db: Session = Depends(get_db)
):
    """Delete user"""
    user = db.query(models.User).filter(models.User.id == user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    if user.id == admin_user.id:
        raise HTTPException(status_code=400, detail="Cannot delete your own account")
    db.delete(user)
    db.commit()
    return {"message": f"User {user.full_name} deleted successfully"}

# Create a course

@router.post("/courses", response_model=CourseData)
def create_course(course: CourseCreate, db: Session = Depends(get_db), admin_user: models.User = Depends(get_current_admin_user)):
    # Check code
    existing_code = db.query(models.Course).filter(models.Course.code == course.code).first()
    if existing_code:
        raise HTTPException(status_code=400, detail="Course code already exists")
    # Check name
    existing_name = db.query(models.Course).filter(models.Course.name == course.name).first()
    if existing_name:
        raise HTTPException(status_code=400, detail="Course name already exists")
    new_course = models.Course(
        name=course.name,
        code=course.code,
        description=course.description,
        number_of_semesters=course.number_of_semesters
    )
    try:
        db.add(new_course)
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(status_code=400, detail="Course name or code already exists")
    db.refresh(new_course)
    return new_course

# List all courses
@router.get("/courses", response_model=List[CourseData])
def get_courses(db: Session = Depends(get_db), admin_user: models.User = Depends(get_current_admin_user)):
    return db.query(models.Course).order_by(models.Course.name).all()
