import 'package:flutter/foundation.dart';

class HealthProfile {
  // Added a property for the user's name
  final String user;
  final int age;
  final List<String> conditions;
  final String activityLevel;
  final String smokingStatus;
  final String occupation;
  final bool isPregnant;

  HealthProfile({
    // Made 'user' a required parameter
    required this.user,
    required this.age,
    this.conditions = const [],
    required this.activityLevel,
    this.smokingStatus = 'never',
    this.occupation = 'indoor',
    this.isPregnant = false,
  });

  // --- General Health Factor Data (Illustrative/Conceptual) ---

  // Illustrative Health Condition Severity Factors (higher value = higher baseline risk contribution)
  // These values represent an increased sensitivity/vulnerability to air quality effects.
  static const Map<String, double> _conditionSeverityFactors = {
    "asthma": 0.65,
    "chronic obstructive pulmonary disease (COPD)": 0.75,
    "heart disease": 0.60,
    "diabetes": 0.35,
    "allergies": 0.25,
    "chronic bronchitis": 0.55,
    "emphysema": 0.70,
    "high blood pressure": 0.30,
    "lung cancer": 0.80,
    "immunodeficiency": 0.45,
    "cystic fibrosis": 0.85,
    "arrhythmia": 0.50,
    "stroke history": 0.40,
    "pneumonia": 0.55,
  };

  // Occupation Exposure Factors (higher value = higher typical exposure/risk)
  static const Map<String, double> _occupationExposureFactors = {
    "indoor": 0.0, // Low baseline exposure
    "outdoor": 0.35, // General outdoor worker
    "construction": 0.45, // High exposure to particulates
    "transportation": 0.40, // High exposure to vehicle emissions
    "healthcare": 0.15, // Moderate/low (often indoors, but public-facing)
    "agriculture": 0.50, // High exposure to dust/pesticides/outdoor pollutants
  };

  // Smoking Status Vulnerability Factors (higher value = higher vulnerability to respiratory irritants)
  static const Map<String, double> _smokingVulnerabilityFactors = {
    "never": 0.0,
    "former": 0.25,
    "current": 0.55,
  };

  // Activity Level Modifiers (higher value = greater air intake/exposure during activity)
  static const Map<String, double> _activityLevelExposureModifiers = {
    "sedentary": 0.9, // Reduced exposure from low air intake
    "moderate": 1.0, // Baseline exposure
    "active": 1.2, // Increased exposure from higher air intake
    "athlete": 1.4, // Significantly increased exposure
  };

  // --- Public Getters ---

  static List<String> getConditionsList() {
    return _conditionSeverityFactors.keys.toList();
  }

  static List<String> getOccupationTypes() {
    return _occupationExposureFactors.keys.toList();
  }

  static List<String> getSmokingStatusOptions() {
    return _smokingVulnerabilityFactors.keys.toList();
  }

  static List<String> getActivityLevels() {
    return _activityLevelExposureModifiers.keys.toList();
  }

  // --- Core Calculation Logic ---

  /// Calculates a Health Risk Index (0-100) based on profile factors and AQI.
  /// The index represents the personal risk level relative to the general population.
  int calculateHealthRiskIndex(int aqi) {
    // 1. Start with a baseline risk based on the current AQI.
    double riskScore = _calculateAqiBaselineRisk(aqi);

    // 2. Adjust baseline risk by age-related vulnerability. (Multiplier)
    riskScore *= _calculateAgeVulnerabilityMultiplier();

    // 3. Add cumulative risk from existing health conditions. (Additive)
    riskScore += _calculateConditionsCumulativeRisk();

    // 4. Adjust by activity level, which affects exposure/air intake. (Multiplier)
    riskScore *=
        _activityLevelExposureModifiers[activityLevel.toLowerCase()] ?? 1.0;

    // 5. Add risk factors from smoking status. (Additive)
    riskScore +=
        _smokingVulnerabilityFactors[smokingStatus.toLowerCase()] ?? 0.0;

    // 6. Add risk factors from occupational exposure. (Additive)
    riskScore += _occupationExposureFactors[occupation.toLowerCase()] ?? 0.0;

    // 7. Add specific vulnerability for pregnancy. (Additive)
    if (isPregnant) {
      // General recognized increased vulnerability for pregnant individuals
      riskScore += 0.25;
    }

    // Convert the normalized score (e.g., 0.0 to ~3.0+) into a percentage index (0-100).
    // The clamp limits the output to a standard range.
    return (riskScore * 100).clamp(0, 100).round();
  }

