class ApiConfig {
  // Alamat bisa diganti saat run: --dart-define=API_BASE=...
  // Default server produksi: https://pemwebsic.my.id/api
  static const baseUrl = String.fromEnvironment(
    'API_BASE',
    defaultValue: 'https://pemwebsic.my.id/api',
  );

  static String avatarUrl(String filename) =>
      '${baseUrl.replaceFirst(RegExp(r'/api$'), '')}/image/avatars/$filename';

  static String bookCoverUrl(String filename) =>
      '${baseUrl.replaceFirst(RegExp(r'/api$'), '')}/image/covers/$filename';

  static const paymentFinishUrl = 'https://nestalla.app/payment/finish';
}
