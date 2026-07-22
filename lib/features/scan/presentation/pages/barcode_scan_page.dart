import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucidbite_fe/app/theme/app_colors.dart';
import 'package:lucidbite_fe/core/errors/app_failure.dart';
import 'package:lucidbite_fe/features/scan/presentation/controllers/scan_controller.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class BarcodeScanPage extends ConsumerStatefulWidget {
  const BarcodeScanPage({super.key});
  @override
  ConsumerState<BarcodeScanPage> createState() => _BarcodeScanPageState();
}

class _BarcodeScanPageState extends ConsumerState<BarcodeScanPage> {
  final _scanner = MobileScannerController(
    autoStart: true,
    facing: CameraFacing.back,
    torchEnabled: false,
  );
  bool _isLoading = false;
  String? _error;

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isLoading) return;
    if (capture.barcodes.isEmpty) return;
    final barcode = capture.barcodes.first.rawValue?.trim();
    if (barcode == null || barcode.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final result = await ref.read(scanRepositoryProvider).scanBarcode(
            barcode: barcode,
            deviceId: await ref.read(deviceIdStoreProvider).getOrCreate(),
          );
      if (mounted) context.go('/analysis', extra: result);
    } on UnsupportedProductFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    } on AppFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _scanner.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: [
              MobileScanner(controller: _scanner, onDetect: _onDetect),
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
                        const Text(
                          'Quét mã vạch',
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
                            onPressed: _scanner.toggleTorch,
                            icon: const Icon(Icons.flash_on_rounded),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    height: 180,
                    margin: const EdgeInsets.symmetric(horizontal: 32),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.primary, width: 2.5),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 32),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                    ),
                    child: const Text(
                      'Đưa mã vạch vào khung để tra cứu sản phẩm',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),
                ],
              ),
              if (_isLoading)
                const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              if (_error != null)
                _BarcodeError(
                  message: _error!,
                  onOcr: () => context.go('/scan'),
                  onRetry: () => setState(() => _error = null),
                ),
            ],
          ),
        ),
      );
}

class _BarcodeError extends StatelessWidget {
  const _BarcodeError({required this.message, required this.onOcr, required this.onRetry});
  final String message;
  final VoidCallback onOcr;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onOcr, child: const Text('Quét nhãn dinh dưỡng')),
            TextButton(onPressed: onRetry, child: const Text('Quét mã khác')),
          ]),
        ),
      );
}
