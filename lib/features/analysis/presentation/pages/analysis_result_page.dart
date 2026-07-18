import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucidbite_fe/app/theme/app_colors.dart';
import 'package:lucidbite_fe/core/errors/app_failure.dart';
import 'package:lucidbite_fe/features/analysis/domain/entities/analysis_result.dart';
import 'package:lucidbite_fe/shared/widgets/food_card.dart';
import 'package:lucidbite_fe/features/scan/presentation/controllers/scan_controller.dart';

class AnalysisResultPage extends StatelessWidget {
  const AnalysisResultPage({super.key, required this.result});

  final AnalysisResult result;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Kết quả phân tích'),
          leading: IconButton(
            tooltip: 'Quay lại',
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/home');
              }
            },
          ),
          actions: [
            Semantics(
              label: 'Chia sẻ kết quả',
              button: true,
              child: IconButton(
                onPressed: () {},
                icon: const Icon(Icons.share_outlined),
              ),
            ),
            Semantics(
              label: 'Lưu sản phẩm',
              button: true,
              child: IconButton(
                onPressed: () {},
                icon: const Icon(Icons.bookmark_border_rounded),
              ),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
          children: [
            if (result.isMock) const _MockBanner(),
            _ProductSummary(result: result),
            const SizedBox(height: 24),
            _Section(
              title: result.servingReference?.isNotEmpty == true
                  ? 'Dinh dưỡng theo ${result.servingReference}'
                  : 'Dinh dưỡng theo nhãn',
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = (constraints.maxWidth - 12) / 2;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: result.nutrition
                        .map((item) => SizedBox(width: width, child: _NutritionCard(item: item)))
                        .toList(),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            _Section(
              title: 'Danh sách thành phần',
              child: FoodCard(
                child: Text(
                  result.ingredients?.trim().isNotEmpty == true
                      ? result.ingredients!
                      : 'Không đọc rõ danh sách thành phần từ ảnh. Hãy chụp cận cảnh phần “Thành phần”.',
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            _Section(
              title: 'Phụ gia và giải thích',
              child: _AdditivesSection(result: result),
            ),
            const SizedBox(height: 24),
            _Section(
              title: 'Lưu ý',
              child: FoodCard(
                color: _levelColor(result.level).withValues(alpha: 0.08),
                borderColor: _levelColor(result.level).withValues(alpha: 0.25),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: _levelColor(result.level),
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        result.warning,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          height: 1.4,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            _Section(
              title: 'Giải thích dễ hiểu',
              child: FoodCard(
                color: AppColors.primarySoft,
                borderColor: AppColors.primary.withValues(alpha: 0.2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.lightbulb_outline_rounded,
                      color: AppColors.primaryDark,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        result.advice,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          height: 1.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            _Section(
              title: 'Nguồn và độ tin cậy',
              child: FoodCard(
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.verified_outlined, size: 18, color: AppColors.primary),
                        SizedBox(width: 8),
                        Text(
                          'Dữ liệu từ nhãn thực phẩm do bạn cung cấp.',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Kết quả mang tính hỗ trợ đọc hiểu nhãn và không thay thế tư vấn chuyên môn.',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: () => context.go('/scan'),
              icon: const Icon(Icons.camera_alt_outlined, size: 18),
              label: const Text('Quét sản phẩm khác'),
            ),
          ],
        ),
      );
}

class _ProductSummary extends StatelessWidget {
  const _ProductSummary({required this.result});

  final AnalysisResult result;

  @override
  Widget build(BuildContext context) => FoodCard(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: AppColors.softShadow,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: result.imagePath != null
                    ? Image.file(File(result.imagePath!), width: 90, height: 90, fit: BoxFit.cover)
                    : result.imageUrl?.isNotEmpty == true
                        ? Image.network(
                            result.imageUrl!,
                            width: 90,
                            height: 90,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => const _ProductImagePlaceholder(),
                          )
                        : const _ProductImagePlaceholder(),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    result.productName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 4),
                  if (result.brand?.isNotEmpty == true)
                    Text(
                      result.brand!,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  if (result.servingReference?.isNotEmpty == true)
                    Text(
                      result.servingReference!,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                  if (result.barcode?.isNotEmpty == true)
                    Text(
                      'Mã vạch: ${result.barcode}',
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                  if (result.savedToDatabase) ...[
                    const SizedBox(height: 4),
                    const Row(
                      children: [
                        Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 14),
                        SizedBox(width: 4),
                        Text(
                          'Đã lưu thông tin sản phẩm',
                          style: TextStyle(
                            color: AppColors.primaryDark,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                  _StatusBadge(result: result),
                ],
              ),
            ),
          ],
        ),
      );
}

class _ProductImagePlaceholder extends StatelessWidget {
  const _ProductImagePlaceholder();

  @override
  Widget build(BuildContext context) => Container(
        width: 90,
        height: 90,
        color: AppColors.primarySoft,
        child: const Icon(
          Icons.ramen_dining_rounded,
          color: AppColors.primary,
          size: 44,
        ),
      );
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.result});

  final AnalysisResult result;

  @override
  Widget build(BuildContext context) {
    final color = _levelColor(result.level);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            '${_levelLabel(result.level)} · ${result.score}/100',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _AdditivesSection extends ConsumerStatefulWidget {
  const _AdditivesSection({required this.result});

  final AnalysisResult result;

  @override
  ConsumerState<_AdditivesSection> createState() => _AdditivesSectionState();
}

class _AdditivesSectionState extends ConsumerState<_AdditivesSection> {
  List<AdditiveDetail>? _details;
  String? _error;
  bool _loading = false;

  Future<void> _explain() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final details = await ref.read(scanRepositoryProvider).explainAdditives(
            productId: widget.result.productId,
            additives: widget.result.additives.join(', '),
          );
      if (mounted) setState(() => _details = details);
    } on AppFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    if (result.additives.isEmpty) {
      return const FoodCard(
        child: Text(
          'Không phát hiện hoặc không đọc rõ phụ gia từ ảnh nhãn.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: result.additives
              .map(
                (item) => Chip(
                  avatar: const Icon(Icons.science_outlined, size: 16, color: AppColors.primary),
                  label: Text(item),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 12),
        if (_details == null && !_loading)
          OutlinedButton.icon(
            onPressed: _explain,
            icon: const Icon(Icons.auto_awesome_outlined, size: 18),
            label: const Text('Giải thích phụ gia'),
          ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
          ),
        if (_error != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_error!, style: const TextStyle(color: AppColors.danger)),
              TextButton(onPressed: _explain, child: const Text('Thử lại')),
            ],
          ),
        if (_details != null && _details!.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'Chưa có thông tin giải thích chi tiết cho các phụ gia này.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ...?_details?.map(
          (detail) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: FoodCard(
              color: _concernColor(detail.concernLevel).withValues(alpha: 0.05),
              borderColor: _concernColor(detail.concernLevel).withValues(alpha: 0.2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: _concernColor(detail.concernLevel),
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${detail.code} · ${detail.name}',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          detail.description,
                          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          detail.concernLevel,
                          style: TextStyle(
                            color: _concernColor(detail.concernLevel),
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          child,
        ],
      );
}

class _NutritionCard extends StatelessWidget {
  const _NutritionCard({required this.item});

  final NutritionValue item;

  @override
  Widget build(BuildContext context) {
    final isWarning = item.isWarning;
    final color = isWarning ? AppColors.warning : AppColors.primary;
    final bgColor = isWarning ? AppColors.warningSoft : AppColors.primarySoft;

    return FoodCard(
      padding: const EdgeInsets.all(14),
      color: isWarning ? AppColors.warningSoft.withValues(alpha: 0.5) : AppColors.surface,
      borderColor: isWarning ? AppColors.warning.withValues(alpha: 0.3) : AppColors.borderSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isWarning ? Icons.warning_amber_rounded : Icons.monitor_heart_outlined,
                  color: color,
                  size: 20,
                ),
              ),
              if (isWarning)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.warningSoft,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
                  ),
                  child: const Text(
                    'Cao',
                    style: TextStyle(
                      color: AppColors.warning,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            item.label,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            item.value == null ? 'Không đọc rõ' : '${item.value} ${item.unit}',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: item.value == null ? AppColors.textMuted : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _MockBanner extends StatelessWidget {
  const _MockBanner();

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.infoSoft,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.info.withValues(alpha: 0.2)),
        ),
        child: const Row(
          children: [
            Icon(Icons.info_outline_rounded, size: 18, color: AppColors.info),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Dữ liệu minh hoạ từ lịch sử mẫu, không phải kết quả phân tích mới.',
                style: TextStyle(
                  color: AppColors.info,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
}

Color _levelColor(HealthLevel level) => switch (level) {
      HealthLevel.green => AppColors.primary,
      HealthLevel.yellow => AppColors.warning,
      HealthLevel.red => AppColors.danger,
      HealthLevel.unknown => AppColors.info,
    };

String _levelLabel(HealthLevel level) => switch (level) {
      HealthLevel.green => 'Tương đối tốt',
      HealthLevel.yellow => 'Nên cân nhắc',
      HealthLevel.red => 'Nên hạn chế',
      HealthLevel.unknown => 'Chưa đủ dữ liệu',
    };

Color _concernColor(String concern) => switch (concern.toLowerCase()) {
      'an toàn' => AppColors.primary,
      'cần hạn chế' => AppColors.danger,
      _ => AppColors.warning,
    };

