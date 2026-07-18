import 'package:dio/dio.dart';
import 'package:lucidbite_fe/core/errors/app_failure.dart';
import 'package:lucidbite_fe/features/analysis/domain/entities/analysis_result.dart';
import 'package:lucidbite_fe/features/scan/data/datasources/scan_remote_data_source.dart';
import 'package:lucidbite_fe/features/scan/domain/repositories/scan_repository.dart';

class ScanRepositoryImpl implements ScanRepository {
  ScanRepositoryImpl(this._remote);
  final ScanRemoteDataSource _remote;

  @override
  Future<AnalysisResult> analyzeLabel({required String imagePath, required String deviceId}) async {
    try {
      return _toResult(await _remote.analyzeLabel(imagePath: imagePath, deviceId: deviceId), imagePath: imagePath);
    } on DioException catch (error) {
      throw _toFailure(error);
    }
  }

  @override
  Future<AnalysisResult> scanBarcode({required String barcode, required String deviceId}) async {
    try {
      return _toResult(await _remote.scanBarcode(barcode: barcode, deviceId: deviceId));
    } on DioException catch (error) {
      throw _toFailure(error, barcodeNotFound: true);
    }
  }

  @override
  Future<List<AdditiveDetail>> explainAdditives({String? productId, required String additives}) async {
    try {
      return _mapAdditiveDetails(await _remote.explainAdditives(productId: productId, additives: additives));
    } on DioException catch (error) {
      if (error.response?.statusCode == 404 && productId != null && additives.isNotEmpty) {
        return _mapAdditiveDetails(await _remote.explainAdditives(additives: additives));
      }
      throw _toFailure(error);
    }
  }

  AnalysisResult _toResult(Map<String, dynamic> json, {String? imagePath}) {
    final product = (json['product'] as Map?)?.cast<String, dynamic>() ?? const <String, dynamic>{};
    final assessment = (json['assessment'] as Map?)?.cast<String, dynamic>() ?? const <String, dynamic>{};
    final additivesText = product['additives'] as String? ?? '';
    final additives = additivesText.split(',').map((value) => value.trim()).where((value) => value.isNotEmpty).toList();
    final sodium = _number(product['sodium_mg']);
    final sugar = _number(product['sugar']);
    final serving = product['serving_reference'] as String?;
    return AnalysisResult(
      productName: product['name'] as String? ?? 'Không đọc rõ tên sản phẩm',
      score: _number(assessment['score'])?.round() ?? 0,
      level: _level(assessment['level'] as String?),
      warning: assessment['warning'] as String? ?? 'Chưa có cảnh báo đáng chú ý từ dữ liệu đã đọc.',
      advice: assessment['advice'] as String? ?? 'Hãy dùng theo khẩu phần phù hợp và kết hợp chế độ ăn cân bằng.',
      nutrition: [
        NutritionValue(label: 'Năng lượng', value: _number(product['calories']), unit: 'kcal'),
        NutritionValue(label: 'Đường', value: sugar, unit: 'g', isWarning: (sugar ?? 0) > 10),
        NutritionValue(label: 'Natri', value: sodium, unit: 'mg', isWarning: (sodium ?? 0) > 400),
        NutritionValue(label: 'Protein', value: _number(product['protein']), unit: 'g'),
        NutritionValue(label: 'Chất béo', value: _number(product['fat']), unit: 'g'),
        NutritionValue(label: 'Carbohydrate', value: _number(product['carbs']), unit: 'g'),
        ..._extraNutrition(product['extra_nutrition']),
      ],
      additives: additives,
      productId: product['id'] as String?,
      barcode: product['barcode'] as String?,
      brand: product['brand'] as String?,
      imageUrl: product['image_url'] as String?,
      servingReference: serving,
      ingredients: product['ingredients'] as String?,
      imagePath: imagePath,
      savedToDatabase: json['saved_to_db'] == true,
    );
  }

  List<NutritionValue> _extraNutrition(dynamic value) {
    if (value is! Map) return const [];
    return value.entries.where((entry) => _number(entry.value) != null).map((entry) => NutritionValue(label: entry.key.toString().replaceAll('_', ' '), value: _number(entry.value), unit: '')).toList();
  }

  List<AdditiveDetail> _mapAdditiveDetails(List<Map<String, dynamic>> details) => details.map((value) => AdditiveDetail(code: value['code'] as String? ?? '', name: value['name'] as String? ?? 'Không rõ tên', description: value['description'] as String? ?? '', concernLevel: value['concern_level'] as String? ?? 'cần chú ý')).toList();

  AppFailure _toFailure(DioException error, {bool barcodeNotFound = false}) {
    final status = error.response?.statusCode;
    final detail = (error.response?.data as Map?)?['detail'] as String?;
    if (error.error == 'IMAGE_TOO_LARGE' || status == 413) return const InvalidImageFailure('Ảnh quá lớn, vui lòng chọn ảnh dưới 10 MB.');
    if (status == 415) return const InvalidImageFailure('Chỉ hỗ trợ ảnh JPG, PNG hoặc WEBP.');
    if (status == 422) return AiProcessingFailure(detail ?? 'Ảnh chưa đủ rõ để đọc. Hãy chụp lại nhãn thực phẩm.');
    if (barcodeNotFound && status == 404) return const UnsupportedProductFailure();
    if (status != null && status >= 500) return const ServerFailure();
    return const NetworkFailure();
  }

  num? _number(dynamic value) => value is num ? value : num.tryParse('$value');
  HealthLevel _level(String? value) => switch (value) {'Xanh' => HealthLevel.green, 'Vàng' => HealthLevel.yellow, 'Đỏ' => HealthLevel.red, _ => HealthLevel.unknown};
}
