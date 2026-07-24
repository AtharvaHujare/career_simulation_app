from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from .. import models, schemas, auth
from ..database import get_db

router = APIRouter()

@router.get("/", response_model=schemas.UserProfileResponse)
def get_profile(current_user: models.User = Depends(auth.get_current_user)):
    return current_user

@router.put("/", response_model=schemas.UserProfileResponse)
def update_profile(
    profile_data: schemas.UserProfileUpdate,
    db: Session = Depends(get_db),
    current_user: models.User = Depends(auth.get_current_user)
):
    if profile_data.branch is not None:
        current_user.branch = profile_data.branch
    if profile_data.degree is not None:
        current_user.degree = profile_data.degree
    if profile_data.year is not None:
        current_user.year = profile_data.year
    if profile_data.career_goal is not None:
        current_user.career_goal = profile_data.career_goal

    # Update skills
    if profile_data.skills is not None:
        # Clear existing
        db.query(models.UserSkill).filter(models.UserSkill.user_id == current_user.id).delete()
        for skill_name in profile_data.skills:
            skill = db.query(models.Skill).filter(models.Skill.name == skill_name).first()
            if not skill:
                # auto create skill if not exists
                skill = models.Skill(name=skill_name)
                db.add(skill)
                db.commit()
                db.refresh(skill)
            
            user_skill = models.UserSkill(
                user_id=current_user.id,
                skill_id=skill.id,
                status="not_started"
            )
            db.add(user_skill)
            
    db.commit()
    db.refresh(current_user)
    return current_user
