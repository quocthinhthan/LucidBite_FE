import 'package:dio/dio.dart';
import 'package:lucidbite_fe/core/errors/app_failure.dart';
import 'package:lucidbite_fe/core/network/api_client.dart';
import 'package:lucidbite_fe/features/analysis/domain/entities/analysis_result.dart';
import 'package:lucidbite_fe/features/scan/data/datasources/scan_remote_data_source.dart';
import 'package:lucidbite_fe/features/scan/domain/entities/scan_session.dart';
import 'package:lucidbite_fe/features/scan/domain/repositories/scan_repository.dart';

class ScanRepositoryImpl implements ScanRepository {
  ScanRepositoryImpl(this._remote);
  final ScanRemoteDataSource _remote;

  @override
  Future<ScanSessionUpdate> startOcrScan({
    required List<ScanImageInput> images,
    required String deviceId,
  }) async {
    try {
      final created = await _remote.createScan(
        deviceId: deviceId,
        scanMethod: 'ocr',
      );
      final sessionId = created['scanSessionId'] as String?;
      if (sessionId == null || sessionId.isEmpty) throw const ServerFailure();
      for (final image in images) {
        await _remote.uploadScanImage(
          sessionId: sessionId,
          imagePath: image.path,
          imageType: image.imageType,
          deviceId: deviceId,
        );
      }
      return _toUpdate(
        await _remote.analyzeScan(sessionId: sessionId, deviceId: deviceId),
      );
    } on DioException catch (error) {
      throw _toFailure(error);
    }
  }

  @override
  Future<ScanSessionUpdate> getScanStatus({
    required String sessionId,
    required String deviceId,
  }) async {
    try {
      return _toUpdate(
        await _remote.getScanStatus(sessionId: sessionId, deviceId: deviceId),
      );
    } on DioException catch (error) {
      throw _toFailure(error);
    }
  }

  @override
  Future<AnalysisResult> confirmOcrScan({
    required String sessionId,
    required String imagePath,
    required String deviceId,
  }) async {
    try {
      final confirmation = await _remote.confirmScan(
        sessionId: sessionId,
        deviceId: deviceId,
      );
      if (ScanSessionStatus.fromApi(confirmation['status'] as String?) !=
          ScanSessionStatus.completed) {
        throw const ServerFailure();
      }
      return _toResult(
        await _remote.getScanResult(sessionId: sessionId, deviceId: deviceId),
        imagePath: imagePath,
      );
    } on DioException catch (error) {
      throw _toFailure(error);
    }
  }

  @override
  Future<AnalysisResult> getCompletedScanResult({
    required String sessionId,
    required String deviceId,
    String? imagePath,
  }) async {
    try {
      return _toResult(
        await _remote.getScanResult(sessionId: sessionId, deviceId: deviceId),
        imagePath: imagePath,
      );
    } on DioException catch (error) {
      throw _toFailure(error);
    }
  }

  @override
  Future<AnalysisResult> scanBarcode({
    required String barcode,
    required String deviceId,
  }) async {
    final normalizedBarcode = barcode.trim();
    if (!RegExp(r'^\d{8,14}$').hasMatch(normalizedBarcode)) {
      throw const InvalidBarcodeFailure();
    }
    try {
      final created = await _remote.createScan(
        deviceId: deviceId,
        scanMethod: 'barcode',
        barcode: normalizedBarcode,
      );
      final sessionId = created['scanSessionId'] as String?;
      final status = ScanSessionStatus.fromApi(created['status'] as String?);
      if (status == ScanSessionStatus.productNotFound ||
          created['productFound'] == false) {
        throw const UnsupportedProductFailure();
      }
      if (sessionId == null ||
          sessionId.isEmpty ||
          status != ScanSessionStatus.completed) {
        throw const ServerFailure();
      }
      return _toResult(
        await _remote.getScanResult(sessionId: sessionId, deviceId: deviceId),
      );
    } on DioException catch (error) {
      throw _toFailure(error, barcodeNotFound: true);
    }
  }