  /// Establishes the initial risk score based on AQI (Illustrative mapping).
  double _calculateAqiBaselineRisk(int aqi) {
    // These values are normalized to be small multipliers that are then heavily
    // influenced by the user's specific risk factors.
    if (aqi <= 50) return 0.1; // Good
    if (aqi <= 100) return 0.3; // Moderate
    if (aqi <= 150)
      return 0.5; // Unhealthy for Sensitive Groups (Higher base risk)
    if (aqi <= 200) return 0.7; // Unhealthy
    if (aqi <= 300) return 0.85; // Very Unhealthy
    return 1.0; // Hazardous
  }

  /// Calculates a multiplier for age-related vulnerability.
  double _calculateAgeVulnerabilityMultiplier() {
    // Children and older adults are generally more vulnerable.
    if (age <= 12) return 1.6; // Youngest are most vulnerable
    if (age <= 18) return 1.3;
    if (age >= 65) return 1.7; // Oldest are most vulnerable
    if (age >= 55) return 1.4;
    return 1.0; // Baseline for general adult population
  }

  /// Calculates the total additive risk from pre-existing conditions.
  double _calculateConditionsCumulativeRisk() {
    double conditionsRisk = 0.0;
    for (var condition in conditions) {
      // Sum the severity factors for all conditions.
      conditionsRisk +=
          _conditionSeverityFactors[condition.toLowerCase()] ?? 0.0;
    }
    // Capping the total cumulative risk to prevent single-factor dominance.
    return conditionsRisk.clamp(0.0, 2.0);
  }

  // --- Recommendation Logic (Remains similar, based on riskIndex and AQI) ---

  Map<String, String> generateRecommendations(int aqi) {
    final int riskIndex = calculateHealthRiskIndex(aqi);
    final String aqiStatus = _getAqiStatus(aqi);
    Map<String, String> recommendations = {};
    recommendations['general'] = _getGeneralRecommendations(aqi, aqiStatus);
    recommendations['activity'] = _getActivityRecommendations(riskIndex, aqi);
    recommendations['health'] = _getHealthSpecificRecommendations(aqi);
    recommendations['protection'] = _getProtectionRecommendations(riskIndex);
    return recommendations;
  }

  String _getAqiStatus(int aqi) {
    if (aqi <= 50) return "Good";
    if (aqi <= 100) return "Moderate";
    if (aqi <= 150) return "Unhealthy for Sensitive Groups";
    if (aqi <= 200) return "Unhealthy";
    if (aqi <= 300) return "Very Unhealthy";
    return "Hazardous";
  }

  String _getGeneralRecommendations(int aqi, String aqiStatus) {
    if (aqi <= 50) {
      return "Air quality is satisfactory. Enjoy your normal activities.";
    } else if (aqi <= 100) {
      return "Air quality is acceptable. Unusually sensitive people should consider reducing prolonged or heavy exertion.";
    } else if (aqi <= 150) {
      return "Members of sensitive groups may experience health effects. The general public is less likely to be affected.";
    } else if (aqi <= 200) {
      return "Everyone may begin to experience health effects. Members of sensitive groups may experience more serious health effects.";
    } else if (aqi <= 300) {
      return "Health alert: everyone may experience more serious health effects.";
    } else {
      return "Health warning of emergency conditions: the entire population is more likely to be affected.";
    }
  }

  String _getActivityRecommendations(int riskIndex, int aqi) {
    // Recommendations scale based on personalized risk index
    if (riskIndex <= 30) {
      return "You can continue all normal outdoor activities.";
    } else if (riskIndex <= 60) {
      return "Consider reducing prolonged or strenuous outdoor activities. Take more breaks during exercise.";
    } else {
      return "Avoid all strenuous outdoor activities. Move workouts indoors if possible.";
    }
  }

