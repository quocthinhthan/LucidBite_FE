import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucidbite_fe/features/catalog/data/catalog_api.dart';
import 'package:lucidbite_fe/shared/widgets/state_views.dart';

class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key});

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  final _api = CatalogApi();
  final _controller = TextEditingController();
  List<Map<String, dynamic>> _items = const [];
  Object? _error;
  bool _loading = true;
  bool _loadingMore = false;
  int _page = 0;
  int _totalPages = 1;

  @override
  void initState() {
    super.initState();
    _search();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await _api.searchProducts(
        _controller.text.trim(),
        page: 1,
      );
      if (mounted) {
        setState(() {
          _items = result.items;
          _page = result.meta.page;
          _totalPages = result.meta.totalPages;
        });
      }
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _page >= _totalPages) return;
    setState(() => _loadingMore = true);
    try {
      final result = await _api.searchProducts(
        _controller.text.trim(),
        page: _page + 1,
      );
      if (mounted) {
        setState(() {
          _items = [..._items, ...result.items];
          _page = result.meta.page;
          _totalPages = result.meta.totalPages;
        });
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể tải thêm sản phẩm.')),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Danh mục sản phẩm')),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _controller,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(),
            decoration: InputDecoration(
              hintText: 'Tìm theo tên, thương hiệu hoặc mã vạch',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.search),
                onPressed: _search,
              ),
            ),
          ),
        ),
        Expanded(child: _body()),
      ],
    ),
  );

  Widget _body() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return AppErrorView(
        message: 'Không thể tải danh mục sản phẩm.',
        onRetry: _search,
      );
    }
    if (_items.isEmpty) {
      return const AppEmptyView(
        title: 'Không tìm thấy sản phẩm',
        description: 'Hãy thử từ khóa, thương hiệu hoặc mã vạch khác.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemCount: _items.length + (_page < _totalPages ? 1 : 0),
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        if (index == _items.length) {
          return Center(
            child: TextButton.icon(
              onPressed: _loadingMore ? null : _loadMore,
              icon: _loadingMore
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.expand_more),
              label: const Text('Tải thêm'),
            ),
          );
        }
        final item = _items[index];
        final barcode = item['barcode'] as String?;
        return ListTile(
          title: Text(item['name'] as String? ?? 'Không rõ tên sản phẩm'),
          subtitle: Text(
            item['brand'] as String? ??
                item['category'] as String? ??
                'Chưa có thông tin thương hiệu',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: barcode == null
              ? null
              : () => context.push('/catalog/$barcode'),
        );
      },
    );
  }
}

class CatalogProductPage extends StatefulWidget {
  const CatalogProductPage({super.key, required this.barcode});
  final String barcode;

  @override
  State<CatalogProductPage> createState() => _CatalogProductPageState();
}

class _CatalogProductPageState extends State<CatalogProductPage> {
  final _api = CatalogApi();
  Map<String, dynamic>? _product;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final product = await _api.getProductByBarcode(widget.barcode);
      if (mounted) setState(() => _product = product);
    } on DioException catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Thông tin sản phẩm')),
        body: _error == null
            ? const Center(child: CircularProgressIndicator())
            : AppErrorView(
                message: 'Không thể tải thông tin sản phẩm.',
                onRetry: _load,
              ),
      );
    }
    final product = _product!;
    final ingredients = (product['ingredients'] as List? ?? const [])
        .whereType<Map>()
        .toList();
    final nutrition = (product['nutrition'] as List? ?? const [])
        .whereType<Map>()
        .toList();
    final version = product['currentVersion'] is Map
        ? (product['currentVersion'] as Map).cast<String, dynamic>()
        : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Thông tin sản phẩm')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            product['name'] as String? ?? 'Không rõ tên sản phẩm',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (product['brand'] is String) Text(product['brand'] as String),
          if (product['category'] is String)
            Text('Danh mục: ${product['category']}'),
          if (product['dataQualityScore'] is num)
            Text(
              'Chất lượng dữ liệu: ${(product['dataQualityScore'] as num).round()}/100',
            ),
          if (version?['servingReference'] is String)
            Text('Khẩu phần: ${version!['servingReference']}'),
          if (version?['versionLabel'] is String)
            Text('Phiên bản dữ liệu: ${version!['versionLabel']}'),
          if (version?['verificationStatus'] is String)
            Text('Xác minh: ${version!['verificationStatus']}'),
          const SizedBox(height: 20),
          Text('Dinh dưỡng', style: Theme.of(context).textTheme.titleMedium),
          if (nutrition.isEmpty)
            const Text('Backend chưa có dữ liệu dinh dưỡng chuẩn hóa.')
          else
            ...nutrition.map((raw) {
              final item = raw.cast<String, dynamic>();
              final basis = _nutritionBasis(item);
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  item['nameVi'] as String? ??
                      item['code'] as String? ??
                      'Không rõ',
                ),
                subtitle: basis == null ? null : Text(basis),
                trailing: Text('${item['value'] ?? '—'} ${item['unit'] ?? ''}'),
              );
            }),
          const SizedBox(height: 20),
          Text('Thành phần', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (ingredients.isEmpty)
            const Text('Backend chưa có thành phần chuẩn hóa cho sản phẩm này.')
          else
            ...ingredients.map((raw) {
              final item = raw.cast<String, dynamic>();
              final ingredientId = item['ingredientId'] as String?;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  item['nameVi'] as String? ??
                      item['canonicalName'] as String? ??
                      item['rawName'] as String? ??
                      'Không rõ',
                ),
                subtitle: Text(
                  item['purpose'] as String? ??
                      item['eNumber'] as String? ??
                      '',
                ),
                trailing: ingredientId == null
                    ? null
                    : const Icon(Icons.info_outline),
                onTap: ingredientId == null
                    ? null
                    : () => context.push('/ingredients/$ingredientId'),
              );
            }),
          if (version?['ingredientTextRaw'] is String &&
              (version!['ingredientTextRaw'] as String).trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Text('Nhãn gốc', style: Theme.of(context).textTheme.titleSmall),
            Text(version['ingredientTextRaw'] as String),
          ],
          if (version?['allergenStatementRaw'] is String &&
              (version!['allergenStatementRaw'] as String)
                  .trim()
                  .isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Thông tin dị ứng',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            Text(version['allergenStatementRaw'] as String),
          ],
        ],
      ),
    );
  }

  String? _nutritionBasis(Map<String, dynamic> item) {
    final basisType = item['basisType'] as String?;
    final quantity = item['basisQuantity'];
    final unit = item['basisUnit'] as String?;
    return switch (basisType) {
      'per_serving' =>
        quantity == null
            ? 'Theo khẩu phần'
            : 'Theo khẩu phần $quantity${unit == null ? '' : ' $unit'}',
      'per_100g' => 'Trên 100 g',
      'per_100ml' => 'Trên 100 ml',
      _ => basisType,
    };
  }
}
