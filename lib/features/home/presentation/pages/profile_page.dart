import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucidbite_fe/app/theme/app_colors.dart';
import 'package:lucidbite_fe/shared/widgets/food_card.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('H\u1ed3 s\u01a1')),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          FoodCard(
            color: AppColors.primarySoft,
            borderColor: AppColors.primarySoft,
            child: Row(children: [
              Container(width: 58, height: 58, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle), child: const Icon(Icons.person_rounded, color: Colors.white, size: 30)),
              const SizedBox(width: 14),
              const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Ng\u01b0\u1eddi d\u00f9ng LucidBite', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)), SizedBox(height: 5), Text('D\u1eef li\u1ec7u \u0111\u01b0\u1ee3c l\u01b0u theo thi\u1ebft b\u1ecb', style: TextStyle(color: AppColors.textSecondary, fontSize: 12))]),
            ]),
          ),
          const SizedBox(height: 24),
          Text('C\u00e0i \u0111\u1eb7t c\u00e1 nh\u00e2n', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          FoodCard(child: Column(children: [
            ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.language_rounded, color: AppColors.primary), title: const Text('Ng\u00f4n ng\u1eef'), subtitle: const Text('Ti\u1ebfng Vi\u1ec7t'), trailing: const Icon(Icons.chevron_right_rounded)),
            const Divider(height: 1),
            ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.notifications_none_rounded, color: AppColors.primary), title: const Text('Th\u00f4ng b\u00e1o'), subtitle: const Text('\u0110ang b\u1eadt'), trailing: Switch(value: true, onChanged: (_) {})),
          ])),
          const SizedBox(height: 20),
          Text('M\u1ee5c ti\u00eau s\u1ee9c kh\u1ecfe', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          const FoodCard(color: AppColors.infoSoft, child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(Icons.tune_rounded, color: AppColors.info), SizedBox(width: 12), Expanded(child: Text('B\u1ea1n c\u00f3 th\u1ec3 th\u00eam d\u1ecb \u1ee9ng, ch\u1ebf \u0111\u1ed9 \u0103n ho\u1eb7c m\u1ee5c ti\u00eau sau. \u0110\u00e2y l\u00e0 th\u00f4ng tin t\u00f9y ch\u1ecdn v\u00e0 kh\u00f4ng thay th\u1ebf t\u01b0 v\u1ea5n y khoa.', style: TextStyle(height: 1.4)))])),
          const SizedBox(height: 24),
          OutlinedButton.icon(onPressed: () => context.push('/catalog'), icon: const Icon(Icons.menu_book_outlined), label: const Text('Kh\u00e1m ph\u00e1 danh m\u1ee5c s\u1ea3n ph\u1ea9m')),
        ]),
      );
}
