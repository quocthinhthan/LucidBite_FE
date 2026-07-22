sealed class AppFailure implements Exception {
  const AppFailure(this.message);
  final String message;
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure() : super('Không thể kết nối máy chủ. Hãy kiểm tra mạng và thử lại.');
}

final class InvalidImageFailure extends AppFailure {
  const InvalidImageFailure(super.message);
}

final class AiProcessingFailure extends AppFailure {
  const AiProcessingFailure(super.message);
}

final class UnsupportedProductFailure extends AppFailure {
  const UnsupportedProductFailure()
      : super('Chưa tìm thấy sản phẩm theo mã vạch này. Hãy quét nhãn dinh dưỡng để phân tích.');
}

final class InvalidBarcodeFailure extends AppFailure {
  const InvalidBarcodeFailure()
      : super('Mã quét không hợp lệ. Vui lòng quét barcode gồm 8–14 chữ số trên bao bì sản phẩm.');
}

final class ServerFailure extends AppFailure {
  const ServerFailure() : super('Máy chủ đang gặp sự cố. Vui lòng thử lại sau.');
}
