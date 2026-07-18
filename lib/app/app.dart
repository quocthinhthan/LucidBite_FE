import 'package:flutter/material.dart';
import 'package:lucidbite_fe/app/router/app_router.dart';
import 'package:lucidbite_fe/app/theme/app_theme.dart';

class FoodIntelligenceApp extends StatelessWidget {
  const FoodIntelligenceApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Food Intelligence',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    routerConfig: appRouter,
  );
}
