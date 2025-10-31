# fix_admin_password.py
from sqlalchemy.orm import Session
from passlib.context import CryptContext
from database import SessionLocal
import models

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

def fix_admin_password():
    db = SessionLocal()
    try:
        admin = db.query(models.User).filter(
            models.User.email == "admin@admin.com"
        ).first()
        
        if admin:
            # Re-hash the password with working bcrypt
            admin.hashed_password = pwd_context.hash("admin123")
            db.commit()
            print("✅ Admin password fixed!")
        else:
            print("❌ Admin not found")
    finally:
        db.close()

if __name__ == "__main__":
    fix_admin_password()
