from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from .. import models, auth
from ..database import get_db

router = APIRouter()

@router.get("/{career_id}")
def analyze_skill_gap(
    career_id: int, 
    db: Session = Depends(get_db), 
    current_user: models.User = Depends(auth.get_current_user)
):
    # Get required skills for career
    career = db.query(models.Career).filter(models.Career.id == career_id).first()
    if not career:
        raise HTTPException(status_code=404, detail="Career not found")
        
    required_skills = db.query(models.Skill).join(
        models.CareerSkill
    ).filter(models.CareerSkill.career_id == career_id).all()
    required_names = [s.name for s in required_skills]
    
    # Get user completed skills
    user_skills = db.query(models.Skill, models.UserSkill.status).join(
        models.UserSkill, models.Skill.id == models.UserSkill.skill_id
    ).filter(models.UserSkill.user_id == current_user.id).all()
    
    user_skill_dict = {s.name: status for s, status in user_skills}
    
    completed_skills = []
    missing_skills = []
    
    for req in required_names:
        status = user_skill_dict.get(req, "not_started")
        if status == "completed":
            completed_skills.append(req)
        else:
            missing_skills.append(req)
            
    # Calculate Readiness Score
    total_required = len(required_names)
    completed_count = len(completed_skills)
    
    if total_required > 0:
        skill_completion_percentage = (completed_count / total_required) * 100
        # Formula: 70% skills, 20% projects, 10% certs
        # We only calculate the skill portion for now
        readiness_score = int(skill_completion_percentage * 0.70)
    else:
        readiness_score = 0
        
    next_skill = missing_skills[0] if missing_skills else None
    
    return {
        "career_id": career.id,
        "career_name": career.name,
        "completed_skills": completed_skills,
        "missing_skills": missing_skills,
        "progress_percentage": int(skill_completion_percentage) if total_required > 0 else 0,
        "readiness_score": readiness_score,
        "recommended_next_skill": next_skill
    }
