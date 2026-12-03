/// Tujuan setelah login. Hanya jalur dalam aplikasi, dan bukan halaman auth.
String? safeFromPath(String? from) {
  if (from == null || !from.startsWith('/') || from.startsWith('//')) {
    return null;
  }
  const blocked = [
    '/login',
    '/register',
    '/splash',
    '/forgot-password',
    '/otp-verification',
    '/reset-password',
  ];
  final isAuthPage = blocked.any(
    (r) => from == r || from.startsWith('$r/') || from.startsWith('$r?'),
  );
  return isAuthPage ? null : from;
}
