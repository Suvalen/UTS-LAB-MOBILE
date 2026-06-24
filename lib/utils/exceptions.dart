/// Custom exceptions so the UI layer can pattern-match on error types
/// instead of inspecting raw Dio/Http exceptions.
sealed class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}

class NoInternetException extends AppException {
  const NoInternetException()
      : super('Tidak ada koneksi internet. Menampilkan data tersimpan.');
}

class CityNotFoundException extends AppException {
  const CityNotFoundException(String city)
      : super('Kota "$city" tidak ditemukan. Coba nama kota lain.');
}

class ApiException extends AppException {
  final int? statusCode;
  const ApiException(super.message, {this.statusCode});
}

class UnknownException extends AppException {
  const UnknownException()
      : super('Terjadi kesalahan yang tidak diketahui. Silakan coba lagi.');
}
