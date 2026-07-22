enum HealthLevel { green, yellow, red, unknown }

class NutritionValue {
  const NutritionValue({
    required this.label,
    required this.value,
    required this.unit,
    this.basisType,
    this.isWarning = false,
  });
  final String label;
  final num? value;
  final String unit;
  final String? basisType;
  final bool isWarning;
}

class AdditiveDetail {
  const AdditiveDetail({
    required this.code,
    required this.name,
    required this.description,
    required this.concernLevel,
  });

  final String code;
  final String name;
  final String description;
  final String concernLevel;
}

class IngredientDetail {
  const IngredientDetail({
    required this.rawName,
    this.id,
    this.canonicalName,
    this.nameVi,
    this.eNumber,
    this.purpose,
    this.attentionLevel,
    this.confidence,
  });

  final String rawName;
  final String? id;
  final String? canonicalName;
  final String? nameVi;
  final String? eNumber;
  final String? purpose;
  final String? attentionLevel;
  final num? confidence;
}

class AnalysisResult {
  const AnalysisResult({
    required this.productName,
    required this.score,
    required this.level,
    required this.warning,
    required this.advice,
    required this.nutrition,
    required this.additives,
    this.productId,
    this.barcode,
    this.brand,
    this.imageUrl,
    this.servingReference,
    this.ingredients,
    this.ingredientDetails = const [],
    this.additiveDetails = const [],
    this.savedToDatabase = false,
    this.imagePath,
    this.scanSessionId,
    this.statusLabel,
    this.confidence,
    this.findings = const [],
    this.missingFields = const [],
    this.disclaimer,
  });
  final String productName;
  final int score;
  final HealthLevel level;
  final String warning;
  final String advice;
  final List<NutritionValue> nutrition;
  final List<String> additives;
  final String? productId;
  final String? barcode;
  final String? brand;
  final String? imageUrl;
  final String? servingReference;
  final String? ingredients;
  final List<IngredientDetail> ingredientDetails;
  final List<AdditiveDetail> additiveDetails;
  final bool savedToDatabase;
  final String? imagePath;
  final String? scanSessionId;
  final String? statusLabel;
  final num? confidence;
  final List<AnalysisFinding> findings;
  final List<String> missingFields;
  final String? disclaimer;
}

class AnalysisFinding {
  const AnalysisFinding({
    required this.code,
    required this.title,
    required this.severity,
    required this.type,
    this.description,
    this.evidence = const {},
  });

  final String code;
  final String title;
  final String severity;
  final String type;
  final String? description;
  final Map<String, dynamic> evidence;
}
