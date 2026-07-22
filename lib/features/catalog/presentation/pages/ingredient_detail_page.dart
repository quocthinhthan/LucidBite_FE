import 'package:flutter/material.dart';
import 'package:lucidbite_fe/features/catalog/data/catalog_api.dart';
import 'package:lucidbite_fe/shared/widgets/state_views.dart';

class IngredientDetailPage extends StatefulWidget {
  const IngredientDetailPage({super.key, required this.ingredientId});
  final String ingredientId;

  @override
  State<IngredientDetailPage> createState() => _IngredientDetailPageState();
}

class _IngredientDetailPageState extends State<IngredientDetailPage> {
  final _api = CatalogApi();
  Map<String, dynamic>? _ingredient;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final ingredient = await _api.getIngredient(widget.ingredientId);
      if (mounted) setState(() => _ingredient = ingredient);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ingredient = _ingredient;
    return Scaffold(
      appBar: AppBar(title: const Text('Kiến thức thành phần')),
      body: ingredient == null
          ? _failed
              ? AppErrorView(message: 'Không thể tải kiến thức thành phần.', onRetry: _load)
              : const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(ingredient['nameVi'] as String? ?? ingredient['canonicalName'] as String? ?? 'Không rõ tên', style: Theme.of(context).textTheme.titleLarge),
                if (ingredient['nameEn'] is String) ...[const SizedBox(height: 4), Text(ingredient['nameEn'] as String)],
                if (ingredient['eNumber'] is String) ...[const SizedBox(height: 12), Chip(label: Text(ingredient['eNumber'] as String))],
                const SizedBox(height: 16),
                if (ingredient['descriptionVi'] is String) Text(ingredient['descriptionVi'] as String),
                if (ingredient['purposeVi'] is String) ...[const SizedBox(height: 20), Text('Vai trò', style: Theme.of(context).textTheme.titleMedium), const SizedBox(height: 6), Text(ingredient['purposeVi'] as String)],
                if (ingredient['attentionLevel'] is String) ...[const SizedBox(height: 20), Text('Mức lưu ý: ${ingredient['attentionLevel']}')],
              ],
            ),
    );
  }
}
