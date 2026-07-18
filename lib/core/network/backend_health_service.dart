import 'package:dio/dio.dart';
import 'package:lucidbite_fe/core/config/app_config.dart';

class BackendHealthService {
  Future<bool> isHealthy() async {
    try {
      final response = await Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl, connectTimeout: const Duration(seconds: 4), receiveTimeout: const Duration(seconds: 4))).get<Map<String, dynamic>>('/health');
      return response.data?['status'] == 'ok';
    } on DioException {
      return false;
    }
  }
}
