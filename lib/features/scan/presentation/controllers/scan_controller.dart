import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucidbite_fe/core/storage/device_id_store.dart';
import 'package:lucidbite_fe/core/errors/app_failure.dart';
import 'package:lucidbite_fe/features/analysis/domain/entities/analysis_result.dart';
import 'package:lucidbite_fe/features/scan/data/datasources/scan_remote_data_source.dart';
import 'package:lucidbite_fe/features/scan/data/repositories/scan_repository_impl.dart';
import 'package:lucidbite_fe/features/scan/domain/repositories/scan_repository.dart';
import 'package:lucidbite_fe/features/scan/domain/entities/scan_session.dart';

enum ScanStage {
  preparing,
  ready,
  preview,
  uploading,
  confirming,
  success,
  failure,
  unavailable,
}

class ScanState {
  const ScanState({
    this.stage = ScanStage.preparing,
    this.camera,
    this.imagePath,
    this.result,
    this.message,
    this.sessionId,
    this.capturedImages = const [],
    this.captureType = 'front',
  });
  final ScanStage stage;
  final CameraController? camera;
  final String? imagePath;
  final AnalysisResult? result;
  final String? message;
  final String? sessionId;
  final List<ScanImageInput> capturedImages;
  final String captureType;
  ScanState copyWith({
    ScanStage? stage,
    CameraController? camera,
    String? imagePath,
    AnalysisResult? result,
    String? message,
    String? sessionId,
    List<ScanImageInput>? capturedImages,
    String? captureType,
  }) => ScanState(
    stage: stage ?? this.stage,
    camera: camera ?? this.camera,
    imagePath: imagePath ?? this.imagePath,
    result: result ?? this.result,
    message: message,
    sessionId: sessionId ?? this.sessionId,
    capturedImages: capturedImages ?? this.capturedImages,
    captureType: captureType ?? this.captureType,
  );
}

final scanRepositoryProvider = Provider<ScanRepository>(
  (ref) => ScanRepositoryImpl(ScanRemoteDataSource()),
);
final deviceIdStoreProvider = Provider<DeviceIdStore>((ref) => DeviceIdStore());
final scanControllerProvider =
    StateNotifierProvider.autoDispose<ScanController, ScanState>((ref) {
      return ScanController(
        ref.read(scanRepositoryProvider),
        ref.read(deviceIdStoreProvider),
      );
    });

class ScanController extends StateNotifier<ScanState> {
  ScanController(this._repository, this._deviceIdStore)
    : super(const ScanState());
  final ScanRepository _repository;
  final DeviceIdStore _deviceIdStore;
  CameraController? _camera;

