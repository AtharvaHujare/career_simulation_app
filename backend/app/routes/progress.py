from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from .. import models, schemas, auth
from ..database import get_db

router = APIRouter()

@router.get("/")
def get_progress(
    db: Session = Depends(get_db),
    current_user: models.User = Depends(auth.get_current_user)
):
    user_skills = db.query(models.Skill.name, models.UserSkill.status).join(
        models.UserSkill, models.Skill.id == models.UserSkill.skill_id
    ).filter(models.UserSkill.user_id == current_user.id).all()
    
    return [{"skill": s[0], "status": s[1]} for s in user_skills]

@router.put("/update")
def update_progress(
    progress_update: schemas.SkillStatusUpdate,
    db: Session = Depends(get_db),
    current_user: models.User = Depends(auth.get_current_user)
):
    skill = db.query(models.Skill).filter(models.Skill.name == progress_update.skill_name).first()
    if not skill:
        raise HTTPException(status_code=404, detail="Skill not found")
        
    user_skill = db.query(models.UserSkill).filter(
        models.UserSkill.user_id == current_user.id,
        models.UserSkill.skill_id == skill.id
    ).first()
    
    if user_skill:
        user_skill.status = progress_update.status
    else:
        user_skill = models.UserSkill(
            user_id=current_user.id,
            skill_id=skill.id,
            status=progress_update.status
        )
        db.add(user_skill)
        
    db.commit()
    return {"message": "Progress updated successfully"}
