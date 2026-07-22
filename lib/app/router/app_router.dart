import 'package:go_router/go_router.dart';
import 'package:lucidbite_fe/features/analysis/domain/entities/analysis_result.dart';
import 'package:lucidbite_fe/features/analysis/presentation/pages/analysis_result_page.dart';
import 'package:lucidbite_fe/features/home/presentation/pages/home_page.dart';
import 'package:lucidbite_fe/features/scan/presentation/pages/scan_page.dart';
import 'package:lucidbite_fe/features/scan/presentation/pages/barcode_scan_page.dart';
import 'package:lucidbite_fe/features/history/presentation/pages/history_page.dart';
import 'package:lucidbite_fe/features/history/presentation/pages/history_detail_page.dart';
import 'package:lucidbite_fe/features/catalog/presentation/pages/catalog_page.dart';
import 'package:lucidbite_fe/features/catalog/presentation/pages/ingredient_detail_page.dart';
import 'package:lucidbite_fe/features/home/presentation/pages/favorites_page.dart';
import 'package:lucidbite_fe/features/home/presentation/pages/profile_page.dart';

final appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    GoRoute(path: '/home', builder: (context, state) => const HomePage()),
    GoRoute(path: '/history', builder: (context, state) => const HistoryPage()),
    GoRoute(
      path: '/history/:sessionId',
      builder: (context, state) => HistoryDetailPage(
        sessionId: state.pathParameters['sessionId']!,
      ),
    ),
    GoRoute(path: '/catalog', builder: (context, state) => const CatalogPage()),
    GoRoute(
      path: '/catalog/:barcode',
      builder: (context, state) => CatalogProductPage(barcode: state.pathParameters['barcode']!),
    ),
    GoRoute(
      path: '/ingredients/:ingredientId',
      builder: (context, state) => IngredientDetailPage(ingredientId: state.pathParameters['ingredientId']!),
    ),
    GoRoute(path: '/scan', builder: (context, state) => const ScanPage()),
    GoRoute(path: '/favorites', builder: (context, state) => const FavoritesPage()),
    GoRoute(path: '/profile', builder: (context, state) => const ProfilePage()),
    GoRoute(path: '/scan/barcode', builder: (context, state) => const BarcodeScanPage()),
    GoRoute(
      path: '/analysis',
      builder: (context, state) => AnalysisResultPage(result: state.extra! as AnalysisResult),
    ),
  ],
);