  Future<void> initialize() async {
    if (_camera != null) return;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        state = const ScanState(
          stage: ScanStage.unavailable,
          message: 'Thiết bị không có camera khả dụng.',
        );
        return;
      }
      _camera = CameraController(
        cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await _camera!.initialize();
      state = ScanState(stage: ScanStage.ready, camera: _camera);
    } on CameraException catch (error) {
      state = ScanState(
        stage: ScanStage.unavailable,
        message: error.code == 'CameraAccessDenied'
            ? 'Bạn cần cho phép dùng camera để quét nhãn.'
            : 'Không thể mở camera. Vui lòng thử lại.',
      );
    } catch (_) {
      state = const ScanState(
        stage: ScanStage.unavailable,
        message: 'Không thể khởi tạo camera.',
      );
    }
  }

  Future<void> toggleFlash() async {
    final camera = _camera;
    if (camera == null) return;
    final next = camera.value.flashMode == FlashMode.torch
        ? FlashMode.off
        : FlashMode.torch;
    await camera.setFlashMode(next);
    state = state.copyWith();
  }

  Future<void> capture() async {
    final camera = _camera;
    if (camera == null || camera.value.isTakingPicture) return;
    try {
      final image = await camera.takePicture();
      state = state.copyWith(stage: ScanStage.preview, imagePath: image.path);
    } on CameraException {
      state = state.copyWith(
        stage: ScanStage.failure,
        message: 'Không thể chụp ảnh. Vui lòng thử lại.',
      );
    }
  }

  void retake() => state = ScanState(
    stage: ScanStage.ready,
    camera: _camera,
    capturedImages: state.capturedImages,
    captureType: state.captureType,
  );

  void captureAdditional(String imageType) {
    final imagePath = state.imagePath;
    if (imagePath == null) return;
    state = ScanState(
      stage: ScanStage.ready,
      camera: _camera,
      capturedImages: [
        ...state.capturedImages,
        ScanImageInput(path: imagePath, imageType: state.captureType),
      ],
      captureType: imageType,
    );
  }

  Future<void> releaseCamera() async {
    final camera = _camera;
    _camera = null;
    if (camera != null) await camera.dispose();
    state = const ScanState(stage: ScanStage.preparing);
  }

  Future<void> analyze() async {
    final imagePath = state.imagePath;
    if (imagePath == null || !File(imagePath).existsSync()) return;
    final images = [
      ...state.capturedImages,
      ScanImageInput(path: imagePath, imageType: state.captureType),
    ];
    state = state.copyWith(stage: ScanStage.uploading);
    try {
      final deviceId = await _deviceIdStore.getOrCreate();
      final start = await _repository.startOcrScan(
        images: images,
        deviceId: deviceId,
      );
      await _waitForConfirmation(start, deviceId);
    } on AppFailure catch (failure) {
      state = state.copyWith(
        stage: ScanStage.failure,
        message: failure.message,
      );
    }
  }

  Future<void> _waitForConfirmation(
    ScanSessionUpdate update,
    String deviceId,
  ) async {
    var current = update;
    for (var attempt = 0; attempt < 45; attempt++) {
      if (current.status == ScanSessionStatus.needsConfirmation) {
        state = state.copyWith(
          stage: ScanStage.confirming,
          sessionId: current.sessionId,
          message:
              'Đã đọc xong nhãn. Bạn hãy xác nhận để hệ thống phân tích kết quả.',
        );
        return;
      }
      if (current.status == ScanSessionStatus.failed) {
        throw AiProcessingFailure(_scanErrorMessage(current.errorCode));
      }
      if (current.status == ScanSessionStatus.completed) {
        final result = await _repository.getCompletedScanResult(
          sessionId: current.sessionId,
          imagePath: state.imagePath!,
          deviceId: deviceId,
        );
        state = state.copyWith(stage: ScanStage.success, result: result);
        return;
      }
      await Future<void>.delayed(const Duration(seconds: 2));
      current = await _repository.getScanStatus(
        sessionId: current.sessionId,
        deviceId: deviceId,
      );
      state = state.copyWith(message: _processingMessage(current.currentStep));
    }
    throw const AiProcessingFailure(
      'Phân tích đang mất nhiều thời gian hơn bình thường. Vui lòng thử lại sau.',
    );
  }

  Future<void> confirm() async {
    final sessionId = state.sessionId;
    final imagePath = state.imagePath;
    if (sessionId == null || imagePath == null) return;
    state = state.copyWith(
      stage: ScanStage.uploading,
      message: 'Đang áp dụng dữ liệu bạn đã xác nhận...',
    );
    try {
      final result = await _repository.confirmOcrScan(
        sessionId: sessionId,
        imagePath: imagePath,
        deviceId: await _deviceIdStore.getOrCreate(),
      );
      state = state.copyWith(stage: ScanStage.success, result: result);
    } on AppFailure catch (failure) {
      state = state.copyWith(
        stage: ScanStage.confirming,
        message: failure.message,
      );
    }
  }

  String _processingMessage(String step) => switch (step) {
    'ai_extraction' => 'Đang đọc nhãn bằng AI...',
    'validation' => 'Đang chuẩn hóa các thông tin trên nhãn...',
    _ => 'Đang phân tích thành phần và dinh dưỡng...',
  };

  String _scanErrorMessage(String? errorCode) => switch (errorCode) {
    'AI_EXTRACTION_FAILED' => 'Không thể đọc nhãn từ ảnh này. Hãy chụp rõ hơn.',
    'AI_RESPONSE_INVALID' =>
      'Dữ liệu đọc từ nhãn chưa hợp lệ. Hãy chụp lại ảnh khác.',
    'ANALYSIS_FAILED' =>
      'Không thể hoàn tất phân tích sản phẩm. Vui lòng thử lại.',
    _ => 'Phân tích nhãn không thành công. Vui lòng thử lại.',
  };

  @override
  void dispose() {
    _camera?.dispose();
    super.dispose();
  }
}
