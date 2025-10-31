from fastapi import APIRouter, Depends, HTTPException, BackgroundTasks
from sqlalchemy.orm import Session
from datetime import datetime
from typing import List, Optional

# ✅ ABSOLUTE imports (no relative imports)
import models
import schemas
from core.dependencies import get_db, get_current_user
from ai_assistant.student_chatbot import StudentChatbot
from ai_course_gen.curriculum_models import Curriculum, Unit, Topic 
from ai_course_gen import get_course_generator
from core.ai_utils import analyse_resume
from schemas import (
    ResumeAnalysisRequest, 
    ResumeAnalysisResponse,
    ChatResponse,
    ChatRequest
)

router = APIRouter()

# ===== EXISTING RESUME ANALYZER =====
@router.post("/resume/analyze", response_model=ResumeAnalysisResponse)
async def analyze_resume(
    request: ResumeAnalysisRequest,
    current_user: models.User = Depends(get_current_user)
):
    """Analyze resume with AI for job role matching"""
    try:
        if not request.job_role.strip():
            raise HTTPException(status_code=400, detail="Job role is required")
        if not request.resume_content.strip():
            raise HTTPException(status_code=400, detail="Resume content is required")
        if len(request.resume_content) < 100:
            raise HTTPException(status_code=400, detail="Resume content too short")

        analysis_result = analyse_resume(
            resume_content=request.resume_content,
            job_role=request.job_role
        )

        return ResumeAnalysisResponse(**analysis_result)

    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Analysis failed: {str(e)}")

