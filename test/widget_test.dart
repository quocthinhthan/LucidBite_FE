import 'package:flutter_test/flutter_test.dart';
import 'package:lucidbite_fe/features/analysis/domain/entities/analysis_result.dart';
import 'package:lucidbite_fe/features/analysis/presentation/pages/analysis_result_page.dart';
import 'package:lucidbite_fe/features/home/presentation/pages/home_page.dart';
import 'package:lucidbite_fe/features/home/presentation/providers/backend_health_provider.dart';
import 'package:lucidbite_fe/features/history/domain/entities/history_entry.dart';
import 'package:lucidbite_fe/features/history/presentation/providers/history_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('Home displays scan action', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          backendHealthProvider.overrideWith((ref) => Future.value(true)),
          recentHistoryProvider.overrideWithValue(
            const AsyncData<List<HistoryEntry>>([]),
          ),
        ],
        child: const MaterialApp(home: HomePage()),
      ),
    );
    await tester.pump();
    expect(find.text('Bắt đầu quét'), findsOneWidget);
  });

  testWidgets('Result handles missing nutrition value', (tester) async {
    const result = AnalysisResult(
      productName: 'Nhãn dài để kiểm tra hiển thị tiếng Việt',
      score: 0,
      level: HealthLevel.unknown,
      warning: 'Không đọc rõ một số thông tin.',
      advice: 'Hãy chụp lại ảnh rõ hơn.',
      nutrition: [NutritionValue(label: 'Chất xơ', value: null, unit: 'g')],
      additives: [],
    );
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: AnalysisResultPage(result: result)),
      ),
    );
    expect(find.text('Không đọc rõ'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
