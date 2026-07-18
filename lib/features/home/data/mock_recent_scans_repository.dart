import 'package:lucidbite_fe/features/analysis/domain/entities/analysis_result.dart';

/// TODO: replace with API when scan-history endpoint is available.
abstract final class MockRecentScansRepository {
  static const sample = AnalysisResult(
    productName: 'Mì Hảo Hảo tôm chua cay', score: 70, level: HealthLevel.yellow,
    warning: 'Natri cao theo thông tin trên nhãn.',
    advice: 'Nên dùng có chừng mực và cân đối các bữa còn lại.',
    nutrition: [NutritionValue(label: 'Năng lượng', value: 350, unit: 'kcal/100g'), NutritionValue(label: 'Đường', value: 3.5, unit: 'g/100g'), NutritionValue(label: 'Natri', value: 850, unit: 'mg/100g', isWarning: true)],
    additives: ['E621', 'Maltodextrin'], isMock: true,
  );
}
