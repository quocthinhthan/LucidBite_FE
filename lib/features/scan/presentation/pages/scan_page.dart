import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucidbite_fe/app/theme/app_colors.dart';
import 'package:lucidbite_fe/features/scan/presentation/controllers/scan_controller.dart';
import 'package:lucidbite_fe/features/scan/domain/entities/scan_session.dart';
import 'package:lucidbite_fe/shared/widgets/state_views.dart';

class ScanPage extends ConsumerStatefulWidget {
  const ScanPage({super.key});

  @override
  ConsumerState<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends ConsumerState<ScanPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(scanControllerProvider.notifier).initialize(),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(scanControllerProvider, (_, next) {
      if (next.stage == ScanStage.success && next.result != null) {
        context.go('/analysis', extra: next.result);
      }
    });
    final state = ref.watch(scanControllerProvider);
    final actions = ref.read(scanControllerProvider.notifier);

    if (state.stage == ScanStage.unavailable) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Quét nhãn thực phẩm'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/home');
              }
            },
          ),
        ),
        body: AppErrorView(
          message: state.message ?? '',
          onRetry: actions.initialize,
        ),
      );
    }

    if (state.stage == ScanStage.preview) {
      return _Preview(
        imagePath: state.imagePath!,
        capturedImages: state.capturedImages,
        captureType: state.captureType,
        onRetake: actions.retake,
        onAnalyze: actions.analyze,
        onAddImage: actions.captureAdditional,
      );
    }

    if (state.stage == ScanStage.uploading) {
      return _AnalyzingView(message: state.message);
    }

    if (state.stage == ScanStage.confirming) {
      return _ConfirmationView(
        message:
            state.message ?? 'Đã đọc xong nhãn. Bạn hãy xác nhận để tiếp tục.',
        onConfirm: actions.confirm,
        onRetake: actions.retake,
      );
    }

    if (state.stage == ScanStage.failure) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Quét nhãn thực phẩm'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/home');
              }
            },
          ),
        ),
        body: AppErrorView(
          message: state.message ?? '',
          onRetry: actions.retake,
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: state.camera == null
            ? const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: AppColors.primary),
                    SizedBox(height: 16),
                    Text(
                      'Đang khởi tạo camera...',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              )
            : _CameraView(
                camera: state.camera!,
                captureType: state.captureType,
                capturedCount: state.capturedImages.length,
                onCapture: actions.capture,
                onFlash: actions.toggleFlash,
                onBarcode: () async {
                  await actions.releaseCamera();
                  if (context.mounted) context.go('/scan/barcode');
                },
              ),
      ),
    );
  }
}

class _CameraView extends StatelessWidget {
  const _CameraView({
    required this.camera,
    required this.onCapture,
    required this.onFlash,
    required this.onBarcode,
    required this.captureType,
    required this.capturedCount,
  });

