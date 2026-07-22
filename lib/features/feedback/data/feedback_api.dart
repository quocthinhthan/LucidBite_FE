import 'package:lucidbite_fe/core/network/api_client.dart';

class FeedbackApi {
  FeedbackApi({ApiClient? client}) : _client = client ?? ApiClient();
  final ApiClient _client;

  Future<void> submit({required String deviceId, String? productId, String? scanSessionId, required String feedbackType, String? description, Map<String, dynamic>? proposedData}) =>
      _client.dio.post<Map<String, dynamic>>('/api/v1/feedback', data: {
        'deviceId': deviceId,
        if (productId case final String value) 'productId': value,
        if (scanSessionId case final String value) 'scanSessionId': value,
        'feedbackType': feedbackType,
        if (description?.trim().isNotEmpty == true) 'description': description!.trim(),
        if (proposedData?.isNotEmpty == true) 'proposedData': proposedData,
      });
}
