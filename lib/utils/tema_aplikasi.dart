import 'package:flutter/material.dart';

// ============================================================================
// TEMA APLIKASI (hasil implementasi mockup UI)
// Gradasi utama biru -> ungu -> pink, latar abu kebiruan terang,
// kartu putih radius besar. Semua layar memakai warna dari sini supaya
// tampilannya konsisten dan gampang diubah di satu tempat.
// Tujuan file: lib/utils/tema_aplikasi.dart
// ============================================================================

class WarnaAplikasi {
  static const biru = Color(0xFF2563EB);
  static const ungu = Color(0xFF7C3AED);
  static const pink = Color(0xFFDB2777);
  static const teal = Color(0xFF0F766E);
  static const latar = Color(0xFFF6F8FC);
  static const teksUtama = Color(0xFF172033);
  static const teksKedua = Color(0xFF667085);
  static const garis = Color(0xFFE8EDF5);

  static const gradasiUtama = LinearGradient(
    colors: [biru, ungu, pink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const gradasiRekomendasi = LinearGradient(
    colors: [teal, biru],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const gradasiTombol = LinearGradient(
    colors: [biru, ungu],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}

ThemeData buatTemaAplikasi() {
  final skema = ColorScheme.fromSeed(
    seedColor: WarnaAplikasi.ungu,
    primary: WarnaAplikasi.ungu,
    secondary: WarnaAplikasi.biru,
    surface: Colors.white,
  );
  return ThemeData(
    colorScheme: skema,
    useMaterial3: true,
    scaffoldBackgroundColor: WarnaAplikasi.latar,
    appBarTheme: const AppBarTheme(
      backgroundColor: WarnaAplikasi.latar,
      foregroundColor: WarnaAplikasi.teksUtama,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: WarnaAplikasi.teksUtama,
        fontSize: 20,
        fontWeight: FontWeight.w800,
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: WarnaAplikasi.garis),
      ),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFFBFCFE),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFDFE6F2)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFDFE6F2)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: WarnaAplikasi.ungu, width: 1.6),
      ),
      labelStyle: const TextStyle(color: WarnaAplikasi.teksKedua),
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: WarnaAplikasi.ungu,
      thumbColor: WarnaAplikasi.ungu,
      inactiveTrackColor: Color(0xFFE4E7F5),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: const Color(0xFFEEF2FF),
      labelStyle: const TextStyle(
        color: Color(0xFF4F46E5),
        fontWeight: FontWeight.w700,
        fontSize: 12,
      ),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
    ),
  );
}
