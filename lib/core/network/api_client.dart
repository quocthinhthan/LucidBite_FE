import 'package:dio/dio.dart';
import 'package:lucidbite_fe/core/config/app_config.dart';

class ApiClient {
  ApiClient()
      : dio = Dio(
          BaseOptions(
            baseUrl: AppConfig.apiBaseUrl,
            connectTimeout: const Duration(seconds: 12),
            receiveTimeout: const Duration(seconds: 90),
            headers: const {'Accept': 'application/json'},
          ),
        );

  final Dio dio;

  Options deviceOptions(String deviceId) => Options(headers: {'X-Device-Id': deviceId});
}

class ApiErrorDetails {
  const ApiErrorDetails({this.code, this.message, this.traceId});

  final String? code;
  final String? message;
  final String? traceId;

  factory ApiErrorDetails.fromDio(DioException error) {
    final responseData = error.response?.data;
    final body = responseData is Map ? responseData.cast<String, dynamic>() : const <String, dynamic>{};
    final envelopeError = body['error'];
    final errorMap = envelopeError is Map ? envelopeError.cast<String, dynamic>() : const <String, dynamic>{};
    return ApiErrorDetails(
      code: errorMap['code'] as String?,
      message: errorMap['message'] as String? ?? body['detail'] as String?,
      traceId: error.response?.headers.value('X-Trace-Id') ?? (body['traceId'] as String?),
    );
  }
}

Map<String, dynamic> unwrapEnvelope(Map<String, dynamic>? response) {
  if (response?['success'] == true && response?['data'] is Map) {
    return (response!['data'] as Map).cast<String, dynamic>();
  }
  return const <String, dynamic>{};
}
