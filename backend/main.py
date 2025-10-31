from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from database import engine
import models

# Import all route modules
from api import auth, dashboards, admin, classrooms, subjects, content, projects, events, ai

# Create tables
models.Base.metadata.create_all(bind=engine)

app = FastAPI(
    title="College Management API", 
    version="1.0.0",
    description="AI-Powered College Management System"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include routers
app.include_router(auth.router, prefix="/api", tags=["Authentication"])
app.include_router(dashboards.router, prefix="/api", tags=["Dashboards"])
app.include_router(admin.router, prefix="/api/admin", tags=["Admin Management"])
app.include_router(classrooms.router, prefix="/api/classrooms", tags=["Classroom Management"])
app.include_router(subjects.router, prefix="/api/classrooms", tags=["Subject Management"])
app.include_router(content.router, prefix="/api", tags=["Content Management"])
app.include_router(projects.router, prefix="/api/projects", tags=["Project Collaboration"])
app.include_router(events.router, prefix="/api/events", tags=["Event Management"])
app.include_router(ai.router, prefix="/api/ai", tags=["AI Features"])

@app.get("/", tags=["Root"])
def read_root():
    return {
        "message": "College Management API is running!",
        "version": "1.0.0"
    }
