import os
from fastapi import FastAPI
from pydantic import BaseModel
from fastapi.middleware.cors import CORSMiddleware
from huggingface_hub import InferenceClient

app = FastAPI()

# ---- CORS ----
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # replace with your Flutter app URL in production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ---- Hugging Face client ----
# ---- AI Insights ----
HF_API_KEY = os.getenv("HF_API_KEY")
client = InferenceClient(token=HF_API_KEY)
HF_MODEL = "mistralai/Mistral-7B-Instruct-v0.3"


client = InferenceClient(token=HF_API_KEY)
HF_MODEL = "mistralai/Mistral-7B-Instruct-v0.3"

# ---- Request model ----
class PersonalityInput(BaseModel):
    answers: dict


def get_ai_insights(scores):
    prompt = f"""
You are an expert psychologist. The user has these Big Five personality scores:
{scores}

Provide insights including strengths, weaknesses, career recommendations, relationship advice, and self-improvement tips.
Output in readable text (paragraphs or bullets). Only provide the insights.
"""
    try:
        output = client.text_generation(
            model=HF_MODEL,
            prompt=prompt,
        )

        if isinstance(output, list) and len(output) > 0:
            return output[0].get("generated_text", "AI did not return any insights.")
        else:
            return "AI could not generate insights. Try again later."
    except Exception as e:
        print("HF API Error:", e)
        return "AI could not generate insights. Try again later."



# ---- API route ----
@app.post("/predict")
def predict_personality(data: PersonalityInput):
    scores = data.answers
    insights_text = get_ai_insights(scores)
    print("SCORES:", scores)
    print("INSIGHTS_TEXT:", insights_text[:200])
    return {"scores": scores, "insights_text": insights_text}





# Run: python -m uvicorn main:app --reload
