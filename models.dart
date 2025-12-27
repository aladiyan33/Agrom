// --- Decision Support Models ---
class DecisionInput {
  final String soilType;
  final String weatherForecast;
  final String marketData;
  final String cropHistory;

  DecisionInput({
    required this.soilType,
    required this.weatherForecast,
    required this.marketData,
    required this.cropHistory,
  });

  Map<String, dynamic> toJson() => {
        'soil_type': soilType,
        'weather_forecast': weatherForecast,
        'market_data': marketData,
        'crop_history': cropHistory,
      };
}

class DecisionOutput {
  final String cropRecommendation;
  final String fertilizerRecommendation;
  final String irrigationSchedule;
  final String harvestTimeEstimate;

  DecisionOutput({
    required this.cropRecommendation,
    required this.fertilizerRecommendation,
    required this.irrigationSchedule,
    required this.harvestTimeEstimate,
  });

  factory DecisionOutput.fromJson(Map<String, dynamic> json) => DecisionOutput(
        cropRecommendation: json['crop_recommendation'],
        fertilizerRecommendation: json['fertilizer_recommendation'],
        irrigationSchedule: json['irrigation_schedule'],
        harvestTimeEstimate: json['harvest_time_estimate'],
      );
}

// --- Diagnosis Models ---
class DiagnosisOutput {
  final String diseaseDetected;
  final double confidenceScore;
  final String suggestedTreatment;

  DiagnosisOutput({
    required this.diseaseDetected,
    required this.confidenceScore,
    required this.suggestedTreatment,
  });

  factory DiagnosisOutput.fromJson(Map<String, dynamic> json) => DiagnosisOutput(
        diseaseDetected: json['disease_detected'],
        confidenceScore: json['confidence_score'].toDouble(),
        suggestedTreatment: json['suggested_treatment'],
      );
}

// --- Prediction Models ---
class PredictionInput {
  final String cropType;
  final String plantingDate;
  final String currentGrowthStage;
  final List<double> historicalYieldData;

  PredictionInput({
    required this.cropType,
    required this.plantingDate,
    required this.currentGrowthStage,
    required this.historicalYieldData,
  });

  Map<String, dynamic> toJson() => {
        'crop_type': cropType,
        'planting_date': plantingDate,
        'current_growth_stage': currentGrowthStage,
        'historical_yield_data': historicalYieldData,
      };
}

class PredictionOutput {
  final double yieldForecast;
  final double waterNeedsNextWeek;
  final String weatherImpactSummary;

  PredictionOutput({
    required this.yieldForecast,
    required this.waterNeedsNextWeek,
    required this.weatherImpactSummary,
  });

  factory PredictionOutput.fromJson(Map<String, dynamic> json) => PredictionOutput(
        yieldForecast: json['yield_forecast'].toDouble(),
        waterNeedsNextWeek: json['water_needs_next_week'].toDouble(),
        weatherImpactSummary: json['weather_impact_summary'],
      );
}

// --- LLM Models ---
class LLMQuery {
  final String query;
  final String? context;

  LLMQuery({required this.query, this.context});

  Map<String, dynamic> toJson() => {
        'query': query,
        'context': context,
      };
}

class LLMResponse {
  final String answer;
  final String source;

  LLMResponse({required this.answer, required this.source});

  factory LLMResponse.fromJson(Map<String, dynamic> json) => LLMResponse(
        answer: json['answer'],
        source: json['source'],
      );
}
