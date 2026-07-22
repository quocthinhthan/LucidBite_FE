import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucidbite_fe/app/theme/app_colors.dart';
import 'package:lucidbite_fe/core/errors/app_failure.dart';
import 'package:lucidbite_fe/features/analysis/domain/entities/analysis_result.dart';
import 'package:lucidbite_fe/shared/widgets/food_card.dart';
import 'package:lucidbite_fe/features/scan/presentation/controllers/scan_controller.dart';
import 'package:lucidbite_fe/features/feedback/data/feedback_api.dart';
import 'package:lucidbite_fe/core/storage/device_id_store.dart';

class AnalysisResultPage extends StatelessWidget {
  const AnalysisResultPage({super.key, required this.result});

  final AnalysisResult result;

  @override
  Widget build(BuildContext context) {
    final levelColor = _levelColor(result.level);
    final levelLabel = _levelLabel(result.level);

    return Scaffold(
      backgroundColor: AppColors.background,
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
          IconButton(
            tooltip: 'Báo lỗi dữ liệu',
            icon: const Icon(Icons.flag_outlined),
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => _FeedbackSheet(result: result),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          // Hero Product Assessment Card (Matching Reference Layout)
          _ProductSummaryCard(
            result: result,
            levelColor: levelColor,
            levelLabel: levelLabel,
          ),

          const SizedBox(height: 22),

          // Nutrition Values Section with Horizontal Scroll Cards (Matching Reference Layout)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                result.servingReference?.isNotEmpty == true
                    ? 'Giá trị dinh dưỡng (${result.servingReference})'
                    : 'Giá trị dinh dưỡng (trên nhãn)',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              GestureDetector(
                onTap: () {},
                child: const Row(
                  children: [
                    Text(
                      'Chi tiết',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (result.nutrition.isEmpty)
            const FoodCard(
              child: Text(
                'Backend chưa có dữ liệu dinh dưỡng để hiển thị cho sản phẩm này.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
            )
          else
             GridView.builder(
               shrinkWrap: true,
               physics: const NeverScrollableScrollPhysics(),
               itemCount: result.nutrition.length,
               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                 crossAxisCount: 2,
                 crossAxisSpacing: 10,
                 mainAxisSpacing: 10,
                 mainAxisExtent: 118,
               ),
               itemBuilder: (context, index) => _NutritionMetricCard(
                 item: result.nutrition[index],
               ),
             ),

          const SizedBox(height: 22),

          // Main Ingredients Section
          const Text(
            'Thành phần chính',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          _IngredientsSection(result: result),

          if (result.missingFields.isNotEmpty) ...[
            const SizedBox(height: 12),
            FoodCard(
              color: AppColors.warning.withValues(alpha: 0.08),
              borderColor: AppColors.warning.withValues(alpha: 0.24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.visibility_off_outlined,
                    color: AppColors.warning,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Chưa đọc được: ${result.missingFields.join(', ')}.',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 22),

          // Additives & Explanation Section
          _Section(
            title: 'Phụ gia và giải thích',
            child: _AdditivesSection(result: result),
          ),

          const SizedBox(height: 22),

          // Caution / Warning Alert Card (Matching Reference Warning Section)
          const Text(
            'Cảnh báo',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          FoodCard(
            color: levelColor.withValues(alpha: 0.08),
            borderColor: levelColor.withValues(alpha: 0.25),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, color: levelColor, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    result.warning,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      height: 1.45,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (result.findings.isNotEmpty) ...[
            const SizedBox(height: 10),
            ...result.findings.map(
              (finding) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FoodCard(
                  color: _findingColor(
                    finding.severity,
                  ).withValues(alpha: 0.08),
                  borderColor: _findingColor(
                    finding.severity,
                  ).withValues(alpha: 0.22),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: _findingColor(finding.severity),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              finding.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (finding.type.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Loại: ${finding.type}',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                            if (finding.description?.isNotEmpty == true) ...[
                              const SizedBox(height: 4),
                              Text(
                                finding.description!,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  height: 1.4,
                                ),
                              ),
                            ],
                            if (finding.evidence.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              ...finding.evidence.entries.map(
                                (entry) => Padding(
                                  padding: const EdgeInsets.only(bottom: 2),
                                  child: Text(
                                     _evidenceLine(entry.key, entry.value),
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],

          const SizedBox(height: 22),

          // Practical Advice Banner (Matching Reference "Lời khuyên cho bạn")
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.eco_rounded,
                    color: AppColors.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Lời khuyên cho bạn',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        result.advice,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // Source and Trust Disclaimer Card
          FoodCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.verified_outlined,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: const Text(
                        'Dữ liệu từ nhãn thực phẩm do bạn cung cấp.',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  result.disclaimer ??
                      'Kết quả mang tính hỗ trợ đọc hiểu nhãn và không thay thế tư vấn chuyên môn.',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // Bottom Action Button
          FilledButton.icon(
            onPressed: () => context.go('/scan'),
            icon: const Icon(Icons.camera_alt_outlined, size: 18),
            label: const Text('Quét sản phẩm khác'),
          ),
        ],
      ),
    );
  }
}

// Product Hero Card with Score Gauge Ring
class _ProductSummaryCard extends StatelessWidget {
  const _ProductSummaryCard({
    required this.result,
    required this.levelColor,
    required this.levelLabel,
  });

  final AnalysisResult result;
  final Color levelColor;
  final String levelLabel;

  @override
  Widget build(BuildContext context) {
    final hasScore = result.level != HealthLevel.unknown;
    final score = result.score.clamp(0, 100);

    return FoodCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Image
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 76,
                  height: 88,
                  color: AppColors.primarySoft,
                  child: result.imagePath != null
                      ? Image.file(
                          File(result.imagePath!),
                          width: 76,
                          height: 88,
                          fit: BoxFit.cover,
                        )
                      : result.imageUrl?.isNotEmpty == true
                      ? Image.network(
                          result.imageUrl!,
                          width: 76,
                          height: 88,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const _ProductImagePlaceholder(),
                        )
                      : const _ProductImagePlaceholder(),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            result.productName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.textMuted,
                          size: 22,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    if (result.brand?.isNotEmpty == true)
                      Text(
                        result.brand!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: 10),
                    // Health Status Badge Box with Progress Ring Gauge (Matching Reference)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: levelColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 36,
                            height: 36,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                CircularProgressIndicator(
                                   value: hasScore ? score / 100 : 0,
                                  strokeWidth: 3.5,
                                  color: levelColor,
                                  backgroundColor: Colors.white,
                                ),
                                Text(
                                   hasScore ? '$score' : '—',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: levelColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      levelLabel,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: levelColor,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.check_circle_rounded,
                                      color: levelColor,
                                      size: 14,
                                    ),
                                  ],
                                ),
                                const Text(
                                  'Dựa trên thành phần và hàm lượng',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: AppColors.textSecondary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProductImagePlaceholder extends StatelessWidget {
  const _ProductImagePlaceholder();

  @override
  Widget build(BuildContext context) => Container(
    width: 76,
    height: 88,
    color: AppColors.primarySoft,
    child: const Icon(
      Icons.local_drink_rounded,
      color: AppColors.primary,
      size: 40,
    ),
  );
}

class _IngredientsSection extends StatelessWidget {
  const _IngredientsSection({required this.result});

  final AnalysisResult result;

  @override
  Widget build(BuildContext context) {
    if (result.ingredientDetails.isEmpty) {
      return FoodCard(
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
      );
    }

    return _CompactIngredients(result: result); /*
      children: result.ingredientDetails
          .map(
            (ingredient) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: FoodCard(
                onTap: ingredient.id == null
                    ? null
                    : () => context.push('/ingredients/${ingredient.id}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ingredient.nameVi ??
                          ingredient.canonicalName ??
                          ingredient.rawName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    if ((ingredient.nameVi ?? ingredient.canonicalName) !=
                            null &&
                        ingredient.rawName !=
                            (ingredient.nameVi ??
                                ingredient.canonicalName)) ...[
                      const SizedBox(height: 3),
                      Text(
                        ingredient.rawName,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                    if (ingredient.eNumber?.isNotEmpty == true ||
                        ingredient.purpose?.isNotEmpty == true ||
                        ingredient.attentionLevel?.isNotEmpty == true) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (ingredient.eNumber?.isNotEmpty == true)
                            Chip(label: Text(ingredient.eNumber!)),
                          if (ingredient.purpose?.isNotEmpty == true)
                            Chip(label: Text(ingredient.purpose!)),
                          if (ingredient.attentionLevel?.isNotEmpty == true)
                            Chip(
                              label: Text(ingredient.attentionLevel!),
                              backgroundColor: _concernColor(
                                ingredient.attentionLevel!,
                              ).withValues(alpha: 0.1),
                            ),
                          if (ingredient.confidence != null)
                            Chip(
                              label: Text(
                                'Độ tin cậy ${(ingredient.confidence! * 100).round()}%',
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          )
          .toList(),
    );
    */
  }
}

class _CompactIngredients extends StatelessWidget {
  const _CompactIngredients({required this.result});
  final AnalysisResult result;

  @override
  Widget build(BuildContext context) => Column(
        children: result.ingredientDetails
            .map((ingredient) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: FoodCard(
                    padding: EdgeInsets.zero,
                    onTap: null,
                    child: ExpansionTile(
                      tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                      childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                      leading: CircleAvatar(
                        radius: 16,
                        backgroundColor: AppColors.primarySoft,
                        child: Text(ingredient.eNumber?.replaceFirst('E', '') ?? '•', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.primaryDark)),
                      ),
                      title: Text(ingredient.nameVi ?? ingredient.canonicalName ?? ingredient.rawName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                      subtitle: Text(ingredient.rawName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                      children: [
                        if (ingredient.purpose?.isNotEmpty == true) _IngredientDetailLine(label: 'Vai trò', value: ingredient.purpose!),
                        if (ingredient.attentionLevel?.isNotEmpty == true) _IngredientDetailLine(label: 'Mức cần lưu ý', value: ingredient.attentionLevel!),
                        if (ingredient.confidence != null) _IngredientDetailLine(label: 'Độ tin cậy', value: '${(ingredient.confidence! * 100).round()}%'),
                        if (ingredient.purpose?.isEmpty != false && ingredient.attentionLevel?.isEmpty != false && ingredient.confidence == null)
                          const Align(alignment: Alignment.centerLeft, child: Text('Chưa có thêm giải thích cho thành phần này.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13))),
                      ],
                    ),
                  ),
                ))
            .toList(),
      );
}

class _IngredientDetailLine extends StatelessWidget {
  const _IngredientDetailLine({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 7),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [SizedBox(width: 104, child: Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12))), Expanded(child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)))]),
      );
}

// Nutrition Metric Card Component (Matching Reference Card Row)
class _NutritionMetricCard extends StatelessWidget {
  const _NutritionMetricCard({required this.item});

  final NutritionValue item;

  @override
  Widget build(BuildContext context) {
    final (icon, iconColor) = _getNutritionIcon(item.label);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSoft),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              item.value == null
                  ? 'Không đọc rõ'
                  : '${item.value} ${item.unit}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: item.value == null
                    ? AppColors.textMuted
                    : AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            item.label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (item.basisType?.isNotEmpty == true)
            Text(
              _nutritionBasisLabel(item.basisType!),
              style: const TextStyle(fontSize: 9, color: AppColors.textMuted),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }

  (IconData, Color) _getNutritionIcon(String label) {
    final lower = label.toLowerCase();
    if (lower.contains('năng lượng') ||
        lower.contains('calo') ||
        lower.contains('kcal')) {
      return (Icons.local_fire_department_rounded, AppColors.energyOrange);
    }
    if (lower.contains('đường') || lower.contains('sugar')) {
      return (Icons.grid_view_rounded, AppColors.sugarPink);
    }
    if (lower.contains('natri') ||
        lower.contains('muối') ||
        lower.contains('sodium')) {
      return (Icons.science_rounded, AppColors.sodiumTeal);
    }
    if (lower.contains('đạm') || lower.contains('protein')) {
      return (Icons.fitness_center_rounded, AppColors.proteinGreen);
    }
    if (lower.contains('béo') || lower.contains('fat')) {
      return (Icons.water_drop_rounded, AppColors.fatGold);
    }
    return (Icons.monitor_heart_outlined, AppColors.primary);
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
      final details = await ref
          .read(scanRepositoryProvider)
          .explainAdditives(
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
                  avatar: const Icon(
                    Icons.science_outlined,
                    size: 16,
                    color: AppColors.primary,
                  ),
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
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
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
              borderColor: _concernColor(
                detail.concernLevel,
              ).withValues(alpha: 0.2),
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
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          detail.description,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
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

class _FeedbackSheet extends StatefulWidget {
  const _FeedbackSheet({required this.result});
  final AnalysisResult result;

  @override
  State<_FeedbackSheet> createState() => _FeedbackSheetState();
}

class _FeedbackSheetState extends State<_FeedbackSheet> {
  static const _types = <String, String>{
    'wrong_product': 'Sai sản phẩm',
    'wrong_nutrition': 'Sai dinh dưỡng',
    'wrong_ingredient': 'Sai thành phần',
    'wrong_image': 'Sai ảnh',
    'barcode_mismatch': 'Sai mã vạch',
    'outdated_formula': 'Công thức đã thay đổi',
    'missing_product': 'Thiếu sản phẩm',
    'other': 'Khác',
  };

  final _description = TextEditingController();
  final _proposedData = TextEditingController();
  String _type = 'other';
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _description.dispose();
    _proposedData.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    Map<String, dynamic>? proposedData;
    final rawProposedData = _proposedData.text.trim();
    if (rawProposedData.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawProposedData);
        if (decoded is! Map) throw const FormatException();
        proposedData = decoded.cast<String, dynamic>();
      } on FormatException {
        setState(
          () => _error = 'Dữ liệu đề xuất phải là một JSON object hợp lệ.',
        );
        return;
      }
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await FeedbackApi().submit(
        deviceId: await DeviceIdStore().getOrCreate(),
        productId: widget.result.productId,
        scanSessionId: widget.result.scanSessionId,
        feedbackType: _type,
        description: _description.text,
        proposedData: proposedData,
      );
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã gửi phản hồi. Cảm ơn bạn!')),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Không thể gửi phản hồi. Vui lòng thử lại.');
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Báo lỗi dữ liệu',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _type,
            items: _types.entries
                .map(
                  (entry) => DropdownMenuItem(
                    value: entry.key,
                    child: Text(entry.value),
                  ),
                )
                .toList(),
            onChanged: _submitting
                ? null
                : (value) => setState(() => _type = value ?? 'other'),
            decoration: const InputDecoration(labelText: 'Loại phản hồi'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _description,
            enabled: !_submitting,
            maxLength: 2000,
            minLines: 3,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Mô tả (không bắt buộc)',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _proposedData,
            enabled: !_submitting,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Dữ liệu đúng đề xuất (JSON, không bắt buộc)',
              hintText: '{"sodium": 850}',
            ),
          ),
          if (_error != null)
            Text(_error!, style: const TextStyle(color: AppColors.danger)),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _submitting ? null : _submit,
              child: _submitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Gửi phản hồi'),
            ),
          ),
        ],
      ),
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

Color _findingColor(String severity) => switch (severity.toLowerCase()) {
  'high' || 'critical' || 'danger' => AppColors.danger,
  'medium' || 'warning' || 'caution' => AppColors.warning,
  _ => AppColors.info,
};

String _nutritionBasisLabel(String basisType) => switch (basisType) {
  'per_100g' => 'mỗi 100 g',
  'per_100ml' => 'mỗi 100 ml',
  'per_serving' => 'mỗi khẩu phần',
  'per_package' => 'mỗi gói',
  _ => basisType,
};

String _evidenceLine(String key, dynamic value) => '${_humanizeKey(key)}: ${_formatEvidence(value)}';

String _formatEvidence(dynamic value) {
  if (value is Map) {
    return value.entries
        .map((entry) => '${_humanizeKey('${entry.key}')}: ${_formatEvidence(entry.value)}')
        .join(' · ');
  }
  if (value is List) {
    return value.map(_formatEvidence).join(', ');
  }
  final text = '$value';
  return text.length > 240 ? '${text.substring(0, 237)}...' : text;
}

String _humanizeKey(String key) => switch (key) {
  'items' => 'Thành phần liên quan',
  'statements' => 'Thông tin trên nhãn',
  'text' => 'Nội dung',
  'rawName' => 'Tên trên nhãn',
  'eNumber' => 'Mã phụ gia',
  'ingredientType' => 'Nhóm',
  'declarationType' => 'Cách ghi nhãn',
  _ => key.replaceAll('_', ' '),
};
