from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from .. import models, schemas, auth
from ..database import get_db
from ..gemini_service import chat_mentor

router = APIRouter()

@router.post("/", response_model=schemas.ChatResponse)
def ask_mentor(
    request: schemas.ChatRequest,
    db: Session = Depends(get_db),
    current_user: models.User = Depends(auth.get_current_user)
):
    user_context = current_user.career_goal if current_user.career_goal else "Student"
    
    # Optional: fetch previous chat history to pass to gemini
    # history = db.query(models.ChatHistory).filter(models.ChatHistory.user_id == current_user.id).all()
    
    answer = chat_mentor(user_context=user_context, question=request.question)
    
    chat_log = models.ChatHistory(
        user_id=current_user.id,
        question=request.question,
        answer=answer
    )
    db.add(chat_log)
    db.commit()
    
    return {"answer": answer}
