import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucidbite_fe/core/storage/device_id_store.dart';
import 'package:lucidbite_fe/core/errors/app_failure.dart';
import 'package:lucidbite_fe/features/analysis/domain/entities/analysis_result.dart';
import 'package:lucidbite_fe/features/scan/data/datasources/scan_remote_data_source.dart';
import 'package:lucidbite_fe/features/scan/data/repositories/scan_repository_impl.dart';
import 'package:lucidbite_fe/features/scan/domain/repositories/scan_repository.dart';

enum ScanStage { preparing, ready, preview, uploading, success, failure, unavailable }

class ScanState {
  const ScanState({this.stage = ScanStage.preparing, this.camera, this.imagePath, this.result, this.message});
  final ScanStage stage;
  final CameraController? camera;
  final String? imagePath;
  final AnalysisResult? result;
  final String? message;
  ScanState copyWith({ScanStage? stage, CameraController? camera, String? imagePath, AnalysisResult? result, String? message}) => ScanState(
    stage: stage ?? this.stage, camera: camera ?? this.camera, imagePath: imagePath ?? this.imagePath,
    result: result ?? this.result, message: message,
  );
}

final scanRepositoryProvider = Provider<ScanRepository>((ref) => ScanRepositoryImpl(ScanRemoteDataSource()));
final deviceIdStoreProvider = Provider<DeviceIdStore>((ref) => DeviceIdStore());
final scanControllerProvider = StateNotifierProvider.autoDispose<ScanController, ScanState>((ref) {
  return ScanController(ref.read(scanRepositoryProvider), ref.read(deviceIdStoreProvider));
});

class ScanController extends StateNotifier<ScanState> {
  ScanController(this._repository, this._deviceIdStore) : super(const ScanState());
  final ScanRepository _repository;
  final DeviceIdStore _deviceIdStore;
  CameraController? _camera;

  Future<void> initialize() async {
    if (_camera != null) return;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) { state = const ScanState(stage: ScanStage.unavailable, message: 'Thiết bị không có camera khả dụng.'); return; }
      _camera = CameraController(cameras.first, ResolutionPreset.high, enableAudio: false);
      await _camera!.initialize();
      state = ScanState(stage: ScanStage.ready, camera: _camera);
    } on CameraException catch (error) {
      state = ScanState(stage: ScanStage.unavailable, message: error.code == 'CameraAccessDenied' ? 'Bạn cần cho phép dùng camera để quét nhãn.' : 'Không thể mở camera. Vui lòng thử lại.');
    } catch (_) { state = const ScanState(stage: ScanStage.unavailable, message: 'Không thể khởi tạo camera.'); }
  }

  Future<void> toggleFlash() async {
    final camera = _camera;
    if (camera == null) return;
    final next = camera.value.flashMode == FlashMode.torch ? FlashMode.off : FlashMode.torch;
    await camera.setFlashMode(next);
    state = state.copyWith();
  }

  Future<void> capture() async {
    final camera = _camera;
    if (camera == null || camera.value.isTakingPicture) return;
    try {
      final image = await camera.takePicture();
      state = state.copyWith(stage: ScanStage.preview, imagePath: image.path);
    } on CameraException { state = state.copyWith(stage: ScanStage.failure, message: 'Không thể chụp ảnh. Vui lòng thử lại.'); }
  }

  void retake() => state = ScanState(stage: ScanStage.ready, camera: _camera);

  Future<void> analyze() async {
    final imagePath = state.imagePath;
    if (imagePath == null || !File(imagePath).existsSync()) return;
    state = state.copyWith(stage: ScanStage.uploading);
    try {
      final result = await _repository.analyzeLabel(
        imagePath: imagePath,
        deviceId: await _deviceIdStore.getOrCreate(),
      );
      state = state.copyWith(stage: ScanStage.success, result: result);
    } on AppFailure catch (failure) { state = state.copyWith(stage: ScanStage.failure, message: failure.message); }
  }

  @override
  void dispose() { _camera?.dispose(); super.dispose(); }
}
