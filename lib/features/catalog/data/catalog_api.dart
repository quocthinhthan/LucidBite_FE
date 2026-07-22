import 'package:lucidbite_fe/core/network/api_client.dart';
import 'package:lucidbite_fe/core/network/paged_result.dart';

class CatalogApi {
  CatalogApi({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<PagedResult<Map<String, dynamic>>> searchProducts(
    String query, {
    required int page,
    int pageSize = 20,
  }) async {
    final normalizedQuery = query.trim();
    final response = await _client.dio.get<Map<String, dynamic>>(
      '/api/v1/products/search',
      queryParameters: {
        if (normalizedQuery.isNotEmpty) 'q': normalizedQuery,
        'page': page,
        'pageSize': pageSize,
      },
    );
    final data = response.data?['data'];
    final items = data is List
        ? data
              .whereType<Map>()
              .map((item) => item.cast<String, dynamic>())
              .toList()
        : const <Map<String, dynamic>>[];
    return PagedResult(
      items: items,
      meta: PageMeta.fromJson(response.data?['meta']),
    );
  }

  Future<Map<String, dynamic>> getProductByBarcode(String barcode) async {
    final response = await _client.dio.get<Map<String, dynamic>>(
      '/api/v1/products/barcode/${Uri.encodeComponent(barcode)}',
    );
    return unwrapEnvelope(response.data);
  }

  Future<Map<String, dynamic>> getIngredient(String ingredientId) async {
    final response = await _client.dio.get<Map<String, dynamic>>(
      '/api/v1/ingredients/${Uri.encodeComponent(ingredientId)}',
    );
    return unwrapEnvelope(response.data);
  }
}
