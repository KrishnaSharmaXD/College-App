from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from core.dependencies import get_db, get_current_user, get_current_admin_user, get_current_teacher_user
from schemas import DashboardOverview, TeacherDashboard, StudentDashboard
import models

router = APIRouter()

@router.get("/dashboard/overview", response_model=DashboardOverview)
def get_dashboard_overview(
    current_user: models.User = Depends(get_current_admin_user),
    db: Session = Depends(get_db)
):
    """Get admin dashboard overview statistics"""
    total_users = db.query(models.User).count()
    total_students = db.query(models.User).filter(models.User.role == "student").count()
    total_teachers = db.query(models.User).filter(models.User.role == "teacher").count()
    total_classrooms = db.query(models.Classroom).count()
    
    return DashboardOverview(
        total_users=total_users,
        total_students=total_students,
        total_teachers=total_teachers,
        total_classrooms=total_classrooms
    )

@router.get("/teacher/dashboard", response_model=TeacherDashboard)
def get_teacher_dashboard(
    current_user: models.User = Depends(get_current_teacher_user),
    db: Session = Depends(get_db)
):
    """Get teacher dashboard statistics"""
    memberships = db.query(models.ClassroomMember).filter(
        models.ClassroomMember.user_id == current_user.id,
        models.ClassroomMember.role == "teacher"
    ).all()
    
    classroom_ids = [m.classroom_id for m in memberships]
    total_classrooms = len(classroom_ids)
    
    total_students = db.query(models.ClassroomMember).filter(
        models.ClassroomMember.classroom_id.in_(classroom_ids),
        models.ClassroomMember.role == "student"
    ).count() if classroom_ids else 0
    
    total_subjects = db.query(models.Subject).filter(
        models.Subject.teacher_id == current_user.id
    ).count()
    
    return TeacherDashboard(
        total_classrooms=total_classrooms,
        total_students=total_students,
        total_subjects=total_subjects
    )

@router.get("/student/dashboard", response_model=StudentDashboard)
def get_student_dashboard(
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get student dashboard statistics"""
    if current_user.role != "student":
        raise HTTPException(status_code=403, detail="Student access only")
        
    enrolled_classrooms = db.query(models.ClassroomMember).filter(
        models.ClassroomMember.user_id == current_user.id,
        models.ClassroomMember.role == "student"
    ).count()
    
    classroom_ids = [m.classroom_id for m in db.query(models.ClassroomMember).filter(
        models.ClassroomMember.user_id == current_user.id,
        models.ClassroomMember.role == "student"
    ).all()]
    
    total_subjects = db.query(models.Subject).filter(
        models.Subject.classroom_id.in_(classroom_ids)
    ).count() if classroom_ids else 0
    
    # Get assignments from subjects in enrolled classrooms
    subject_ids = [s.id for s in db.query(models.Subject).filter(
        models.Subject.classroom_id.in_(classroom_ids)
    ).all()] if classroom_ids else []
    
    total_assignments = db.query(models.Content).filter(
        models.Content.subject_id.in_(subject_ids),
        models.Content.content_type == "assignment"
    ).count() if subject_ids else 0
    
    # For now, assume all assignments are pending (no submission system)
    pending_assignments = total_assignments
    completed_assignments = 0
    
    return StudentDashboard(
        enrolled_classrooms=enrolled_classrooms,
        total_subjects=total_subjects,
        pending_assignments=pending_assignments,
        completed_assignments=completed_assignments
    )