  @override
  Future<List<AdditiveDetail>> explainAdditives({
    String? productId,
    required String additives,
  }) async {
    try {
      final details = await _remote.explainAdditives(
        productId: productId,
        additives: additives,
      );
      if (details.isNotEmpty || productId == null || additives.trim().isEmpty) {
        return _mapAdditiveDetails(details);
      }
      return _mapAdditiveDetails(
        await _remote.explainAdditives(additives: additives),
      );
    } on DioException catch (error) {
      if (error.response?.statusCode == 404 &&
          productId != null &&
          additives.isNotEmpty) {
        return _mapAdditiveDetails(
          await _remote.explainAdditives(additives: additives),
        );
      }
      throw _toFailure(error);
    }
  }

  ScanSessionUpdate _toUpdate(Map<String, dynamic> json) => ScanSessionUpdate(
    sessionId: json['scanSessionId'] as String? ?? '',
    status: ScanSessionStatus.fromApi(json['status'] as String?),
    currentStep: json['currentStep'] as String? ?? '',
    errorCode: json['errorCode'] as String?,
  );

  AnalysisResult _toResult(Map<String, dynamic> json, {String? imagePath}) {
    final product = _map(json['product']);
    final analysis = _map(json['analysis']);
    final nutrition = (json['nutrition'] as List? ?? const [])
        .whereType<Map>()
        .map((item) => item.cast<String, dynamic>())
        .map(
          (item) => NutritionValue(
            label:
                item['name'] as String? ??
                item['code'] as String? ??
                'Không rõ',
            value: _number(item['value']),
            unit: item['unit'] as String? ?? '',
            basisType: item['basisType'] as String?,
            isWarning: _isWarningNutrient(item),
          ),
        )
        .toList();
    final ingredientDetails = (json['ingredients'] as List? ?? const [])
        .whereType<Map>()
        .map((item) => item.cast<String, dynamic>())
        .map(
          (item) => IngredientDetail(
            rawName: item['rawName'] as String? ?? '',
            id: item['id'] as String?,
            canonicalName: item['canonicalName'] as String?,
            nameVi: item['nameVi'] as String?,
            eNumber: item['eNumber'] as String?,
            purpose: item['purpose'] as String?,
            attentionLevel: item['attentionLevel'] as String?,
            confidence: _number(item['confidence']),
          ),
        )
        .where((item) => item.rawName.trim().isNotEmpty)
        .toList();
    final ingredients = ingredientDetails
        .map((item) => item.rawName)
        .join(', ');
    final additives = ingredientDetails
        .map((item) => item.eNumber)
        .whereType<String>()
        .where((item) => item.trim().isNotEmpty)
        .toSet()
        .toList();
    final findings = (json['findings'] as List? ?? const [])
        .whereType<Map>()
        .map((item) => item.cast<String, dynamic>())
        .map(
          (item) => AnalysisFinding(
            code: item['code'] as String? ?? '',
            title: item['title'] as String? ?? 'Lưu ý',
            severity: item['severity'] as String? ?? 'info',
            type: item['type'] as String? ?? '',
            description: item['description'] as String?,
            evidence: item['evidence'] is Map
                ? (item['evidence'] as Map).cast<String, dynamic>()
                : const {},
          ),
        )
        .toList();
    final advice = (json['advice'] as List? ?? const [])
        .whereType<String>()
        .join('\n');
    final score = _number(analysis['score']);
    final statusCode = analysis['statusCode'] as String?;
    return AnalysisResult(
      productName: product['name'] as String? ?? 'Không rõ tên sản phẩm',
      score: score?.round() ?? 0,
      level: _level(statusCode, score),
      warning:
          analysis['summary'] as String? ?? 'Chưa có cảnh báo từ hệ thống.',
      advice: advice.isEmpty ? 'Hãy sử dụng theo khẩu phần phù hợp.' : advice,
      nutrition: nutrition,
      additives: additives,
      productId: product['id'] as String?,
      barcode: product['barcode'] as String?,
      brand: product['brand'] as String?,
      imageUrl: product['imageUrl'] as String?,
      servingReference: product['servingReference'] as String?,
      ingredients: ingredients.isEmpty ? null : ingredients,
      ingredientDetails: ingredientDetails,
      imagePath: imagePath,
      scanSessionId: json['scanSessionId'] as String?,
      statusLabel: analysis['statusLabel'] as String?,
      confidence: _number(analysis['confidence']),
      findings: findings,
      missingFields: (json['missingFields'] as List? ?? const [])
          .whereType<String>()
          .toList(),
      disclaimer: json['disclaimer'] as String?,
      savedToDatabase: product['id'] != null,
    );
  }

