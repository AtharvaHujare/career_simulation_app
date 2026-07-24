from app.database import SessionLocal, Base, engine
from app.models import Career, Skill, CareerSkill
import time

def seed_database():
    # Ensure tables are created
    Base.metadata.create_all(bind=engine)
    
    db = SessionLocal()
    
    try:
        # Define base skills
        base_skills = [
            "Python", "Java", "C++", "SQL", "HTML", "CSS", "JavaScript", 
            "Git", "Docker", "FastAPI", "React", "AWS", "Machine Learning", 
            "Data Structures", "Cybersecurity Basics", "Agile Management"
        ]
        
        skill_objects = {}
        for skill_name in base_skills:
            skill = db.query(Skill).filter(Skill.name == skill_name).first()
            if not skill:
                skill = Skill(name=skill_name)
                db.add(skill)
                db.commit()
                db.refresh(skill)
            skill_objects[skill_name] = skill

        # Define Careers and required skills
        careers_data = [
            {
                "name": "Backend Developer",
                "description": "Design and build robust server-side applications, APIs, and database architectures.",
                "difficulty": "Medium",
                "salary_range": "$80k - $150k",
                "learning_time": "6 months",
                "skills": ["Python", "SQL", "FastAPI", "Git", "Docker", "AWS"]
            },
            {
                "name": "Full Stack Developer",
                "description": "Handle both front-end user interfaces and back-end logic for complete web applications.",
                "difficulty": "Hard",
                "salary_range": "$90k - $160k",
                "learning_time": "8 months",
                "skills": ["HTML", "CSS", "JavaScript", "React", "Python", "SQL", "Git"]
            },
            {
                "name": "AI Engineer",
                "description": "Develop and deploy machine learning models and AI-driven solutions.",
                "difficulty": "Hard",
                "salary_range": "$110k - $200k+",
                "learning_time": "9 months",
                "skills": ["Python", "SQL", "Machine Learning", "Data Structures", "AWS"]
            },
            {
                "name": "Data Engineer",
                "description": "Build pipelines to collect, store, and process massive datasets.",
                "difficulty": "Medium-Hard",
                "salary_range": "$100k - $170k",
                "learning_time": "7 months",
                "skills": ["Python", "SQL", "Docker", "AWS", "Java"]
            },
            {
                "name": "Cloud Engineer",
                "description": "Design and manage scalable cloud infrastructures.",
                "difficulty": "Medium",
                "salary_range": "$95k - $160k",
                "learning_time": "6 months",
                "skills": ["Python", "Docker", "AWS", "Git"]
            },
            {
                "name": "Cybersecurity Engineer",
                "description": "Protect networks and systems from digital attacks and threats.",
                "difficulty": "Hard",
                "salary_range": "$100k - $180k",
                "learning_time": "8 months",
                "skills": ["Python", "C++", "Cybersecurity Basics", "Docker", "Git"]
            },
            {
                "name": "Product Manager",
                "description": "Guide the success of a product and lead the cross-functional team.",
                "difficulty": "Medium",
                "salary_range": "$90k - $160k",
                "learning_time": "5 months",
                "skills": ["Agile Management", "Data Structures", "SQL"]
            }
        ]
        
        for data in careers_data:
            career = db.query(Career).filter(Career.name == data["name"]).first()
            if not career:
                career = Career(
                    name=data["name"],
                    description=data["description"],
                    difficulty=data["difficulty"],
                    salary_range=data["salary_range"],
                    learning_time=data["learning_time"]
                )
                db.add(career)
                db.commit()
                db.refresh(career)
                
                # Link skills
                for s_name in data["skills"]:
                    if s_name in skill_objects:
                        cs = CareerSkill(career_id=career.id, skill_id=skill_objects[s_name].id)
                        db.add(cs)
                db.commit()
                
        print("Database seeded successfully with Careers and Skills!")
    except Exception as e:
        print(f"Error seeding database: {e}")
        db.rollback()
    finally:
        db.close()

if __name__ == "__main__":
    seed_database()
