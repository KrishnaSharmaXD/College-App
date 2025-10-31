from pydantic import BaseModel, EmailStr
from typing import Optional, List
from datetime import datetime

# ================================
# USER SCHEMAS
# ================================

class UserBase(BaseModel):
    email: EmailStr
    full_name: str

class UserCreate(UserBase):
    password: str
    role: str
    enrollment_number: Optional[str] = None
    phone_number: Optional[str] = None

    # Academic info (REQUIRED for role="student")
    course: Optional[str] = None
    year: Optional[int] = None
    semester: Optional[int] = None

    attendance_theory: Optional[float] = None
    attendance_lab: Optional[float] = None
    fee_status: Optional[str] = None
    overall_cpi: Optional[float] = None

class UserData(UserBase):
    id: int
    role: str
    enrollment_number: Optional[str] = None
    phone_number: Optional[str] = None
    course: Optional[str] = None
    attendance_theory: Optional[float] = None
    attendance_lab: Optional[float] = None
    fee_status: Optional[str] = None
    overall_cpi: Optional[float] = None

    class Config:
        from_attributes = True

class CourseCreate(BaseModel):
    name: str
    code: str
    description: Optional[str] = None
    number_of_semesters: int

class CourseData(BaseModel):
    id: int
    name: str
    code: str
    description: Optional[str]
    number_of_semesters: int

    class Config:
        from_attributes = True


# ================================
# CLASSROOM SCHEMAS
# ================================

class ClassroomBase(BaseModel):
    name: str
    description: Optional[str] = None

class ClassroomCreate(ClassroomBase):
    course_id: int
    semester: int
    year: int


class ClassroomData(BaseModel):
    id: int
    name: str
    description: Optional[str] = None
    created_by: int
    created_at: datetime
    updated_at: Optional[datetime] = None
    semester: Optional[int] = None
    year: Optional[int] = None
    user_role: Optional[str] = None  # ← ADD THIS LINE

    class Config:
        from_attributes = True

class ClassroomMemberData(BaseModel):
    id: int
    user_id: int
    classroom_id: int
    role: str
    joined_at: datetime

    class Config:
        from_attributes = True

# ================================
# SUBJECT SCHEMAS
# ================================

class SubjectBase(BaseModel):
    name: str
    description: Optional[str] = None

class SubjectCreate(SubjectBase):
    teacher_id: int

class SubjectData(SubjectBase):
    id: int
    classroom_id: int
    teacher_id: int
    created_at: datetime

    class Config:
        from_attributes = True

# ================================
# CONTENT SCHEMAS
# ================================

class ContentBase(BaseModel):
    title: str
    description: Optional[str] = None
    content_type: str
    due_date: Optional[datetime] = None

class ContentCreate(ContentBase):
    pass

class ContentData(ContentBase):
    id: int
    subject_id: int
    created_by: int
    file_path: Optional[str] = None
    created_at: datetime

    class Config:
        from_attributes = True

# ================================
# CIRCULAR SCHEMAS
# ================================

class CircularBase(BaseModel):
    title: str
    description: Optional[str] = None

class CircularCreate(CircularBase):
    pass

class CircularData(CircularBase):
    id: int
    classroom_id: int
    created_by: int
    file_path: Optional[str] = None
    created_at: datetime

    class Config:
        from_attributes = True

# ================================
# INVITE CODE SCHEMAS
# ================================

class InviteCodeCreate(BaseModel):
    role: str

class InviteCodeData(BaseModel):
    code: str
    role: str
    created_at: datetime
    is_active: bool

    class Config:
        from_attributes = True

class JoinClassroomRequest(BaseModel):
    invite_code: str

# ================================
# PROJECT SCHEMAS
# ================================

class ProjectPostBase(BaseModel):
    title: str
    description: str
    technologies: List[str]
    looking_for: List[str]
    duration: str
    experience_level: Optional[str] = "Beginner"

class ProjectPostCreate(ProjectPostBase):
    pass

class ProjectPostData(ProjectPostBase):
    id: int
    created_by: int
    created_at: datetime
    expires_at: datetime
    is_active: bool
    is_completed: bool
    creator_name: Optional[str] = None
    creator_course: Optional[str] = None
    interest_count: Optional[int] = 0

    class Config:
        from_attributes = True

