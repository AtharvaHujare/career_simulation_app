from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from .. import models, auth
from ..database import get_db

router = APIRouter()

@router.get("/")
def get_careers(db: Session = Depends(get_db)):
    careers = db.query(models.Career).all()
    return careers

@router.get("/{career_id}")
def get_career(career_id: int, db: Session = Depends(get_db)):
    career = db.query(models.Career).filter(models.Career.id == career_id).first()
    if not career:
        raise HTTPException(status_code=404, detail="Career not found")
        
    required_skills = db.query(models.Skill).join(
        models.CareerSkill
    ).filter(models.CareerSkill.career_id == career_id).all()
    
    return {
        "id": career.id,
        "name": career.name,
        "description": career.description,
        "difficulty": career.difficulty,
        "salary_range": career.salary_range,
        "learning_time": career.learning_time,
        "required_skills": [skill.name for skill in required_skills]
    }
