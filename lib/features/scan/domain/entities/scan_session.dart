enum ScanSessionStatus {
  created,
  barcodeDetected,
  productFound,
  productNotFound,
  imagesUploaded,
  extracting,
  validating,
  analyzing,
  needsConfirmation,
  completed,
  failed,
  cancelled,
  unknown;

  static ScanSessionStatus fromApi(String? value) => switch (value) {
    'created' => created,
    'barcode_detected' => barcodeDetected,
    'product_found' => productFound,
    'product_not_found' => productNotFound,
    'images_uploaded' => imagesUploaded,
    'extracting' => extracting,
    'validating' => validating,
    'analyzing' => analyzing,
    'needs_confirmation' => needsConfirmation,
    'completed' => completed,
    'failed' => failed,
    'cancelled' => cancelled,
    _ => unknown,
  };
}

class ScanSessionUpdate {
  const ScanSessionUpdate({
    required this.sessionId,
    required this.status,
    required this.currentStep,
    this.errorCode,
  });

  final String sessionId;
  final ScanSessionStatus status;
  final String currentStep;
  final String? errorCode;
}

class ScanImageInput {
  const ScanImageInput({required this.path, required this.imageType});

  final String path;
  final String imageType;
}