# ===== EXISTING RAG CHATBOT =====
@router.post("/chat", response_model=ChatResponse)
async def chat_with_ai(
    request: ChatRequest, 
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    # Initialize the chatbot with the current user's ID
    chatbot = StudentChatbot(user_id=current_user.id)
    
    # Get the answer from the chatbot
    answer = chatbot.chat(request.query)
    return {"content": answer["messages"][-1].content}
    # If the response is not in the expected format, raise an error
    if isinstance(answer, dict) and "messages" in answer and len(answer["messages"]) > 0:
        return {"content": answer["messages"][-1]["content"]}
    else:
        raise HTTPException(status_code=500, detail="Error in chatbot response format.")

# @router.get("/conversations/{thread_id}")
# async def get_thread_history(
#     thread_id: str,
#     current_user: models.User = Depends(get_current_user),
#     db: Session = Depends(get_db)
# ):
#     """Get conversation history for a specific thread"""
#     try:
#         chatbot = create_student_chatbot(db, current_user.id)
#         history = chatbot.get_conversation_history(thread_id)
        
#         if history:
#             return history
        
#         conversations = db.query(models.Conversation).filter(
#             models.Conversation.user_id == current_user.id,
#             models.Conversation.session_id == thread_id
#         ).order_by(models.Conversation.created_at.asc()).all()
        
#         return [
#             {
#                 "content": conv.content,
#                 "isUser": conv.message_type == "user",
#                 "timestamp": conv.created_at.isoformat()
#             }
#             for conv in conversations
#         ]
        
#     except Exception as e:
#         raise HTTPException(status_code=500, detail=f"Error getting thread history: {str(e)}")

# @router.get("/threads")
# async def get_user_threads(
#     current_user: models.User = Depends(get_current_user),
#     db: Session = Depends(get_db)
# ):
#     """Get all conversation threads for user"""
#     try:
#         threads = db.query(models.Conversation.session_id).filter(
#             models.Conversation.user_id == current_user.id
#         ).distinct().all()
        
#         thread_list = []
#         for (thread_id,) in threads:
#             last_msg = db.query(models.Conversation).filter(
#                 models.Conversation.user_id == current_user.id,
#                 models.Conversation.session_id == thread_id
#             ).order_by(models.Conversation.created_at.desc()).first()
            
#             if last_msg:
#                 thread_list.append({
#                     "thread_id": thread_id,
#                     "last_message": last_msg.content[:50] + "..." if len(last_msg.content) > 50 else last_msg.content,
#                     "last_updated": last_msg.created_at.isoformat(),
#                     "message_count": db.query(models.Conversation).filter(
#                         models.Conversation.session_id == thread_id
#                     ).count()
#                 })
        
#         return thread_list
        
#     except Exception as e:
#         raise HTTPException(status_code=500, detail=f"Error getting threads: {str(e)}")

# @router.delete("/conversations/{thread_id}")
# async def clear_thread(
#     thread_id: str,
#     current_user: models.User = Depends(get_current_user),
#     db: Session = Depends(get_db)
# ):
#     """Clear a conversation thread"""
#     try:
#         chatbot = create_student_chatbot(db, current_user.id)
#         chatbot.clear_conversation(thread_id)
        
#         db.query(models.Conversation).filter(
#             models.Conversation.user_id == current_user.id,
#             models.Conversation.session_id == thread_id
#         ).delete()
#         db.commit()
        
#         return {"message": "Conversation cleared successfully"}
        
#     except Exception as e:
#         raise HTTPException(status_code=500, detail=f"Error clearing conversation: {str(e)}")

# @router.get("/conversations")
# async def get_conversation_history(
#     current_user: models.User = Depends(get_current_user),
#     db: Session = Depends(get_db)
# ):
#     """Get user's main conversation history"""
#     main_thread = f"user_{current_user.id}_main"
#     return await get_thread_history(main_thread, current_user, db)


# ==========================================
# ✅ UPDATED: PHASE 1 WITH AI VALIDATION
# ==========================================
@router.post("/generate-curriculum-phase1", response_model=schemas.CourseGenerationResponse)
def generate_curriculum_phase1(
    request: schemas.CourseGenerationRequest,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Phase 1: Generate initial curriculum with AI validation and refinement"""
    try:
        user_query = request.query.strip()
        
        if not user_query or len(user_query) < 3:
            raise HTTPException(
                status_code=400, 
                detail="Query must be at least 3 characters long"
            )
        
        # ✅ Generate curriculum with validation and refinement
        generator = get_course_generator()
        result = generator.generate_curriculum_phase1(
            user_query=user_query,
            enable_ai_validation=True
        )
        
        # Extract curriculum and refinement info
        curriculum = result["curriculum"]
        was_refined = result["was_refined"]
        refined_query = result["refined_query"]
        original_query = result["original_query"]
        
        # Validate the generated curriculum
        if not generator.validate_curriculum(curriculum):
            raise HTTPException(
                status_code=500,
                detail="Generated curriculum failed validation"
            )
        
        # Convert to dict and add refinement metadata
        curriculum_dict = curriculum.model_dump()
        curriculum_dict['original_query'] = original_query
        curriculum_dict['refined_query'] = refined_query
        
        # ✅ DON'T SAVE TO DATABASE - Just return the curriculum
        return schemas.CourseGenerationResponse(
            success=True,
            phase=1,
            curriculum=schemas.CurriculumSchema(**curriculum_dict),
            course_id=None,
            student_id=current_user.id,
            generated_at=datetime.now().isoformat(),
            # ✅ Add refinement info to response
            was_refined=was_refined,
            original_query=original_query,
            refined_query=refined_query
        )
        
    except HTTPException:
        # ✅ Re-raise HTTPException as-is (preserves status code)
        raise
    # Replace lines 188-198 with this updated version:

    except Exception as e:
        error_msg = str(e)
        print(f"❌ Error in generate_curriculum_phase1: {error_msg}")
        
        # ✅ Check if it's ANY validation error
        validation_keywords = [
            "Please describe",
            "Please provide",
            "Please use words",
            "Invalid course topic:",
            "greeting, not a valid",
            "not ask a question"
        ]
        
        is_validation_error = any(keyword in error_msg for keyword in validation_keywords)
        
        if is_validation_error:
            # Return 400 with the validation message
            raise HTTPException(status_code=400, detail=error_msg)
        
        # All other errors remain 500
        raise HTTPException(
            status_code=500,
            detail=f"Error generating curriculum: {error_msg}"
        )


# ==========================================
# PHASE 2: Regenerate with Feedback
# ==========================================
@router.post("/regenerate-curriculum-phase2", response_model=schemas.CourseGenerationResponse)
def regenerate_curriculum_phase2(
    request: schemas.CurriculumFeedbackRequest,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Phase 2: Regenerate curriculum based on user feedback"""
    try:
        if not request.feedback or len(request.feedback.strip()) < 5:
            raise HTTPException(
                status_code=400,
                detail="Feedback must be at least 5 characters long"
            )
        
        original_query = request.current_curriculum.get('original_query', 
                                                         request.current_curriculum.get('course_title', 'learning request'))
        
        print(f"🔄 Phase 2 Regeneration:")
        print(f"   Original Query: {original_query}")
        print(f"   Feedback: {request.feedback}")
        
        generator = get_course_generator()
        new_curriculum = generator.regenerate_with_feedback(
            original_query=original_query,
            current_curriculum=request.current_curriculum,
            user_feedback=request.feedback
        )
        
        if not generator.validate_curriculum(new_curriculum):
            raise HTTPException(
                status_code=500,
                detail="Generated curriculum failed validation"
            )
        
        curriculum_dict = new_curriculum.model_dump()
        curriculum_dict['original_query'] = original_query
        
        return schemas.CourseGenerationResponse(
            success=True,
            phase=2,
            curriculum=schemas.CurriculumSchema(**curriculum_dict),
            course_id=None,
            student_id=current_user.id,
            generated_at=datetime.now().isoformat()
        )
        
    except HTTPException:
        raise
    except Exception as e:
        print(f"❌ Error in regenerate_curriculum_phase2: {e}")
        raise HTTPException(
            status_code=500,
            detail=f"Error regenerating curriculum: {str(e)}"
        )

# ==========================================
# SAVE ACCEPTED COURSE
# ==========================================
@router.post("/save-accepted-course")
async def save_accepted_course(
    request: schemas.AcceptedCourseRequest,
    background_tasks: BackgroundTasks,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Save course when user accepts it and trigger background note generation"""
    try:
        curriculum_data = request.curriculum
        if not curriculum_data or not curriculum_data.get("course_title"):
            raise HTTPException(status_code=400, detail="Invalid curriculum data")

        course_record = models.AIGeneratedCourse(
            user_id=current_user.id,
            course_title=curriculum_data.get("course_title"),
            description=curriculum_data.get("description"),
            total_duration=curriculum_data.get("total_duration"),
            difficulty_level=curriculum_data.get("difficulty_level"),
            curriculum_data=curriculum_data,
            progress_percentage=0.0,
            is_generating=True,
            notes_generated=False
        )
        
        db.add(course_record)
        db.commit()
        db.refresh(course_record)
        
        course_record.last_accessed = datetime.utcnow()
        db.commit()

        print(f"🚀 Course saved! Starting background generation for course_id={course_record.id}")
        background_tasks.add_task(
            generate_notes_in_background,
            course_id=course_record.id,
            curriculum_data=curriculum_data
        )

        return {
            "success": True,
            "course_id": course_record.id,
            "message": "Course saved! Notes generating in background...",
            "is_generating": True
        }
        
    except HTTPException:
        raise
    except Exception as e:
        print(f"❌ Error saving accepted course: {e}")
        raise HTTPException(status_code=500, detail=f"Error saving course: {str(e)}")

# ==========================================
# GET MY COURSES
# ==========================================
@router.get("/my-courses", response_model=schemas.MyCoursesList)
def get_my_courses(
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get list of user's SAVED/ACCEPTED courses"""
    try:
        courses = db.query(models.AIGeneratedCourse).filter(
            models.AIGeneratedCourse.user_id == current_user.id
        ).order_by(models.AIGeneratedCourse.last_accessed.desc()).all()
        
        course_list = []
        for course in courses:
            is_gen = bool(course.is_generating) if course.is_generating is not None else False
            notes_gen = bool(course.notes_generated) if course.notes_generated is not None else False
            
            print(f"📊 Course {course.id}: is_generating={course.is_generating} -> {is_gen}, notes_generated={course.notes_generated} -> {notes_gen}")
            
            course_list.append({
                "id": course.id,
                "course_title": course.course_title,
                "description": course.description,
                "difficulty_level": course.difficulty_level,
                "total_duration": course.total_duration,
                "progress_percentage": course.progress_percentage,
                "curriculum_data": course.curriculum_data,
                "created_at": course.created_at,
                "last_accessed": course.last_accessed,
                "is_generating": is_gen,
                "notes_generated": notes_gen
            })
        
        return schemas.MyCoursesList(
            success=True,
            courses=course_list,
            total_count=len(course_list)
        )
        
    except Exception as e:
        print(f"❌ Error getting user courses: {e}")
        import traceback
        traceback.print_exc()
        raise HTTPException(status_code=500, detail=f"Error fetching courses: {str(e)}")

# ==========================================
# GET COURSE DETAILS
# ==========================================
@router.get("/course/{course_id}")
def get_course_details(
    course_id: int,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get detailed course information"""
    try:
        course = db.query(models.AIGeneratedCourse).filter(
            models.AIGeneratedCourse.id == course_id,
            models.AIGeneratedCourse.user_id == current_user.id
        ).first()
        
        if not course:
            raise HTTPException(status_code=404, detail="Course not found")
        
        course.last_accessed = datetime.utcnow()
        db.commit()
        
        return {
            "success": True,
            "course": {
                "id": course.id,
                "course_title": course.course_title,
                "description": course.description,
                "difficulty_level": course.difficulty_level,
                "total_duration": course.total_duration,
                "progress_percentage": course.progress_percentage,
                "curriculum": course.curriculum_data,
                "created_at": course.created_at.isoformat(),
                "last_accessed": course.last_accessed.isoformat()
            }
        }
        
    except HTTPException:
        raise
    except Exception as e:
        print(f"❌ Error getting course details: {e}")
        raise HTTPException(status_code=500, detail=f"Error fetching course details: {str(e)}")

# ==========================================
# DELETE COURSE
# ==========================================
@router.delete("/course/{course_id}")
def delete_course(
    course_id: int,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Delete a user's course"""
    try:
        course = db.query(models.AIGeneratedCourse).filter(
            models.AIGeneratedCourse.id == course_id,
            models.AIGeneratedCourse.user_id == current_user.id
        ).first()
        
        if not course:
            raise HTTPException(status_code=404, detail="Course not found")
        
        db.query(models.CourseProgress).filter(
            models.CourseProgress.course_id == course_id
        ).delete()
        
        db.delete(course)
        db.commit()
        
        return {"success": True, "message": "Course deleted successfully"}
        
    except HTTPException:
        raise
    except Exception as e:
        print(f"❌ Error deleting course: {e}")
        raise HTTPException(status_code=500, detail=f"Error deleting course: {str(e)}")

@router.post("/generate-course-content/{course_id}")
def generate_course_content(
    course_id: int,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Phase 3: Generate detailed notes for all topics in a saved course"""
    try:
        course = db.query(models.AIGeneratedCourse).filter(
            models.AIGeneratedCourse.id == course_id,
            models.AIGeneratedCourse.user_id == current_user.id
        ).first()
        
        if not course:
            raise HTTPException(status_code=404, detail="Course not found")
        
        existing_notes = db.query(models.TopicNotes).filter(
            models.TopicNotes.course_id == course_id
        ).count()
        
        if existing_notes > 0:
            return {
                "success": True,
                "message": "Notes already generated for this course",
                "notes_count": existing_notes
            }
        
        print(f"🎓 Generating content for course: {course.course_title}")
        
        curriculum_data = course.curriculum_data
        
        units = []
        for unit_data in curriculum_data.get('units', []):
            topics = [
                Topic(
                    title=t['title'],
                    description=t['description']
                )
                for t in unit_data.get('topics', [])
            ]
            
            units.append(Unit(
                title=unit_data['title'],
                description=unit_data['description'],
                duration=unit_data.get('duration', 'Unknown'),
                difficulty_level=unit_data.get('difficulty_level', 'Beginner'),
                topics=topics
            ))
        
        curriculum = Curriculum(
            course_title=curriculum_data['course_title'],
            description=curriculum_data['description'],
            total_duration=curriculum_data.get('total_duration', 'Unknown'),
            difficulty_level=curriculum_data.get('difficulty_level', 'Beginner'),
            units=units
        )
        
        generator = get_course_generator()
        all_notes = generator.generate_all_notes(curriculum)
        
        for note_data in all_notes:
            topic_note = models.TopicNotes(
                course_id=course_id,
                unit_title=note_data['unit_title'],
                topic_title=note_data['topic_title'],
                notes=note_data['notes']
            )
            db.add(topic_note)
        
        db.commit()
        
        print(f"✅ Saved {len(all_notes)} topic notes to database")
        
        return {
            "success": True,
            "message": "Course content generated successfully",
            "notes_count": len(all_notes),
            "course_id": course_id
        }
        
    except HTTPException:
        raise
    except Exception as e:
        print(f"❌ Error generating course content: {e}")
        db.rollback()
        raise HTTPException(status_code=500, detail=f"Error generating content: {str(e)}")

@router.get("/course/{course_id}/notes")
def get_course_notes(
    course_id: int,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get all notes for a course"""
    try:
        course = db.query(models.AIGeneratedCourse).filter(
            models.AIGeneratedCourse.id == course_id,
            models.AIGeneratedCourse.user_id == current_user.id
        ).first()
        
        if not course:
            raise HTTPException(status_code=404, detail="Course not found")
        
        notes = db.query(models.TopicNotes).filter(
            models.TopicNotes.course_id == course_id
        ).all()
        
        organized_notes = {}
        for note in notes:
            if note.unit_title not in organized_notes:
                organized_notes[note.unit_title] = []
            
            organized_notes[note.unit_title].append({
                "topic_title": note.topic_title,
                "notes": note.notes,
                "created_at": note.created_at.isoformat()
            })
        
        return {
            "success": True,
            "course_id": course_id,
            "course_title": course.course_title,
            "notes": organized_notes,
            "total_topics": len(notes)
        }
        
    except HTTPException:
        raise
    except Exception as e:
        print(f"❌ Error fetching notes: {e}")
        raise HTTPException(status_code=500, detail=f"Error fetching notes: {str(e)}")

# ============================================
# BACKGROUND TASK FOR NOTE GENERATION
# ============================================
def generate_notes_in_background(course_id: int, curriculum_data: dict):
    """Background task to generate notes without blocking the API response"""
    from core.dependencies import get_db
    
    db = next(get_db())
    
    try:
        print(f"🎓 Background: Starting notes generation for course {course_id}")
        
        units = []
        for unit_data in curriculum_data.get('units', []):
            topics = [
                Topic(
                    title=t['title'],
                    description=t['description']
                )
                for t in unit_data.get('topics', [])
            ]
            
            units.append(Unit(
                title=unit_data['title'],
                description=unit_data['description'],
                duration=unit_data.get('duration', 'Unknown'),
                difficulty_level=unit_data.get('difficulty_level', 'Beginner'),
                topics=topics
            ))
        
        curriculum = Curriculum(
            course_title=curriculum_data['course_title'],
            description=curriculum_data['description'],
            total_duration=curriculum_data.get('total_duration', 'Unknown'),
            difficulty_level=curriculum_data.get('difficulty_level', 'Beginner'),
            units=units
        )
        
        generator = get_course_generator()
        all_notes = generator.generate_all_notes(curriculum)
        
        for note_data in all_notes:
            topic_note = models.TopicNotes(
                course_id=course_id,
                unit_title=note_data['unit_title'],
                topic_title=note_data['topic_title'],
                notes=note_data['notes']
            )
            db.add(topic_note)
        
        course = db.query(models.AIGeneratedCourse).filter(
            models.AIGeneratedCourse.id == course_id
        ).first()
        
        if course:
            course.is_generating = False
            course.notes_generated = True
            db.commit()
            
        print(f"✅ Background: Completed! Saved {len(all_notes)} notes for course {course_id}")
        
    except Exception as e:
        print(f"❌ Background error for course {course_id}: {e}")
        
        course = db.query(models.AIGeneratedCourse).filter(
            models.AIGeneratedCourse.id == course_id
        ).first()
        
        if course:
            course.is_generating = False
            course.notes_generated = False
            db.commit()
    
    finally:
        db.close()
