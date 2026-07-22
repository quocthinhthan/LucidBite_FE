import 'package:lucidbite_fe/core/network/api_client.dart';
import 'package:lucidbite_fe/core/network/paged_result.dart';
import 'package:lucidbite_fe/core/storage/device_id_store.dart';
import 'package:lucidbite_fe/features/history/domain/entities/history_entry.dart';

class HistoryApi {
  HistoryApi({ApiClient? client, DeviceIdStore? deviceIdStore})
    : _client = client ?? ApiClient(),
      _deviceIdStore = deviceIdStore ?? DeviceIdStore();

  final ApiClient _client;
  final DeviceIdStore _deviceIdStore;

  Future<PagedResult<HistoryEntry>> getHistory({
    required int page,
    int pageSize = 20,
    String? status = 'completed',
  }) async {
    final deviceId = await _deviceIdStore.getOrCreate();
    final response = await _client.dio.get<Map<String, dynamic>>(
      '/api/v1/history',
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
        if (status case final String value) 'status': value,
      },
      options: _client.deviceOptions(deviceId),
    );
    final body = response.data;
    final data = body?['data'];
    final items = data is List
        ? data
              .whereType<Map>()
              .map((item) => _entryFromJson(item.cast<String, dynamic>()))
              .toList()
        : const <HistoryEntry>[];
    return PagedResult(items: items, meta: PageMeta.fromJson(body?['meta']));
  }

  Future<HistoryDetail> getDetail(String sessionId) async {
    final deviceId = await _deviceIdStore.getOrCreate();
    final response = await _client.dio.get<Map<String, dynamic>>(
      '/api/v1/history/${Uri.encodeComponent(sessionId)}',
      options: _client.deviceOptions(deviceId),
    );
    final json = unwrapEnvelope(response.data);
    final images = (json['images'] as List? ?? const []).whereType<Map>().map((
      raw,
    ) {
      final item = raw.cast<String, dynamic>();
      return HistoryImage(
        id: item['id'] as String? ?? '',
        imageType: item['imageType'] as String? ?? 'other',
        mimeType: item['mimeType'] as String?,
        createdAt: DateTime.tryParse(item['createdAt'] as String? ?? ''),
      );
    }).toList();
    return HistoryDetail(
      entry: _entryFromJson(json),
      images: images,
      startedAt: DateTime.tryParse(json['startedAt'] as String? ?? ''),
      completedAt: DateTime.tryParse(json['completedAt'] as String? ?? ''),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
      errorCode: json['errorCode'] as String?,
      appVersion: json['appVersion'] as String?,
    );
  }

  Future<void> delete(String sessionId) async {
    final deviceId = await _deviceIdStore.getOrCreate();
    await _client.dio.delete<void>(
      '/api/v1/history/${Uri.encodeComponent(sessionId)}',
      options: _client.deviceOptions(deviceId),
    );
  }

  HistoryEntry _entryFromJson(Map<String, dynamic> json) {
    final product = json['product'] is Map
        ? (json['product'] as Map).cast<String, dynamic>()
        : const <String, dynamic>{};
    final analysis = json['analysis'] is Map
        ? (json['analysis'] as Map).cast<String, dynamic>()
        : const <String, dynamic>{};
    return HistoryEntry(
      sessionId: json['scanSessionId'] as String? ?? '',
      name: product['name'] as String? ?? 'Sản phẩm chưa có tên',
      brand: product['brand'] as String?,
      barcode: json['barcode'] as String?,
      score: analysis['score'] as num?,
      status: json['status'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
      scanMethod: json['scanMethod'] as String? ?? 'ocr',
    );
  }
}
