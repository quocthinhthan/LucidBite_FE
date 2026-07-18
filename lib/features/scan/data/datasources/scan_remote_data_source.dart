import 'dart:io';

import 'package:dio/dio.dart';
import 'package:lucidbite_fe/core/config/app_config.dart';

class ScanRemoteDataSource {
  ScanRemoteDataSource()
      : _dio = Dio(
          BaseOptions(
            baseUrl: AppConfig.apiBaseUrl,
            connectTimeout: const Duration(seconds: 12),
            receiveTimeout: const Duration(seconds: 45),
          ),
        );

  final Dio _dio;

  Future<Map<String, dynamic>> analyzeLabel({required String imagePath, required String deviceId}) async {
    final file = File(imagePath);
    if (await file.length() > 10 * 1024 * 1024) {
      throw DioException(requestOptions: RequestOptions(), error: 'IMAGE_TOO_LARGE');
    }
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/scan/ocr',
      queryParameters: {'device_id': deviceId},
      data: FormData.fromMap({'image': await MultipartFile.fromFile(imagePath)}),
    );
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> scanBarcode({required String barcode, required String deviceId}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/scan/barcode/${Uri.encodeComponent(barcode.trim())}',
      queryParameters: {'device_id': deviceId},
    );
    return response.data ?? <String, dynamic>{};
  }

  Future<List<Map<String, dynamic>>> explainAdditives({String? productId, required String additives}) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/additives/explain',
      data: productId == null ? {'additives': additives} : {'product_id': productId},
    );
    final details = response.data?['additives_detail'] as List? ?? const [];
    return details.whereType<Map>().map((value) => value.cast<String, dynamic>()).toList();
  }
}
