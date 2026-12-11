import 'package:flutter/material.dart';

import 'screens/splash_screen.dart';
import 'utils/tema_aplikasi.dart';

// ============================================================================
// TITIK MASUK APLIKASI
// Tema mengikuti mockup UI (gradasi biru-ungu-pink), layar pertama
// SplashScreen yang memulihkan sesi lalu mengarahkan ke shell utama
// atau Login.
// Tujuan file: lib/main.dart (menimpa yang lama)
// ============================================================================

void main() => runApp(const SistemPakarApp());

class SistemPakarApp extends StatelessWidget {
  const SistemPakarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sistem Pakar Pilih Jurusan',
      debugShowCheckedModeBanner: false,
      theme: buatTemaAplikasi(),
      home: const SplashScreen(),
    );
  }
}
