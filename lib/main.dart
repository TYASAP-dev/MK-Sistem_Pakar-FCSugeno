import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'services/api_service.dart';

import 'screens/splash_screen.dart';
import 'services/tema_service.dart';
import 'utils/tema_aplikasi.dart';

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
        title: 'ArahMasaDepan',
        debugShowCheckedModeBanner: false,
        theme: buatTemaAplikasi(),
        darkTheme: buatTemaAplikasiGelap(),
        themeMode: modeTema,
        home: const SplashScreen(),
      ),
    );
  }
}
