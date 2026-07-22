import 'package:lucidbite_fe/features/analysis/domain/entities/analysis_result.dart';
import 'package:lucidbite_fe/features/scan/domain/entities/scan_session.dart';

abstract interface class ScanRepository {
  Future<ScanSessionUpdate> startOcrScan({
    required List<ScanImageInput> images,
    required String deviceId,
  });
  Future<ScanSessionUpdate> getScanStatus({
    required String sessionId,
    required String deviceId,
  });
  Future<AnalysisResult> confirmOcrScan({
    required String sessionId,
    required String imagePath,
    required String deviceId,
  });
  Future<AnalysisResult> getCompletedScanResult({
    required String sessionId,
    required String deviceId,
    String? imagePath,
  });
  Future<AnalysisResult> scanBarcode({
    required String barcode,
    required String deviceId,
  });
  Future<List<AdditiveDetail>> explainAdditives({
    String? productId,
    required String additives,
  });
}
