import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucidbite_fe/features/history/data/history_api.dart';
import 'package:lucidbite_fe/features/history/domain/entities/history_entry.dart';
import 'package:lucidbite_fe/features/analysis/domain/entities/analysis_result.dart';
import 'package:lucidbite_fe/features/scan/presentation/controllers/scan_controller.dart';

class HistoryState {
  const HistoryState({
    this.items = const [],
    this.page = 0,
    this.totalPages = 1,
    this.loading = false,
    this.loadingMore = false,
    this.error,
  });

  final List<HistoryEntry> items;
  final int page;
  final int totalPages;
  final bool loading;
  final bool loadingMore;
  final Object? error;
  bool get canLoadMore => page < totalPages;

  HistoryState copyWith({
    List<HistoryEntry>? items,
    int? page,
    int? totalPages,
    bool? loading,
    bool? loadingMore,
    Object? error,
    bool clearError = false,
  }) => HistoryState(
    items: items ?? this.items,
    page: page ?? this.page,
    totalPages: totalPages ?? this.totalPages,
    loading: loading ?? this.loading,
    loadingMore: loadingMore ?? this.loadingMore,
    error: clearError ? null : error ?? this.error,
  );
}

final historyApiProvider = Provider<HistoryApi>((ref) => HistoryApi());

final historyControllerProvider =
    StateNotifierProvider.autoDispose<HistoryController, HistoryState>((ref) {
      final controller = HistoryController(ref.read(historyApiProvider));
      controller.load();
      return controller;
    });

final recentHistoryProvider = Provider<AsyncValue<List<HistoryEntry>>>((ref) {
  final state = ref.watch(historyControllerProvider);
  if (state.loading && state.items.isEmpty) return const AsyncLoading();
  if (state.error != null && state.items.isEmpty) {
    return AsyncError(state.error!, StackTrace.current);
  }
  return AsyncData(state.items.take(8).toList());
});

final historyDetailProvider = FutureProvider.autoDispose
    .family<HistoryDetail, String>(
      (ref, sessionId) => ref.read(historyApiProvider).getDetail(sessionId),
    );

final historyResultProvider = FutureProvider.autoDispose
    .family<AnalysisResult, String>((ref, sessionId) async {
      final deviceId = await ref.read(deviceIdStoreProvider).getOrCreate();
      return ref
          .read(scanRepositoryProvider)
          .getCompletedScanResult(sessionId: sessionId, deviceId: deviceId);
    });

class HistoryController extends StateNotifier<HistoryState> {
  HistoryController(this._api) : super(const HistoryState());

  final HistoryApi _api;

  Future<void> load() async {
    if (state.loading) return;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final result = await _api.getHistory(page: 1);
      state = HistoryState(
        items: result.items,
        page: result.meta.page,
        totalPages: result.meta.totalPages,
      );
    } catch (error) {
      state = state.copyWith(loading: false, error: error);
    }
  }

  Future<void> loadMore() async {
    if (state.loading || state.loadingMore || !state.canLoadMore) return;
    state = state.copyWith(loadingMore: true, clearError: true);
    try {
      final result = await _api.getHistory(page: state.page + 1);
      state = state.copyWith(
        items: [...state.items, ...result.items],
        page: result.meta.page,
        totalPages: result.meta.totalPages,
        loadingMore: false,
      );
    } catch (error) {
      state = state.copyWith(loadingMore: false, error: error);
    }
  }

  Future<void> delete(String sessionId) async {
    await _api.delete(sessionId);
    state = state.copyWith(
      items: state.items.where((item) => item.sessionId != sessionId).toList(),
    );
  }
}
