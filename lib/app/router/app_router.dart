import 'package:go_router/go_router.dart';
import 'package:lucidbite_fe/features/analysis/domain/entities/analysis_result.dart';
import 'package:lucidbite_fe/features/analysis/presentation/pages/analysis_result_page.dart';
import 'package:lucidbite_fe/features/home/presentation/pages/home_page.dart';
import 'package:lucidbite_fe/features/scan/presentation/pages/scan_page.dart';
import 'package:lucidbite_fe/features/scan/presentation/pages/barcode_scan_page.dart';

final appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    GoRoute(path: '/home', builder: (context, state) => const HomePage()),
    GoRoute(path: '/scan', builder: (context, state) => const ScanPage()),
    GoRoute(path: '/scan/barcode', builder: (context, state) => const BarcodeScanPage()),
    GoRoute(
      path: '/analysis',
      builder: (context, state) => AnalysisResultPage(result: state.extra! as AnalysisResult),
    ),
  ],
);