  Map<String, dynamic> _map(dynamic value) =>
      value is Map ? value.cast<String, dynamic>() : const {};
  bool _isWarningNutrient(Map<String, dynamic> item) =>
      item['level'] == 'high' ||
      item['level'] == 'warning' ||
      item['level'] == 'caution';
  num? _number(dynamic value) => value is num ? value : num.tryParse('$value');
  HealthLevel _level(String? statusCode, num? score) => switch (statusCode) {
    'generally_suitable' => HealthLevel.green,
    'consider' => HealthLevel.yellow,
    'caution' => HealthLevel.red,
    _ when score != null && score >= 80 => HealthLevel.green,
    _ when score != null && score >= 50 => HealthLevel.yellow,
    _ when score != null => HealthLevel.red,
    _ => HealthLevel.unknown,
  };

  List<AdditiveDetail> _mapAdditiveDetails(
    List<Map<String, dynamic>> details,
  ) => details
      .map(
        (value) => AdditiveDetail(
          code: value['code'] as String? ?? '',
          name: value['name'] as String? ?? 'Không rõ tên',
          description: value['description'] as String? ?? '',
          concernLevel: value['concern_level'] as String? ?? 'cần chú ý',
        ),
      )
      .toList();

  AppFailure _toFailure(DioException error, {bool barcodeNotFound = false}) {
    final status = error.response?.statusCode;
    final apiError = ApiErrorDetails.fromDio(error);
    final code = apiError.code;
    if (code == 'HISTORY_ACCESS_DENIED') {
      return const AiProcessingFailure(
        'Phiên quét này không thuộc thiết bị hiện tại. Hãy quét lại từ đầu.',
      );
    }
    if (code == 'SCAN_IMAGES_REQUIRED') {
      return const InvalidImageFailure(
        'Chưa có ảnh nhãn trong phiên quét. Hãy chụp lại ảnh.',
      );
    }
    if (code == 'SCAN_ALREADY_PROCESSING') {
      return const AiProcessingFailure(
        'Phiên quét đang được xử lý. Vui lòng đợi trong giây lát.',
      );
    }
    if (code == 'INVALID_STATE_TRANSITION') {
      return const AiProcessingFailure(
        'Phiên quét chưa sẵn sàng cho thao tác này. Hãy chụp và phân tích lại ảnh.',
      );
    }
    if (code == 'ANALYSIS_QUEUE_UNAVAILABLE') {
      return const AiProcessingFailure(
        'Dịch vụ AI tạm thời chưa sẵn sàng. Vui lòng thử lại sau ít phút.',
      );
    }
    if (code == 'AI_EXTRACTION_FAILED' || code == 'AI_RESPONSE_INVALID') {
      return const AiProcessingFailure(
        'Không thể đọc nhãn từ ảnh này. Hãy chụp ảnh rõ, đủ sáng hơn.',
      );
    }
    if (code == 'ANALYSIS_FAILED') {
      return const AiProcessingFailure(
        'Không thể hoàn tất phân tích sản phẩm. Vui lòng thử lại.',
      );
    }
    if (error.error == 'IMAGE_TOO_LARGE' || status == 413) {
      return const InvalidImageFailure(
        'Ảnh quá lớn, vui lòng chọn ảnh dưới 10 MB.',
      );
    }
    if (status == 415) {
      return const InvalidImageFailure('Chỉ hỗ trợ ảnh JPG, PNG hoặc WEBP.');
    }
    if (status == 422) {
      return AiProcessingFailure(
        apiError.message ??
            'Dữ liệu ảnh chưa hợp lệ. Hãy chụp lại nhãn thực phẩm.',
      );
    }
    if (barcodeNotFound &&
        (status == 404 || apiError.code == 'PRODUCT_NOT_FOUND')) {
      return const UnsupportedProductFailure();
    }
    if (status == 503) {
      return const AiProcessingFailure(
        'Dịch vụ phân tích đang bận. Vui lòng thử lại sau ít phút.',
      );
    }
    if (status != null && status >= 500) return ServerFailure();
    return const NetworkFailure();
  }
}
