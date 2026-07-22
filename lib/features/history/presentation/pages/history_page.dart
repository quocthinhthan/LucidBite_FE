import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucidbite_fe/features/history/domain/entities/history_entry.dart';
import 'package:lucidbite_fe/features/history/presentation/providers/history_provider.dart';
import 'package:lucidbite_fe/shared/widgets/state_views.dart';

class HistoryPage extends ConsumerWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(historyControllerProvider);
    final controller = ref.read(historyControllerProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('Lịch sử quét')),
      body: _buildBody(context, ref, state, controller),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    HistoryState state,
    HistoryController controller,
  ) {
    if (state.loading && state.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.error != null && state.items.isEmpty) {
      return AppErrorView(
        message: 'Không thể tải lịch sử quét.',
        onRetry: controller.load,
      );
    }
    if (state.items.isEmpty) {
      return AppEmptyView(
        title: 'Chưa có lịch sử quét',
        description:
            'Các sản phẩm đã phân tích trên thiết bị này sẽ xuất hiện tại đây.',
        actionLabel: 'Quét sản phẩm',
        onAction: () => context.go('/scan'),
      );
    }
    return RefreshIndicator(
      onRefresh: controller.load,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: state.items.length + (state.canLoadMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          if (index == state.items.length) {
            return Center(
              child: TextButton.icon(
                onPressed: state.loadingMore ? null : controller.loadMore,
                icon: state.loadingMore
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.expand_more),
                label: const Text('Tải thêm'),
              ),
            );
          }
          return _HistoryTile(
            item: state.items[index],
            onOpen: () =>
                context.push('/history/${state.items[index].sessionId}'),
            onDelete: () => _delete(context, controller, state.items[index]),
          );
        },
      ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    HistoryController controller,
    HistoryEntry item,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa khỏi lịch sử?'),
        content: Text(
          'Phiên quét “${item.name}” sẽ không còn hiển thị trên thiết bị này.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await controller.delete(item.sessionId);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể xóa mục lịch sử.')),
        );
      }
    }
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.item,
    required this.onOpen,
    required this.onDelete,
  });

  final HistoryEntry item;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => ListTile(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    tileColor: Theme.of(context).colorScheme.surface,
    leading: const CircleAvatar(child: Icon(Icons.inventory_2_outlined)),
    title: Text(item.name),
    subtitle: Text(
      '${item.brand ?? 'Không rõ thương hiệu'} · ${_scanMethod(item.scanMethod)}',
    ),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (item.score != null) Text('${item.score!.round()}/100'),
        IconButton(
          tooltip: 'Xóa khỏi lịch sử',
          icon: const Icon(Icons.delete_outline),
          onPressed: onDelete,
        ),
      ],
    ),
    onTap: onOpen,
  );

  String _scanMethod(String value) => switch (value) {
    'barcode' => 'Mã vạch',
    'ocr' => 'Ảnh nhãn',
    _ => value,
  };
}