  final CameraController camera;
  final VoidCallback onCapture;
  final VoidCallback onFlash;
  final VoidCallback onBarcode;
  final String captureType;
  final int capturedCount;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      CameraPreview(camera),
      Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withValues(alpha: 0.6),
              Colors.transparent,
              Colors.black.withValues(alpha: 0.7),
            ],
            stops: const [0.0, 0.4, 1.0],
          ),
        ),
      ),
      Column(
        children: [
          // Top Action Bar with Back Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.4),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    tooltip: 'Quay lại',
                    color: Colors.white,
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/home');
                      }
                    },
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                ),
                Text(
                  _captureTitle(captureType),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.4),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    tooltip: 'Bật hoặc tắt đèn flash',
                    color: Colors.white,
                    onPressed: onFlash,
                    icon: const Icon(Icons.flash_on_rounded),
                  ),
                ),
              ],
            ),
          ),

          const Spacer(),

          // Viewfinder Frame (HUD Scanner Overlay)
          Container(
            height: 280,
            margin: const EdgeInsets.symmetric(horizontal: 28),
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                ),
                // HUD Corners
                const Positioned(
                  top: 0,
                  left: 0,
                  child: _CornerBracket(isTop: true, isLeft: true),
                ),
                const Positioned(
                  top: 0,
                  right: 0,
                  child: _CornerBracket(isTop: true, isLeft: false),
                ),
                const Positioned(
                  bottom: 0,
                  left: 0,
                  child: _CornerBracket(isTop: false, isLeft: true),
                ),
                const Positioned(
                  bottom: 0,
                  right: 0,
                  child: _CornerBracket(isTop: false, isLeft: false),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          if (capturedCount > 0)
            Text(
              'Đã lưu $capturedCount ảnh',
              style: const TextStyle(color: Colors.white70),
            ),

          // Instruction Tag
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 32),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: const Text(
              'Hướng camera vào nhãn thành phần hoặc bảng dinh dưỡng',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Barcode Mode Selector Pill
          Material(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(24),
            child: InkWell(
              onTap: onBarcode,
              borderRadius: BorderRadius.circular(24),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(
                      Icons.qr_code_scanner_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Quét mã vạch',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Capture Button
          Semantics(
            label: 'Chụp ảnh nhãn thực phẩm',
            button: true,
            child: GestureDetector(
              onTap: onCapture,
              child: Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                  color: AppColors.primary,
                  boxShadow: AppColors.glowShadow,
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  size: 36,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    ],
  );

  String _captureTitle(String type) => switch (type) {
    'ingredient_label' => 'Chụp nhãn thành phần',
    'nutrition_label' => 'Chụp nhãn dinh dưỡng',
    _ => 'Chụp mặt trước sản phẩm',
  };
}

class _CornerBracket extends StatelessWidget {
  const _CornerBracket({required this.isTop, required this.isLeft});
  final bool isTop;
  final bool isLeft;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        border: Border(
          top: isTop
              ? const BorderSide(color: AppColors.primary, width: 4)
              : BorderSide.none,
          bottom: !isTop
              ? const BorderSide(color: AppColors.primary, width: 4)
              : BorderSide.none,
          left: isLeft
              ? const BorderSide(color: AppColors.primary, width: 4)
              : BorderSide.none,
          right: !isLeft
              ? const BorderSide(color: AppColors.primary, width: 4)
              : BorderSide.none,
        ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({
    required this.imagePath,
    required this.onRetake,
    required this.onAnalyze,
    required this.capturedImages,
    required this.captureType,
    required this.onAddImage,
  });

  final String imagePath;
  final VoidCallback onRetake;
  final VoidCallback onAnalyze;
  final List<ScanImageInput> capturedImages;
  final String captureType;
  final ValueChanged<String> onAddImage;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Kiểm tra ảnh nhãn'),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded),
        onPressed: onRetake,
      ),
    ),
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: AppColors.mediumShadow,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.file(
                    File(imagePath),
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              children: [
                Text('Tổng ${capturedImages.length + 1} ảnh sẵn sàng gửi'),
                const SizedBox(height: 8),
                if (!_hasImageType('ingredient_label'))
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => onAddImage('ingredient_label'),
                      icon: const Icon(Icons.add_a_photo_outlined),
                      label: const Text('Chụp thêm nhãn thành phần'),
                    ),
                  ),
                if (!_hasImageType('nutrition_label'))
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => onAddImage('nutrition_label'),
                      icon: const Icon(Icons.add_a_photo_outlined),
                      label: const Text('Chụp thêm nhãn dinh dưỡng'),
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onRetake,
                        icon: const Icon(Icons.camera_alt_outlined, size: 18),
                        label: const Text('Chụp lại'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: onAnalyze,
                        icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                        label: const Text('Phân tích'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  bool _hasImageType(String type) =>
      captureType == type ||
      capturedImages.any((image) => image.imageType == type);
}

class _ConfirmationView extends StatelessWidget {
  const _ConfirmationView({
    required this.message,
    required this.onConfirm,
    required this.onRetake,
  });

  final String message;
  final VoidCallback onConfirm;
  final VoidCallback onRetake;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Xác nhận thông tin')),
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.fact_check_rounded,
            color: AppColors.primary,
            size: 72,
          ),
          const SizedBox(height: 20),
          const Text(
            'Nhãn đã sẵn sàng để phân tích',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary, height: 1.5),
          ),
          const SizedBox(height: 28),
          FilledButton.icon(
            onPressed: onConfirm,
            icon: const Icon(Icons.check_rounded),
            label: const Text('Xác nhận và xem kết quả'),
          ),
          TextButton(onPressed: onRetake, child: const Text('Chụp lại ảnh')),
        ],
      ),
    ),
  );
}

class _AnalyzingView extends StatelessWidget {
  const _AnalyzingView({this.message});
  final String? message;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
                boxShadow: AppColors.glowShadow,
              ),
              child: const Center(
                child: SizedBox(
                  width: 54,
                  height: 54,
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                    strokeWidth: 4,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              message ?? 'Đang đọc nhãn sản phẩm...',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                message ?? 'Đang kiểm tra thông tin dinh dưỡng...',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
