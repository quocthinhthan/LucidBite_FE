import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucidbite_fe/app/theme/app_colors.dart';
import 'package:lucidbite_fe/features/home/presentation/providers/backend_health_provider.dart';
import 'package:lucidbite_fe/features/history/presentation/providers/history_provider.dart';
import 'package:lucidbite_fe/features/history/domain/entities/history_entry.dart';
import 'package:lucidbite_fe/shared/widgets/food_card.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(recentHistoryProvider);
    final health = ref.watch(backendHealthProvider);
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(backendHealthProvider);
            await ref.read(historyControllerProvider.notifier).load();
          },
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                sliver: SliverToBoxAdapter(child: _Header(onSearch: () => context.push('/catalog'))),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverToBoxAdapter(child: _SearchBar(onTap: () => context.push('/catalog'))),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                sliver: SliverToBoxAdapter(child: _ScanHero(onScan: () => context.go('/scan'))),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: health.when(
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const _BackendStatus(available: false),
                    data: (available) => _BackendStatus(available: available),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
                sliver: SliverToBoxAdapter(child: _SectionHeader(title: 'Khám phá nhanh', action: 'Xem danh mục', onTap: () => context.push('/catalog'))),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverToBoxAdapter(child: _CategoryRow(onTap: () => context.push('/catalog'))),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 26, 20, 10),
                sliver: SliverToBoxAdapter(child: _SectionHeader(title: 'Lần quét gần đây', action: 'Xem tất cả', onTap: () => context.push('/history'))),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverToBoxAdapter(
                  child: history.when(
                    loading: () => const _LoadingHistory(),
                    error: (_, _) => const _InlineMessage(icon: Icons.cloud_off_outlined, text: 'Chưa tải được lịch sử. Kéo xuống để thử lại.'),
                    data: (items) => items.isEmpty
                        ? const _InlineMessage(icon: Icons.history_rounded, text: 'Chưa có sản phẩm nào được quét trên thiết bị này.')
                        : Column(children: items.take(4).map((item) => _RecentTile(item: item, onTap: () => context.push('/history/${item.sessionId}'))).toList()),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const _HomeNavigationBar(),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onSearch});
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(width: 44, height: 44, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle), child: const Icon(Icons.spa_rounded, color: Colors.white)),
          const SizedBox(width: 12),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Xin chào!', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)), SizedBox(height: 2), Text('Sẵn sàng chọn tốt hơn?', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800))])),
          IconButton(tooltip: 'Tìm sản phẩm', onPressed: onSearch, icon: const Icon(Icons.search_rounded)),
          IconButton(tooltip: 'Hồ sơ', onPressed: () => context.push('/profile'), icon: const Icon(Icons.account_circle_outlined)),
        ],
      );
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.borderSoft)),
          child: const Row(children: [Icon(Icons.search_rounded, color: AppColors.textMuted, size: 21), SizedBox(width: 10), Text('Tìm sản phẩm hoặc thương hiệu...', style: TextStyle(color: AppColors.textMuted, fontSize: 14))]),
        ),
      );
}

class _ScanHero extends StatelessWidget {
  const _ScanHero({required this.onScan});
  final VoidCallback onScan;
  @override
  Widget build(BuildContext context) => FoodCard(
        color: AppColors.primary,
        borderColor: AppColors.primary,
        padding: const EdgeInsets.fromLTRB(20, 20, 16, 18),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Hiểu rõ trước khi chọn', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text('Quét nhãn để xem thành phần, dinh dưỡng và lưu ý quan trọng.', style: TextStyle(color: Colors.white70, height: 1.35)),
            const SizedBox(height: 16),
            FilledButton.icon(onPressed: onScan, style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.primaryDark), icon: const Icon(Icons.center_focus_strong_rounded, size: 18), label: const Text('Quét nhãn')),
          ])),
          const SizedBox(width: 12),
          const Icon(Icons.document_scanner_rounded, color: Colors.white, size: 72),
        ]),
      );
}

class _BackendStatus extends StatelessWidget {
  const _BackendStatus({required this.available});
  final bool available;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(color: available ? AppColors.primarySoft : AppColors.warningSoft, borderRadius: BorderRadius.circular(12)),
        child: Row(children: [Icon(available ? Icons.cloud_done_outlined : Icons.cloud_off_outlined, size: 19, color: available ? AppColors.primaryDark : AppColors.warning), const SizedBox(width: 10), Expanded(child: Text(available ? 'Dịch vụ phân tích đang sẵn sàng' : 'Đang chờ kết nối dịch vụ phân tích', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)))]),
      );
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.action, required this.onTap});
  final String title, action; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(title, style: Theme.of(context).textTheme.titleMedium), TextButton(onPressed: onTap, child: Text(action))]);
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.onTap});
  final VoidCallback onTap;
  static const _categories = [('Đồ uống', Icons.local_drink_outlined), ('Mì ăn liền', Icons.ramen_dining_outlined), ('Bánh kẹo', Icons.cake_outlined), ('Ngũ cốc', Icons.grass_rounded), ('Snack', Icons.fastfood_outlined)];
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _categories
              .map(
                (item) => Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: GestureDetector(
                    onTap: onTap,
                    child: Container(
                      width: 78,
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.borderSoft),
                      ),
                      child: Column(
                        children: [
                          Icon(item.$2, color: AppColors.primary, size: 25),
                          const SizedBox(height: 7),
                          Text(
                            item.$1,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      );
}

class _RecentTile extends StatelessWidget {
  const _RecentTile({required this.item, required this.onTap});
  final HistoryEntry item; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 8), child: FoodCard(onTap: onTap, padding: const EdgeInsets.all(12), child: Row(children: [Container(width: 48, height: 48, decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.inventory_2_outlined, color: AppColors.primary)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)), const SizedBox(height: 4), Text(item.brand ?? 'Chưa rõ thương hiệu', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12))])), if (item.score != null) Text('${item.score!.round()}/100', style: const TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.w800)), const SizedBox(width: 4), const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted)])));
}

class _InlineMessage extends StatelessWidget {
  const _InlineMessage({required this.icon, required this.text});
  final IconData icon; final String text;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 20), child: Row(children: [Icon(icon, color: AppColors.textMuted), const SizedBox(width: 10), Expanded(child: Text(text, style: const TextStyle(color: AppColors.textSecondary)))]));
}

class _LoadingHistory extends StatelessWidget {
  const _LoadingHistory();
  @override
  Widget build(BuildContext context) => const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));
}

class _HomeNavigationBar extends StatelessWidget {
  const _HomeNavigationBar();
  @override
  Widget build(BuildContext context) => NavigationBar(selectedIndex: 0, onDestinationSelected: (index) { switch (index) { case 1: context.push('/history'); case 2: context.go('/scan'); case 3: context.push('/favorites'); case 4: context.push('/profile'); } }, destinations: const [NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Trang chủ'), NavigationDestination(icon: Icon(Icons.history_outlined), selectedIcon: Icon(Icons.history_rounded), label: 'Lịch sử'), NavigationDestination(icon: Icon(Icons.center_focus_weak_rounded), selectedIcon: Icon(Icons.center_focus_strong_rounded), label: 'Quét'), NavigationDestination(icon: Icon(Icons.bookmark_border_rounded), selectedIcon: Icon(Icons.bookmark_rounded), label: 'Đã lưu'), NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Hồ sơ')]);
}
