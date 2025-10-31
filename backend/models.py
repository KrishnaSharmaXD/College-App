from sqlalchemy import Column, String, Integer, Float, Text, DateTime, ForeignKey, Boolean, JSON
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from database import Base
from datetime import datetime, timedelta

class User(Base):
    __tablename__ = "users"
    
    id = Column(Integer, primary_key=True, index=True)
    email = Column(String(255), unique=True, index=True, nullable=False)
    hashed_password = Column(String(255), nullable=False)
    full_name = Column(String(255), index=True)
    role = Column(String(50), default='student')
    
    # Student-specific fields (can be NULL for teachers/admins)
    enrollment_number = Column(String(50), unique=True, nullable=True)
    attendance_theory = Column(Float, nullable=True)
    attendance_lab = Column(Float, nullable=True)
    current_result = Column(String(100), nullable=True)
    fee_status = Column(String(50), nullable=True)
    phone_number = Column(String(20), nullable=True)
    course = Column(String(100), nullable=True)
    overall_cpi = Column(Float, nullable=True)
    year = Column(Integer, nullable=True)         # Student's current year
    semester = Column(Integer, nullable=True)     # Student's current semester

    
    # Relationships
    created_classrooms = relationship("Classroom", back_populates="creator")
    classroom_memberships = relationship("ClassroomMember", back_populates="user")
    taught_subjects = relationship("Subject", back_populates="teacher")
    created_contents = relationship("Content", back_populates="creator")
    created_circulars = relationship("Circular", back_populates="creator")
    created_invite_codes = relationship("InviteCode", back_populates="creator")
    project_posts = relationship("ProjectPost", back_populates="creator")
    project_interests = relationship("ProjectInterest", back_populates="user")
    organized_events = relationship("Event", back_populates="organizer")
    event_rsvps = relationship("EventRSVP", back_populates="user")
    # NEW: RAG Support relationships
    conversations = relationship("Conversation", back_populates="user")
    submissions = relationship("Submission", back_populates="user")
    marks = relationship("Mark", back_populates="user")
    generated_courses = relationship("AIGeneratedCourse", back_populates="user")


class Classroom(Base):
    __tablename__ = "classrooms"
    
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String(100), nullable=False)
    description = Column(Text, nullable=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    created_by = Column(Integer, ForeignKey("users.id"), nullable=False)
    # Academic tracking
    semester = Column(Integer, nullable=False)  # required!
    year = Column(Integer, nullable=False)      # required!
    course_id = Column(Integer, ForeignKey("courses.id"), nullable=False)  # required!

    # Relationships
    creator = relationship("User", back_populates="created_classrooms")
    course = relationship("Course", back_populates="classrooms")
    members = relationship("ClassroomMember", back_populates="classroom")
    subjects = relationship("Subject", back_populates="classroom")
    circulars = relationship("Circular", back_populates="classroom")
    invite_codes = relationship("InviteCode", back_populates="classroom")


class ClassroomMember(Base):
    __tablename__ = "classroom_members"
    
    id = Column(Integer, primary_key=True, index=True)
    classroom_id = Column(Integer, ForeignKey("classrooms.id"), nullable=False)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    role = Column(String(20), nullable=False) # 'student' or 'teacher'
    joined_at = Column(DateTime(timezone=True), server_default=func.now())
    
    # Relationships
    classroom = relationship("Classroom", back_populates="members")
    user = relationship("User", back_populates="classroom_memberships")

class Course(Base):
    __tablename__ = "courses"
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String(100), unique=True, nullable=False)
    code = Column(String(20), unique=True, nullable=False)
    description = Column(Text, nullable=True)
    number_of_semesters = Column(Integer, nullable=False)  # NEW FIELD

    classrooms = relationship("Classroom", back_populates="course")


class Subject(Base):
    __tablename__ = "subjects"
    
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String(100), nullable=False)
    description = Column(Text, nullable=True)
    classroom_id = Column(Integer, ForeignKey("classrooms.id"), nullable=False)
    teacher_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    
    # Relationships
    classroom = relationship("Classroom", back_populates="subjects")
    teacher = relationship("User", back_populates="taught_subjects")
    contents = relationship("Content", back_populates="subject")
    # NEW: Performance tracking
    marks = relationship("Mark", back_populates="subject")

