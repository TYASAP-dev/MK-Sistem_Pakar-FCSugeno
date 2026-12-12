import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'backend/layanan/api.dart';

import 'frontend/screen/auth/splash.dart';
import 'frontend/tema/tema.dart';

// ============================================================================
// TITIK MASUK APLIKASI
// Mode tema (Terang/Gelap/Ikuti Sistem) dimuat dari SharedPreferences
// sebelum aplikasi jalan, lalu MaterialApp mendengarkan TemaService
// supaya tema langsung berubah tanpa restart.
// Tujuan file: lib/main.dart (menimpa yang lama)
// ============================================================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Supabase Auth untuk Login Google. URL + publishable key sama
  // dengan yang dipakai REST API di ApiService.
  await Supabase.initialize(
    url: ApiService.supabaseUrl,
    anonKey: ApiService.supabaseAnonKey,
  );
  await TemaService.muat();
  runApp(const SistemPakarApp());
}

class SistemPakarApp extends StatelessWidget {
  const SistemPakarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: TemaService.mode,
      builder: (context, modeTema, _) => MaterialApp(
        title: 'Sistem Pakar Pilih Jurusan',
        debugShowCheckedModeBanner: false,
        theme: buatTemaAplikasi(),
        darkTheme: buatTemaAplikasiGelap(),
        themeMode: modeTema,
        home: const SplashScreen(),
      ),
    );
  }
}
