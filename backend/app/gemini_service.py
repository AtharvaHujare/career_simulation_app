import os
import json
from google import genai
from google.genai import types
from .config import settings

# Initialize the client once
_client = None

def _get_client():
    global _client
    if _client is None and settings.GEMINI_API_KEY:
        _client = genai.Client(api_key=settings.GEMINI_API_KEY)
    return _client

MODEL = "gemini-2.5-flash"

def generate_roadmap(career_goal: str, current_skills: list) -> dict:
    client = _get_client()
    if not client:
        # Mock Response Generator
        return {
            "Month 1": f"Foundations for {career_goal}",
            "Month 2": f"Core skills building. Focus on bridging gap from {', '.join(current_skills) if current_skills else 'basics'}.",
            "Month 3": "Intermediate Concepts & Tools",
            "Month 4": "Advanced topics and Architecture",
            "Month 5": "Portfolio Projects",
            "Month 6": "Interview Prep & Internships"
        }
    
    try:
        prompt = f"""
        Act as a Career Mentor. The user wants to become a {career_goal}.
        Their current skills are: {', '.join(current_skills)}.
        Generate a 6-month learning roadmap for them.
        Return ONLY a JSON object where keys are 'Month 1', 'Month 2', etc., and values are short descriptions of what to learn.
        """
        response = client.models.generate_content(
            model=MODEL,
            contents=prompt
        )
        # Clean potential markdown wrapping
        text = response.text.replace('```json', '').replace('```', '').strip()
        return json.loads(text)
    except Exception as e:
        print(f"Error generating roadmap: {e}")
        return {"Error": "Failed to generate roadmap from API. Try again later."}

def chat_mentor(user_context: str, question: str, history: list = None) -> str:
    client = _get_client()
    if not client:
        # Mock Response
        return f"[Mock Mentor] That's a great question about {question}. Since you are aiming to be a {user_context}, I recommend focusing on building practical projects first!"
        
    try:
        prompt = f"You are an AI Career Mentor. Context: The user is aiming to be a {user_context}.\nUser asks: {question}\nProvide a concise, helpful response."
        response = client.models.generate_content(
            model=MODEL,
            contents=prompt
        )
        return response.text
    except Exception as e:
        print(f"Error in chat: {e}")
        return "I am currently unavailable. Please try again later."
