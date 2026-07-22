import 'dart:io';

import 'package:dio/dio.dart';
import 'package:lucidbite_fe/core/config/app_config.dart';
import 'package:lucidbite_fe/core/network/api_client.dart';

class ScanRemoteDataSource {
  ScanRemoteDataSource({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;
  Dio get _dio => _client.dio;

  Options _deviceOptions(String deviceId) => _client.deviceOptions(deviceId);

  Future<Map<String, dynamic>> createScan({
    required String deviceId,
    required String scanMethod,
    String? barcode,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/scans',
      options: _deviceOptions(deviceId),
      data: {
        'deviceId': deviceId,
        'scanMethod': scanMethod,
        if (barcode case final String value) 'barcode': value,
        'appVersion': AppConfig.appVersion,
      },
    );
    return unwrapEnvelope(response.data);
  }

  Future<void> uploadScanImage({
    required String sessionId,
    required String imagePath,
    required String deviceId,
    required String imageType,
  }) async {
    final file = File(imagePath);
    if (await file.length() > 10 * 1024 * 1024) {
      throw DioException(
        requestOptions: RequestOptions(),
        error: 'IMAGE_TOO_LARGE',
      );
    }
    await _dio.post<Map<String, dynamic>>(
      '/api/v1/scans/${Uri.encodeComponent(sessionId)}/images',
      options: _deviceOptions(deviceId),
      data: FormData.fromMap({
        'imageType': imageType,
        'file': await MultipartFile.fromFile(imagePath),
      }),
    );
  }

  Future<Map<String, dynamic>> analyzeScan({
    required String sessionId,
    required String deviceId,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/scans/${Uri.encodeComponent(sessionId)}/analyze',
      options: _deviceOptions(deviceId),
    );
    return unwrapEnvelope(response.data);
  }

  Future<Map<String, dynamic>> getScanStatus({
    required String sessionId,
    required String deviceId,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/scans/${Uri.encodeComponent(sessionId)}/status',
      options: _deviceOptions(deviceId),
    );
    return unwrapEnvelope(response.data);
  }

  Future<Map<String, dynamic>> confirmScan({
    required String sessionId,
    required String deviceId,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/scans/${Uri.encodeComponent(sessionId)}/confirm',
      options: _deviceOptions(deviceId),
      data: const <String, dynamic>{},
    );
    return unwrapEnvelope(response.data);
  }

  Future<Map<String, dynamic>> getScanResult({
    required String sessionId,
    required String deviceId,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/scans/${Uri.encodeComponent(sessionId)}/result',
      options: _deviceOptions(deviceId),
    );
    return unwrapEnvelope(response.data);
  }

  Future<List<Map<String, dynamic>>> explainAdditives({
    String? productId,
    required String additives,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/additives/explain',
      data: productId == null
          ? {'additives': additives}
          : {'product_id': productId},
    );
    final details = response.data?['additives_detail'] as List? ?? const [];
    return details
        .whereType<Map>()
        .map((value) => value.cast<String, dynamic>())
        .toList();
  }
}
