import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucidbite_fe/features/history/domain/entities/history_entry.dart';
import 'package:lucidbite_fe/features/history/presentation/providers/history_provider.dart';
import 'package:lucidbite_fe/shared/widgets/state_views.dart';

class HistoryDetailPage extends ConsumerWidget {
  const HistoryDetailPage({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(historyDetailProvider(sessionId));
    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết phiên quét')),
      body: detail.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => AppErrorView(
          message: 'Không thể tải chi tiết phiên quét.',
          onRetry: () => ref.invalidate(historyDetailProvider(sessionId)),
        ),
        data: (value) => _DetailBody(detail: value),
      ),
    );
  }
}

class _DetailBody extends ConsumerStatefulWidget {
  const _DetailBody({required this.detail});

  final HistoryDetail detail;

  @override
  ConsumerState<_DetailBody> createState() => _DetailBodyState();
}

class _DetailBodyState extends ConsumerState<_DetailBody> {
  bool _opening = false;

  @override
  Widget build(BuildContext context) {
    final detail = widget.detail;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(detail.entry.name, style: Theme.of(context).textTheme.titleLarge),
        if (detail.entry.brand != null) Text(detail.entry.brand!),
        const SizedBox(height: 20),
        _InfoRow(label: 'Trạng thái', value: _statusLabel(detail.entry.status)),
        _InfoRow(
          label: 'Phương thức',
          value: detail.entry.scanMethod == 'barcode' ? 'Mã vạch' : 'Ảnh nhãn',
        ),
        if (detail.entry.barcode != null)
          _InfoRow(label: 'Mã vạch', value: detail.entry.barcode!),
        if (detail.entry.score != null)
          _InfoRow(
            label: 'Điểm phân tích',
            value: '${detail.entry.score!.round()}/100',
          ),
        _InfoRow(label: 'Bắt đầu', value: _formatDate(detail.startedAt)),
        if (detail.completedAt != null)
          _InfoRow(label: 'Hoàn tất', value: _formatDate(detail.completedAt)),
        if (detail.appVersion != null)
          _InfoRow(label: 'Phiên bản app', value: detail.appVersion!),
        const SizedBox(height: 20),
        Text(
          'Ảnh đã gửi (${detail.images.length})',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (detail.images.isEmpty)
          const Text('Phiên quét này không có metadata ảnh.')
        else
          ...detail.images.map(
            (image) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.image_outlined),
              title: Text(_imageTypeLabel(image.imageType)),
              subtitle: Text(image.mimeType ?? 'Không rõ định dạng'),
            ),
          ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: detail.entry.status == 'completed' && !_opening
              ? _openResult
              : null,
          icon: _opening
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.analytics_outlined),
          label: const Text('Xem kết quả phân tích'),
        ),
      ],
    );
  }

  Future<void> _openResult() async {
    setState(() => _opening = true);
    try {
      final result = await ref.read(
        historyResultProvider(widget.detail.entry.sessionId).future,
      );
      if (mounted) context.push('/analysis', extra: result);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Không thể mở kết quả của phiên quét này.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  String _statusLabel(String value) => switch (value) {
    'completed' => 'Đã hoàn tất',
    'failed' => 'Thất bại',
    'needs_confirmation' => 'Cần xác nhận',
    _ => value,
  };

  String _formatDate(DateTime? value) {
    if (value == null) return 'Không rõ';
    final local = value.toLocal();
    String two(int number) => number.toString().padLeft(2, '0');
    return '${two(local.hour)}:${two(local.minute)} ${two(local.day)}/${two(local.month)}/${local.year}';
  }

  String _imageTypeLabel(String value) => switch (value) {
    'front' => 'Mặt trước',
    'barcode' => 'Mã vạch',
    'ingredient_label' => 'Nhãn thành phần',
    'nutrition_label' => 'Nhãn dinh dưỡng',
    'allergen_label' => 'Thông tin dị ứng',
    _ => 'Ảnh khác',
  };
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 120, child: Text(label)),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}
