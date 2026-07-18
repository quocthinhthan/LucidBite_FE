import 'package:lucidbite_fe/features/analysis/domain/entities/analysis_result.dart';

abstract interface class ScanRepository {
  Future<AnalysisResult> analyzeLabel({required String imagePath, required String deviceId});
  Future<AnalysisResult> scanBarcode({required String barcode, required String deviceId});
  Future<List<AdditiveDetail>> explainAdditives({String? productId, required String additives});
}
