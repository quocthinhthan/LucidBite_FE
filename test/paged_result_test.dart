import 'package:flutter_test/flutter_test.dart';
import 'package:lucidbite_fe/core/network/paged_result.dart';

void main() {
  test('PageMeta maps the modular response metadata', () {
    final meta = PageMeta.fromJson(const {
      'page': 2,
      'pageSize': 20,
      'totalItems': 45,
      'totalPages': 3,
    });

    expect(meta.page, 2);
    expect(meta.pageSize, 20);
    expect(meta.totalItems, 45);
    expect(meta.totalPages, 3);
  });

  test('PageMeta has safe defaults when metadata is absent', () {
    final meta = PageMeta.fromJson(null);

    expect(meta.page, 1);
    expect(meta.pageSize, 20);
    expect(meta.totalItems, 0);
    expect(meta.totalPages, 1);
  });
}