  String _getHealthSpecificRecommendations(int aqi) {
    List<String> specificRecommendations = [];
    // Condition-specific advice based on general guidelines
    if (conditions.map((c) => c.toLowerCase()).contains("asthma") &&
        aqi > 100) {
      specificRecommendations.add(
        "Keep your rescue inhaler accessible. Consider pre-medicating before outdoor activities.",
      );
    }
    if (conditions
            .map((c) => c.toLowerCase())
            .contains("chronic obstructive pulmonary disease (copd)") &&
        aqi > 100) {
      specificRecommendations.add(
        "Ensure you have your medications readily available. Limit time outdoors.",
      );
    }
    if (conditions.map((c) => c.toLowerCase()).contains("heart disease") &&
        aqi > 150) {
      specificRecommendations.add(
        "Monitor for symptoms like chest pain or shortness of breath. Avoid strenuous activity.",
      );
    }
    // Age and pregnancy specific advice
    if (isPregnant && aqi > 100) {
      specificRecommendations.add(
        "Limit outdoor exposure as air pollution can affect fetal development.",
      );
    }
    if (age >= 65 && aqi > 100) {
      specificRecommendations.add(
        "Older adults are more vulnerable to air pollution. Limit time outdoors.",
      );
    }
    if (age <= 12 && aqi > 100) {
      specificRecommendations.add(
        "Children's developing lungs are more vulnerable. Limit outdoor playtime.",
      );
    }
    return specificRecommendations.isNotEmpty
        ? specificRecommendations.join(' ')
        : "No specific health warnings based on your profile.";
  }

  String _getProtectionRecommendations(int riskIndex) {
    // Protection recommendations scale based on personalized risk index
    if (riskIndex <= 30) {
      return "No special protective measures needed at this time.";
    } else if (riskIndex <= 60) {
      return "Consider wearing an N95 mask if spending extended time outdoors. Use air purifiers at home.";
    } else {
      return "Wear an N95 or better mask when outdoors. Use high-efficiency air purifiers at home and keep windows closed.";
    }
  }

  // --- Utility Methods (copyWith, toString, toMap, fromMap, operator ==, hashCode) ---

  HealthProfile copyWith({
    String? user,
    int? age,
    List<String>? conditions,
    String? activityLevel,
    String? smokingStatus,
    String? occupation,
    bool? isPregnant,
  }) {
    return HealthProfile(
      user: user ?? this.user,
      age: age ?? this.age,
      conditions: conditions ?? this.conditions,
      activityLevel: activityLevel ?? this.activityLevel,
      smokingStatus: smokingStatus ?? this.smokingStatus,
      occupation: occupation ?? this.occupation,
      isPregnant: isPregnant ?? this.isPregnant,
    );
  }

  @override
  String toString() {
    return 'HealthProfile(user: $user, age: $age, conditions: $conditions, activityLevel: $activityLevel, smokingStatus: $smokingStatus, occupation: $occupation, isPregnant: $isPregnant)';
  }

  Map<String, dynamic> toMap() {
    return {
      'user': user,
      'age': age,
      'conditions': conditions,
      'activityLevel': activityLevel,
      'smokingStatus': smokingStatus,
      'occupation': occupation,
      'isPregnant': isPregnant,
    };
  }

  factory HealthProfile.fromMap(Map<String, dynamic> map) {
    return HealthProfile(
      user: map['user'] as String,
      age: map['age'] as int,
      conditions: List<String>.from(map['conditions']),
      activityLevel: map['activityLevel'] as String,
      smokingStatus: map['smokingStatus'] as String,
      occupation: map['occupation'] as String,
      isPregnant: map['isPregnant'] as bool,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HealthProfile &&
        other.user == user &&
        other.age == age &&
        listEquals(other.conditions, conditions) &&
        other.activityLevel == activityLevel &&
        other.smokingStatus == smokingStatus &&
        other.occupation == occupation &&
        other.isPregnant == isPregnant;
  }

  @override
  int get hashCode {
    return user.hashCode ^
        age.hashCode ^
        conditions.hashCode ^
        activityLevel.hashCode ^
        smokingStatus.hashCode ^
        occupation.hashCode ^
        isPregnant.hashCode;
  }
}
