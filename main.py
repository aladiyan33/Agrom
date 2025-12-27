from fastapi import FastAPI, File, UploadFile, HTTPException
from pydantic import BaseModel
from typing import List
import shutil
import os

# Import the core AI logic
from .agromind_ai import AgroMindAI

# Initialize the AI core
ai_core = AgroMindAI()

app = FastAPI(
    title="AgroMindAI Backend API",
    description="API for AI-powered agricultural decision support and crop monitoring.",
    version="1.0.0"
)

# --- Models for Request/Response (Kept for FastAPI validation) ---

class DecisionInput(BaseModel):
    soil_type: str
    weather_forecast: str
    market_data: str
    crop_history: str

class DecisionOutput(BaseModel):
    crop_recommendation: str
    fertilizer_recommendation: str
    irrigation_schedule: str
    harvest_time_estimate: str

class DiagnosisOutput(BaseModel):
    disease_detected: str
    confidence_score: float
    suggested_treatment: str

class PredictionInput(BaseModel):
    crop_type: str
    planting_date: str
    current_growth_stage: str
    historical_yield_data: List[float]

class PredictionOutput(BaseModel):
    yield_forecast: float
    water_needs_next_week: float
    weather_impact_summary: str

class LLMQuery(BaseModel):
    query: str
    context: str = None

class LLMResponse(BaseModel):
    answer: str
    source: str = "AgroMindAI Knowledge Base"

# --- Endpoints ---

@app.get("/")
async def root():
    return {"message": "Welcome to AgroMindAI API. Visit /docs for documentation."}

@app.post("/decision_support", response_model=DecisionOutput, tags=["Decision Support"])
async def get_decision_support(input: DecisionInput):
    """
    Provides intelligent recommendations for crop choice, resource use, and harvest time.
    """
    result = ai_core.get_decision_support(
        soil_type=input.soil_type,
        weather_forecast=input.weather_forecast,
        market_data=input.market_data,
        crop_history=input.crop_history
    )
    return DecisionOutput(**result)

@app.post("/diagnose_crop_image", response_model=DiagnosisOutput, tags=["Crop Monitoring"])
async def diagnose_crop_image(file: UploadFile = File(...)):
    """
    Analyzes an uploaded image of a crop leaf or field to detect diseases or pests.
    """
    # In a real application, the file would be saved and passed to a model (e.g., a CNN)
    # For this demonstration, we only need the filename for the simulated diagnosis.
    
    # Optional: Save the file temporarily if needed for a real model
    # with open(f"/tmp/{file.filename}", "wb") as buffer:
    #     shutil.copyfileobj(file.file, buffer)
        
    result = ai_core.diagnose_crop_image(file.filename)
    
    return DiagnosisOutput(**result)

@app.post("/predict_yield", response_model=PredictionOutput, tags=["Predictive Insights"])
async def predict_yield(input: PredictionInput):
    """
    Predicts crop yield and resource needs based on various factors.
    """
    result = ai_core.predict_yield(
        historical_yield_data=input.historical_yield_data,
        current_growth_stage=input.current_growth_stage
    )
    return PredictionOutput(**result)

@app.post("/ask_ai", response_model=LLMResponse, tags=["Context-Aware Interface"])
async def ask_ai(input: LLMQuery):
    """
    Answers farmer questions using a context-aware LLM.
    """
    result = ai_core.ask_ai(
        query=input.query,
        context=input.context
    )
    return LLMResponse(**result)
