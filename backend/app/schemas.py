from pydantic import BaseModel, EmailStr
from typing import List, Optional, Any

class UserCreate(BaseModel):
    name: str
    email: EmailStr
    password: str

class UserLogin(BaseModel):
    email: EmailStr
    password: str

class Token(BaseModel):
    access_token: str
    token_type: str

class UserProfileUpdate(BaseModel):
    branch: Optional[str] = None
    degree: Optional[str] = None
    year: Optional[str] = None
    career_goal: Optional[str] = None
    skills: Optional[List[str]] = None # List of skill names

class UserProfileResponse(BaseModel):
    id: int
    name: str
    email: str
    branch: Optional[str]
    degree: Optional[str]
    year: Optional[str]
    career_goal: Optional[str]

    class Config:
        from_attributes = True

class SkillStatusUpdate(BaseModel):
    skill_name: str
    status: str # not_started, in_progress, completed

class ChatRequest(BaseModel):
    question: str

class ChatResponse(BaseModel):
    answer: str
