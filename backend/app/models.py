from sqlalchemy import Column, Integer, String, Text, ForeignKey, JSON
from sqlalchemy.orm import relationship
from .database import Base

class User(Base):
    __tablename__ = "users"
    
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, index=True)
    email = Column(String, unique=True, index=True)
    password_hash = Column(String)
    branch = Column(String, nullable=True)
    degree = Column(String, nullable=True)
    year = Column(String, nullable=True)
    career_goal = Column(String, nullable=True)
    
    skills = relationship("UserSkill", back_populates="user")
    roadmaps = relationship("Roadmap", back_populates="user")
    chats = relationship("ChatHistory", back_populates="user")

class Skill(Base):
    __tablename__ = "skills"
    
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, unique=True, index=True)

class UserSkill(Base):
    __tablename__ = "user_skills"
    
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"))
    skill_id = Column(Integer, ForeignKey("skills.id"))
    status = Column(String) # not_started, in_progress, completed
    
    user = relationship("User", back_populates="skills")
    skill = relationship("Skill")

class Career(Base):
    __tablename__ = "careers"
    
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, unique=True, index=True)
    description = Column(Text)
    difficulty = Column(String)
    salary_range = Column(String)
    learning_time = Column(String, default="6 months")

class CareerSkill(Base):
    __tablename__ = "career_skills"
    
    id = Column(Integer, primary_key=True, index=True)
    career_id = Column(Integer, ForeignKey("careers.id"))
    skill_id = Column(Integer, ForeignKey("skills.id"))
    
    career = relationship("Career")
    skill = relationship("Skill")

class Roadmap(Base):
    __tablename__ = "roadmaps"
    
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"))
    career_id = Column(Integer, ForeignKey("careers.id"))
    roadmap_json = Column(JSON)
    
    user = relationship("User", back_populates="roadmaps")
    career = relationship("Career")

class ChatHistory(Base):
    __tablename__ = "chat_history"
    
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"))
    question = Column(Text)
    answer = Column(Text)
    
    user = relationship("User", back_populates="chats")
