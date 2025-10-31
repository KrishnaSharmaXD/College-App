# backend/create_fresh_admin.py
from passlib.context import CryptContext
from database import SessionLocal, engine, Base
import models

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

def create_admin():
    # Create all tables
    Base.metadata.create_all(bind=engine)
    
    db = SessionLocal()
    try:
        # Clear existing admin if any
        db.query(models.User).filter(models.User.email == "admin@admin.com").delete()
        
        # Create new admin
        admin = models.User(
            email="admin@admin.com",
            hashed_password=pwd_context.hash("admin123"),
            full_name="System Administrator",
            role="admin",
            enrollment_number="ADMIN001",
            phone_number="1234567890"
        )
        
        db.add(admin)
        db.commit()
        
        print("✅ Fresh admin created in correct database!")
        print(f"   Email: {admin.email}")
        print(f"   Role: {admin.role}")
        
        # Verify it exists
        check = db.query(models.User).filter(models.User.email == "admin@admin.com").first()
        print(f"   Verification: {check.email if check else 'Not found'}")
        
    except Exception as e:
        print(f"❌ Error: {e}")
        db.rollback()
    finally:
        db.close()

if __name__ == "__main__":
    create_admin()
