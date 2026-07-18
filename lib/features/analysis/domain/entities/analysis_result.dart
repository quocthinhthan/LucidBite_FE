enum HealthLevel { green, yellow, red, unknown }

class NutritionValue {
  const NutritionValue({required this.label, required this.value, required this.unit, this.isWarning = false});
  final String label;
  final num? value;
  final String unit;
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
    this.additiveDetails = const [],
    this.savedToDatabase = false,
    this.imagePath,
    this.isMock = false,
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
  final List<AdditiveDetail> additiveDetails;
  final bool savedToDatabase;
  final String? imagePath;
  final bool isMock;
}
