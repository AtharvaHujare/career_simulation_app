from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from .database import engine, Base
from .routes import auth, profile, careers, analysis, roadmap, chat, progress

# Create database tables
Base.metadata.create_all(bind=engine)

app = FastAPI(title="Career Simulation Engine API")

# Setup CORS for mobile and web
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth.router, prefix="/auth", tags=["auth"])
app.include_router(profile.router, prefix="/profile", tags=["profile"])
app.include_router(careers.router, prefix="/careers", tags=["careers"])
app.include_router(analysis.router, prefix="/analysis", tags=["analysis"])
app.include_router(roadmap.router, prefix="/roadmap", tags=["roadmap"])
app.include_router(chat.router, prefix="/chat", tags=["chat"])
app.include_router(progress.router, prefix="/progress", tags=["progress"])

@app.get("/")
def root():
    return {"message": "Career Simulation API is running"}
