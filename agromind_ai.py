import numpy as np
import pandas as pd
from sklearn.linear_model import LinearRegression
from openai import OpenAI
import os
from typing import List

# Initialize OpenAI client (will use the pre-configured OPENAI_API_KEY)
client = OpenAI()

class AgroMindAI:
    """
    A class to encapsulate the AI/ML logic for AgroMindAI.
    """

    def __init__(self):
        # Placeholder for a simple yield prediction model
        self.yield_model = LinearRegression()
        self._train_placeholder_model()
        
        # Knowledge base for LLM context
        self.knowledge_base = """
        AgroMind AI Knowledge Base for Agricultural Decision Support:
        1. **Crop Rotation**: Essential for soil health and pest control. Rotate heavy feeders (like corn) with light feeders (like legumes).
        2. **Soil Types**: Sandy soil drains quickly (needs frequent, light watering). Clay soil retains water (needs less frequent, deep watering). Loamy soil is ideal.
        3. **Fertilizer**: NPK (Nitrogen, Phosphorus, Potassium) are the primary nutrients. Nitrogen is crucial for leaf growth, Phosphorus for roots, and Potassium for flowering/fruiting.
        4. **Disease Diagnosis**: Common diseases include Late Blight (potatoes/tomatoes), Rust (wheat), and Powdery Mildew (various crops). Visual inspection and lab tests are key.
        5. **Irrigation**: Drip irrigation is the most water-efficient method. Water needs are highest during flowering and fruiting stages.
        6. **Pest Control**: Integrated Pest Management (IPM) is recommended, prioritizing biological and cultural controls before chemical treatments.
        """

    def _train_placeholder_model(self):
        """
        Trains a simple linear regression model for yield prediction based on
        historical yield data (as a proxy for various factors).
        """
        # Simple placeholder data: X is just the index (time), y is the yield
        X = np.array([1, 2, 3, 4, 5]).reshape(-1, 1)
        y = np.array([4.5, 4.8, 5.1, 5.0, 5.3])
        self.yield_model.fit(X, y)

    def get_decision_support(self, soil_type: str, weather_forecast: str, market_data: str, crop_history: str) -> dict:
        """
        Provides intelligent recommendations. This is a rule-based placeholder.
        """
        soil = soil_type.lower()
        weather = weather_forecast.lower()
        
        crop = "General crop recommendation (e.g., Corn, Wheat)"
        fertilizer = "Standard NPK blend"
        irrigation = "Sprinkler irrigation, daily"
        harvest = "Mid-September"

        if "sandy" in soil and "dry" in weather:
            crop = "Drought-resistant crops (e.g., Millet, Sorghum)"
            fertilizer = "Low-nitrogen, high-potassium blend"
            irrigation = "Drip irrigation, 3 times a week"
            harvest = "Early October"
        elif "clay" in soil and "wet" in weather:
            crop = "Rice or crops tolerant to waterlogging"
            fertilizer = "High-phosphorus blend for root development"
            irrigation = "Drainage management is critical"
            harvest = "Late September"
        elif "loamy" in soil:
            crop = "High-value crops (e.g., Specialty Vegetables)"
            fertilizer = "Balanced organic fertilizer"
            irrigation = "As needed, based on soil moisture sensors"
            harvest = "Varies by crop"

        return {
            "crop_recommendation": crop,
            "fertilizer_recommendation": fertilizer,
            "irrigation_schedule": irrigation,
            "harvest_time_estimate": harvest
        }

    def diagnose_crop_image(self, filename: str) -> dict:
        """
        Simulates image diagnosis. In a real scenario, this would call a CNN model.
        """
        filename = filename.lower()
        
        if "blight" in filename or "disease" in filename:
            disease = "Late Blight"
            confidence = 0.95
            treatment = "Apply a copper-based fungicide immediately. Ensure good air circulation."
        elif "pest" in filename or "insect" in filename:
            disease = "Aphid Infestation"
            confidence = 0.88
            treatment = "Use a natural neem oil spray or introduce ladybugs."
        elif "healthy" in filename:
            disease = "Healthy"
            confidence = 0.99
            treatment = "Continue current care routine and monitor regularly."
        else:
            disease = "Uncertain/Needs more data"
            confidence = 0.65
            treatment = "Upload a clearer image or consult a local expert."

        return {
            "disease_detected": disease,
            "confidence_score": confidence,
            "suggested_treatment": treatment
        }

    def predict_yield(self, historical_yield_data: List[float], current_growth_stage: str) -> dict:
        """
        Predicts crop yield using the placeholder linear model and simple stage logic.
        """
        if not historical_yield_data:
            return {
                "yield_forecast": 0.0,
                "water_needs_next_week": 0.0,
                "weather_impact_summary": "Insufficient historical data for prediction."
            }

        # Use the average of historical data as the baseline for the prediction
        baseline_yield = np.mean(historical_yield_data)
        
        # Simple adjustment based on growth stage (placeholder for complex model)
        stage_factor = 1.0
        water_needs = 100.0 # Baseline water needs (mm)

        if "flowering" in current_growth_stage.lower() or "fruiting" in current_growth_stage.lower():
            stage_factor = 1.15 # Higher yield potential during critical stages
            water_needs = 150.0
            weather_impact = "Critical stage. Ensure consistent water supply."
        elif "vegetative" in current_growth_stage.lower():
            stage_factor = 1.05
            water_needs = 120.0
            weather_impact = "Good growth expected with adequate nutrients."
        else:
            weather_impact = "Standard monitoring required."

        # Apply a simple adjustment to the baseline
        forecast = baseline_yield * stage_factor

        return {
            "yield_forecast": round(forecast, 2),
            "water_needs_next_week": water_needs,
            "weather_impact_summary": weather_impact
        }

    def ask_ai(self, query: str, context: str = None) -> dict:
        """
        Answers farmer questions using an LLM with a defined knowledge base.
        """
        try:
            # Combine the fixed knowledge base with any provided context
            full_context = self.knowledge_base
            if context:
                full_context += "\n\nAdditional Context:\n" + context

            prompt = f"You are an expert agricultural AI assistant named AgroMind AI. Use the following knowledge base to answer the farmer's question concisely and professionally. If the answer is not in the knowledge base, provide a general, helpful farming tip.\n\nKnowledge Base:\n{full_context}\n\nFarmer's Question: {query}"

            response = client.chat.completions.create(
                model="gpt-4.1-mini", # Using a fast, capable model
                messages=[
                    {"role": "system", "content": "You are an expert agricultural AI assistant named AgroMind AI."},
                    {"role": "user", "content": prompt}
                ],
                max_tokens=250,
                temperature=0.3
            )

            answer = response.choices[0].message.content.strip()
            return {
                "answer": answer,
                "source": "AgroMindAI Knowledge Base (LLM-Powered)"
            }
        except Exception as e:
            print(f"LLM API Error: {e}")
            return {
                "answer": "I apologize, but I am currently experiencing an issue connecting to my advanced knowledge base. Please try again later or consult a local agricultural extension office.",
                "source": "System Error"
            }

# Example usage (for testing purposes)
if __name__ == "__main__":
    ai = AgroMindAI()
    
    # Test Decision Support
    decision = ai.get_decision_support("sandy", "dry", "high demand", "corn last season")
    print("Decision Support:", decision)
    
    # Test Diagnosis
    diagnosis = ai.diagnose_crop_image("blight_leaf.jpg")
    print("Diagnosis:", diagnosis)
    
    # Test Prediction
    prediction = ai.predict_yield([5.2, 5.5, 5.1], "flowering")
    print("Prediction:", prediction)
    
    # Test LLM
    llm_answer = ai.ask_ai("What is the best way to manage pests in my tomato field?")
    print("LLM Answer:", llm_answer)
