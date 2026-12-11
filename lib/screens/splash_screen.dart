import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../utils/tema_aplikasi.dart';
import 'login_screen.dart';
import 'shell_utama_screen.dart';

// ============================================================================
// SPLASH SCREEN
// Tampil singkat sambil memulihkan sesi login. Setelah itu:
// sesi masih ada -> shell utama (dashboard), belum ada -> Login.
// Tujuan file: lib/screens/splash_screen.dart (file baru)
// ============================================================================

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _lanjut();
  }

  Future<void> _lanjut() async {
    // Splash tampil minimal sebentar supaya tidak berkedip,
    // sambil sesi login dipulihkan dari penyimpanan lokal.
    final hasil = await Future.wait([
      AuthService.pulihkanSesi(),
      Future<void>.delayed(const Duration(milliseconds: 1400)),
    ]);
    if (!mounted) return;
    final sudahLogin = hasil.first as bool;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            sudahLogin ? const ShellUtamaScreen() : const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1D4ED8), WarnaAplikasi.ungu, WarnaAplikasi.pink],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 70, 28, 34),
            child: Column(
              children: [
                Container(
                  width: 82,
                  height: 82,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: const Icon(
                    Icons.explore_outlined,
                    color: Colors.white,
                    size: 45,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Arah\nMasaDepan',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    height: 1.12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Rekomendasi jalur dan jurusan SMA/SMK\n'
                  'dengan metode Forward Chaining.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, height: 1.55),
                ),
                const Spacer(),
                const SizedBox(
                  width: 30,
                  height: 30,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 3,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Kelompok UAS Aplikasi Mobile',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
