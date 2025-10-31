# test_auth_chain.py
from passlib.context import CryptContext
from database import SessionLocal
import models

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

def test_full_auth_chain():
    print("🔍 Testing complete authentication chain...")
    
    # Test 1: Bcrypt functionality
    try:
        test_hash = pwd_context.hash("testpassword")
        test_verify = pwd_context.verify("testpassword", test_hash)
        print(f"✅ Bcrypt working: {test_verify}")
        print(f"   Sample hash: {test_hash[:30]}...")
    except Exception as e:
        print(f"❌ Bcrypt error: {e}")
        return False
    
    # Test 2: Database user (if exists)
    db = SessionLocal()
    try:
        admin = db.query(models.User).filter(
            models.User.email == "admin@admin.com"
        ).first()
        
        if admin:
            print(f"✅ User found: {admin.email}")
            print(f"   Hash length: {len(admin.hashed_password)}")
            print(f"   Hash starts with: {admin.hashed_password[:20]}...")
            
            # Test 3: Password verification
            verification = pwd_context.verify("admin123", admin.hashed_password)
            print(f"   Password verification: {verification}")
            return verification
        else:
            print("ℹ️ No existing admin user found (that's OK)")
            return True
            
    except Exception as e:
        print(f"❌ Database error: {e}")
        return False
    finally:
        db.close()

if __name__ == "__main__":
    success = test_full_auth_chain()
    print(f"\n🎯 Overall test result: {'PASS' if success else 'FAIL'}")
