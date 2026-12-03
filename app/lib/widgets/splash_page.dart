import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final auth = context.read<AuthProvider>();

    // Safety timeout: jika start-up belum selesai dalam 10 detik, paksa navigasi.
    final timeout = Future<void>.delayed(const Duration(seconds: 10));

    // Tunggu inisialisasi auth selesai atau timeout.
    await Future.any([
      _waitForInitializing(auth),
      timeout,
    ]);

    if (!mounted) return;
    // Tamu tetap dibuka ke Beranda; login hanya diminta saat membuka halaman butuh akun.
    context.go('/home');
  }

  Future<void> _waitForInitializing(AuthProvider auth) async {
    while (auth.isInitializing) {
      await Future.delayed(const Duration(milliseconds: 200));
      if (!mounted) return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.book, size: 80, color: Colors.blue),
            SizedBox(height: 16),
            Text(
              'Nestalla',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
