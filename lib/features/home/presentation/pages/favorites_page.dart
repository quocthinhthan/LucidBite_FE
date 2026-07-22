import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucidbite_fe/shared/widgets/state_views.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('\u0110\u00e3 l\u01b0u')),
        body: AppEmptyView(
          title: 'Ch\u01b0a c\u00f3 s\u1ea3n ph\u1ea9m \u0111\u00e3 l\u01b0u',
          description: 'L\u01b0u s\u1ea3n ph\u1ea9m ho\u1eb7c th\u00e0nh ph\u1ea7n t\u1eeb m\u00e0n h\u00ecnh k\u1ebft qu\u1ea3 \u0111\u1ec3 xem l\u1ea1i nhanh h\u01a1n.',
          actionLabel: 'Qu\u00e9t s\u1ea3n ph\u1ea9m',
          onAction: () => context.go('/scan'),
        ),
      );
}