class ProjectInterestBase(BaseModel):
    message: Optional[str] = None

class ProjectInterestCreate(ProjectInterestBase):
    pass

class ProjectInterestData(ProjectInterestBase):
    id: int
    project_id: int
    user_id: int
    created_at: datetime
    email_sent: bool
    user_name: Optional[str] = None
    user_email: Optional[str] = None
    user_course: Optional[str] = None

    class Config:
        from_attributes = True

# ================================
# EVENT SCHEMAS
# ================================

class EventBase(BaseModel):
    title: str
    description: Optional[str] = None
    event_type: str
    start_date: datetime
    end_date: Optional[datetime] = None
    location: str
    venue_details: Optional[str] = None
    organizer_faculty: Optional[str] = None
    max_participants: Optional[int] = None
    registration_deadline: Optional[datetime] = None
    requirements: Optional[str] = None
    is_featured: Optional[bool] = False

class EventCreate(EventBase):
    pass

class EventData(EventBase):
    id: int
    organized_by: int
    banner_image: Optional[str] = None
    additional_images: Optional[List[str]] = None
    is_active: bool
    created_at: datetime
    organizer_name: Optional[str] = None
    rsvp_count: Optional[int] = 0
    user_rsvp_status: Optional[str] = None

    class Config:
        from_attributes = True

class EventRSVPBase(BaseModel):
    status: str = "attending"
    notes: Optional[str] = None

class EventRSVPCreate(EventRSVPBase):
    pass

class EventRSVPData(EventRSVPBase):
    id: int
    event_id: int
    user_id: int
    rsvp_date: datetime
    checked_in: bool
    user_name: Optional[str] = None
    user_email: Optional[str] = None

    class Config:
        from_attributes = True

# ================================
# AI RESUME SCHEMAS
# ================================

class ResumeAnalysisRequest(BaseModel):
    job_role: str
    resume_content: str

class ResumeAnalysisResponse(BaseModel):
    overall_score: float
    ats_score: int
    key_suggestions: List[str]
    rewritten_summary: str
    improved_bullet_points: List[str]
    skills_to_add: List[str]
    strengths: List[str]
    areas_for_improvement: List[str]
    analysis_timestamp: str

# ================================
# DASHBOARD SCHEMAS
# ================================

class DashboardOverview(BaseModel):
    total_users: int
    total_students: int
    total_teachers: int
    total_classrooms: int

class TeacherDashboard(BaseModel):
    total_classrooms: int
    total_students: int
    total_subjects: int

class StudentDashboard(BaseModel):
    enrolled_classrooms: int
    total_subjects: int
    pending_assignments: int
    completed_assignments: int


class ChatResponse(BaseModel):
    content: str

class ChatRequest(BaseModel):
    query: str

#
# ai course generator
#


class TopicSchema(BaseModel):
    title: str
    description: str

class UnitSchema(BaseModel):
    title: str
    description: str
    difficulty_level: str = "beginner"
    duration: str
    topics: List[TopicSchema]

class CurriculumSchema(BaseModel):
    course_title: str
    description: str
    total_duration: str
    difficulty_level: str
    units: List[UnitSchema]

class CourseGenerationRequest(BaseModel):
    query: str

class CourseGenerationResponse(BaseModel):
    success: bool
    phase: int
    curriculum: CurriculumSchema
    course_id: Optional[int] = None
    student_id: int
    generated_at: str

class SavedCourseSchema(BaseModel):
    id: int
    course_title: str
    description: str
    difficulty_level: str
    total_duration: str
    progress_percentage: float
    created_at: datetime
    last_accessed: datetime
    is_generating: bool = False        
    notes_generated: bool = False      
    curriculum_data: Optional[dict] = None  # You might want this too
    
    class Config:
        from_attributes = True

class MyCoursesList(BaseModel):
    success: bool
    courses: List[SavedCourseSchema]
    total_count: int


class CurriculumFeedbackRequest(BaseModel):
    """Request for Phase 2: Regenerate with feedback"""
    current_curriculum: dict
    feedback: str

class AcceptedCourseRequest(BaseModel):
    """Request to save an accepted course"""
    curriculum: dict



