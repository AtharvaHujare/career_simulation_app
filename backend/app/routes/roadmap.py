from fastapi import APIRouter, Depends, HTTPException
from fastapi.responses import StreamingResponse
from sqlalchemy.orm import Session
from .. import models, auth
from ..database import get_db
from ..gemini_service import generate_roadmap
from ..pdf_service import generate_career_report_pdf

router = APIRouter()

@router.post("/generate")
def create_roadmap(
    db: Session = Depends(get_db), 
    current_user: models.User = Depends(auth.get_current_user)
):
    if not current_user.career_goal:
        raise HTTPException(status_code=400, detail="Career goal is not set in profile")
        
    career = db.query(models.Career).filter(models.Career.name == current_user.career_goal).first()
    career_id = career.id if career else None
    
    # Get user skills
    user_skills = db.query(models.Skill.name).join(
        models.UserSkill, models.Skill.id == models.UserSkill.skill_id
    ).filter(models.UserSkill.user_id == current_user.id).all()
    current_skills = [s[0] for s in user_skills]
    
    roadmap_data = generate_roadmap(current_user.career_goal, current_skills)
    
    # Save to db
    db_roadmap = db.query(models.Roadmap).filter(models.Roadmap.user_id == current_user.id).first()
    if db_roadmap:
        db_roadmap.roadmap_json = roadmap_data
        if career_id:
            db_roadmap.career_id = career_id
    else:
        db_roadmap = models.Roadmap(
            user_id=current_user.id,
            career_id=career_id,
            roadmap_json=roadmap_data
        )
        db.add(db_roadmap)
        
    db.commit()
    db.refresh(db_roadmap)
    
    return db_roadmap

@router.get("/")
def get_roadmap(
    db: Session = Depends(get_db), 
    current_user: models.User = Depends(auth.get_current_user)
):
    db_roadmap = db.query(models.Roadmap).filter(models.Roadmap.user_id == current_user.id).first()
    if not db_roadmap:
        raise HTTPException(status_code=404, detail="Roadmap not found")
    return db_roadmap

@router.get("/pdf")
def download_roadmap_pdf(
    db: Session = Depends(get_db), 
    current_user: models.User = Depends(auth.get_current_user)
):
    db_roadmap = db.query(models.Roadmap).filter(models.Roadmap.user_id == current_user.id).first()
    roadmap_data = db_roadmap.roadmap_json if db_roadmap else None
    
    # Simple readiness score for PDF
    readiness_score = 0
    if current_user.career_goal:
        career = db.query(models.Career).filter(models.Career.name == current_user.career_goal).first()
        if career:
            req_skills = db.query(models.CareerSkill).filter(models.CareerSkill.career_id == career.id).count()
            completed = db.query(models.UserSkill).filter(
                models.UserSkill.user_id == current_user.id,
                models.UserSkill.status == "completed"
            ).count()
            if req_skills > 0:
                readiness_score = int(((completed / req_skills) * 100) * 0.7)
    
    user_data = {
        "name": current_user.name,
        "career_goal": current_user.career_goal
    }
    
    pdf_buffer = generate_career_report_pdf(user_data, roadmap_data, readiness_score)
    
    return StreamingResponse(
        pdf_buffer, 
        media_type="application/pdf",
        headers={"Content-Disposition": f"attachment; filename={current_user.name.lower().replace(' ', '_')}_roadmap.pdf"}
    )