class Content(Base):
    __tablename__ = "contents"
    
    id = Column(Integer, primary_key=True, index=True)
    title = Column(String(200), nullable=False)
    description = Column(Text, nullable=True)
    content_type = Column(String(20), nullable=False) # 'note', 'assignment', 'announcement'
    file_path = Column(String(500), nullable=True)
    due_date = Column(DateTime(timezone=True), nullable=True)
    subject_id = Column(Integer, ForeignKey("subjects.id"), nullable=False)
    created_by = Column(Integer, ForeignKey("users.id"), nullable=False)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    
    # Relationships
    subject = relationship("Subject", back_populates="contents")
    creator = relationship("User", back_populates="created_contents")
    # NEW: Assignment submissions
    submissions = relationship("Submission", back_populates="content")

class Circular(Base):
    __tablename__ = "circulars"
    
    id = Column(Integer, primary_key=True, index=True)
    title = Column(String(200), nullable=False)
    description = Column(Text, nullable=True)
    file_path = Column(String(500), nullable=True)
    classroom_id = Column(Integer, ForeignKey("classrooms.id"), nullable=False)
    created_by = Column(Integer, ForeignKey("users.id"), nullable=False)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    
    # Relationships
    classroom = relationship("Classroom", back_populates="circulars")
    creator = relationship("User", back_populates="created_circulars")

class InviteCode(Base):
    __tablename__ = "invite_codes"
    
    id = Column(Integer, primary_key=True, index=True)
    code = Column(String(20), unique=True, nullable=False)
    classroom_id = Column(Integer, ForeignKey("classrooms.id"), nullable=False)
    role = Column(String(20), nullable=False) # 'student' or 'teacher'
    created_by = Column(Integer, ForeignKey("users.id"), nullable=False)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    expires_at = Column(DateTime(timezone=True), nullable=True)
    is_active = Column(Boolean, default=True)
    
    # Relationships
    classroom = relationship("Classroom", back_populates="invite_codes")
    creator = relationship("User", back_populates="created_invite_codes")

class ProjectPost(Base):
    __tablename__ = "project_posts"
    
    id = Column(Integer, primary_key=True, index=True)
    title = Column(String, nullable=False, index=True)
    description = Column(Text, nullable=False)
    technologies = Column(JSON)
    looking_for = Column(JSON)
    duration = Column(String, nullable=False)
    experience_level = Column(String, default="Beginner")
    created_by = Column(Integer, ForeignKey("users.id"), nullable=False)
    created_at = Column(DateTime, default=datetime.utcnow)
    expires_at = Column(DateTime, default=lambda: datetime.utcnow() + timedelta(days=30))
    is_active = Column(Boolean, default=True)
    is_completed = Column(Boolean, default=False)
    
    # Relationships
    creator = relationship("User", back_populates="project_posts")
    interests = relationship("ProjectInterest", back_populates="project")

class ProjectInterest(Base):
    __tablename__ = "project_interests"
    
    id = Column(Integer, primary_key=True, index=True)
    project_id = Column(Integer, ForeignKey("project_posts.id"), nullable=False)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    message = Column(Text)
    created_at = Column(DateTime, default=datetime.utcnow)
    email_sent = Column(Boolean, default=False)
    email_sent_at = Column(DateTime, nullable=True)
    
    # Relationships
    project = relationship("ProjectPost", back_populates="interests")
    user = relationship("User", back_populates="project_interests")

class Event(Base):
    __tablename__ = "events"
    
    id = Column(Integer, primary_key=True, index=True)
    title = Column(String, nullable=False, index=True)
    description = Column(Text)
    event_type = Column(String, nullable=False)
    start_date = Column(DateTime, nullable=False)
    end_date = Column(DateTime, nullable=True)
    location = Column(String, nullable=False)
    venue_details = Column(Text)
    organized_by = Column(Integer, ForeignKey("users.id"), nullable=False)
    organizer_faculty = Column(String)
    max_participants = Column(Integer, nullable=True)
    registration_deadline = Column(DateTime, nullable=True)
    requirements = Column(Text)
    banner_image = Column(String, nullable=True)
    additional_images = Column(JSON, nullable=True)
    is_active = Column(Boolean, default=True)
    is_featured = Column(Boolean, default=False)
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    # Relationships
    organizer = relationship("User", back_populates="organized_events")
    rsvps = relationship("EventRSVP", back_populates="event")

