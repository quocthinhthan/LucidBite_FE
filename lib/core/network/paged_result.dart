class PageMeta {
  const PageMeta({
    required this.page,
    required this.pageSize,
    required this.totalItems,
    required this.totalPages,
  });

  final int page;
  final int pageSize;
  final int totalItems;
  final int totalPages;

  factory PageMeta.fromJson(dynamic value) {
    final json = value is Map
        ? value.cast<String, dynamic>()
        : const <String, dynamic>{};
    return PageMeta(
      page: (json['page'] as num?)?.toInt() ?? 1,
      pageSize: (json['pageSize'] as num?)?.toInt() ?? 20,
      totalItems: (json['totalItems'] as num?)?.toInt() ?? 0,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 1,
    );
  }
}

class PagedResult<T> {
  const PagedResult({required this.items, required this.meta});

  final List<T> items;
  final PageMeta meta;
}