class EventRSVP(Base):
    __tablename__ = "event_rsvps"
    
    id = Column(Integer, primary_key=True, index=True)
    event_id = Column(Integer, ForeignKey("events.id"), nullable=False)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    status = Column(String, default="attending")
    rsvp_date = Column(DateTime, default=datetime.utcnow)
    notes = Column(Text, nullable=True)
    checked_in = Column(Boolean, default=False)
    
    # Relationships
    event = relationship("Event", back_populates="rsvps")
    user = relationship("User", back_populates="event_rsvps")

# ================================
# NEW TABLES FOR RAG SUPPORT
# ================================

class Conversation(Base):
    """Stores AI chat conversations for persistence"""
    __tablename__ = "conversations"
    
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    session_id = Column(String(100), nullable=False)
    message_type = Column(String(10), nullable=False)  # 'user', 'bot', or 'state'
    content = Column(Text, nullable=False)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    
    # Relationships
    user = relationship("User", back_populates="conversations")


class Submission(Base):
    """Tracks student assignment submissions and grades"""
    __tablename__ = "submissions"
    
    id = Column(Integer, primary_key=True, index=True)
    content_id = Column(Integer, ForeignKey("contents.id"), nullable=False)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    submitted_at = Column(DateTime(timezone=True), server_default=func.now())
    file_path = Column(String(500), nullable=True)
    grade = Column(Float, nullable=True)  # Grade received
    max_grade = Column(Float, nullable=True)  # Maximum possible grade
    status = Column(String(20), default="submitted")  # submitted, graded, late, pending
    feedback = Column(Text, nullable=True)  # Teacher's feedback
    
    # Relationships
    content = relationship("Content", back_populates="submissions")
    user = relationship("User", back_populates="submissions")

class Mark(Base):
    """Stores detailed academic performance per subject"""
    __tablename__ = "marks"
    
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    subject_id = Column(Integer, ForeignKey("subjects.id"), nullable=False)
    semester = Column(Integer, nullable=False)  # Which semester
    exam_type = Column(String(20), nullable=False)  # midterm, final, quiz, assignment
    marks = Column(Float, nullable=False)  # Marks obtained
    max_marks = Column(Float, nullable=False)  # Maximum possible marks
    exam_date = Column(DateTime(timezone=True), nullable=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    
    # Relationships
    user = relationship("User", back_populates="marks")
    subject = relationship("Subject", back_populates="marks")



class AIGeneratedCourse(Base):
    """AI Generated Course data"""
    __tablename__ = "ai_generated_courses"
    
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    course_title = Column(String(200), nullable=False)
    description = Column(Text, nullable=True)
    total_duration = Column(String(100), nullable=True)
    difficulty_level = Column(String(20), nullable=False, default="beginner")
    curriculum_data = Column(JSON, nullable=False)  # Stores the full curriculum
    progress_percentage = Column(Float, default=0.0)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    last_accessed = Column(DateTime(timezone=True), server_default=func.now())
    is_active = Column(Boolean, default=True)
    is_generating = Column(Boolean, default=False) 
    notes_generated = Column(Boolean, default=False)
    
    # Relationships
    user = relationship("User", back_populates="generated_courses")
    progress_records = relationship("CourseProgress", back_populates="course")
    topic_notes = relationship("TopicNotes", back_populates="course", cascade="all, delete-orphan")


class CourseProgress(Base):
    """Track progress through AI-generated courses"""
    __tablename__ = "course_progress"
    
    id = Column(Integer, primary_key=True, index=True)
    course_id = Column(Integer, ForeignKey("ai_generated_courses.id"), nullable=False)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    unit_id = Column(Integer, nullable=False)  # Index of unit in curriculum
    topic_id = Column(Integer, nullable=False)  # Index of topic in unit
    completed = Column(Boolean, default=False)
    completed_at = Column(DateTime(timezone=True), nullable=True)
    notes = Column(Text, nullable=True)
    
    # Relationships
    course = relationship("AIGeneratedCourse", back_populates="progress_records")
    user = relationship("User")


class TopicNotes(Base):
    __tablename__ = "topic_notes"
    
    id = Column(Integer, primary_key=True, index=True)
    course_id = Column(Integer, ForeignKey("ai_generated_courses.id"), nullable=False)
    unit_title = Column(String, nullable=False)
    topic_title = Column(String, nullable=False)
    notes = Column(Text, nullable=False)  # Markdown content
    created_at = Column(DateTime, default=datetime.utcnow)
    
    # Relationship
    course = relationship("AIGeneratedCourse", back_populates="topic_notes")