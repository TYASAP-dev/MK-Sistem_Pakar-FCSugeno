import 'package:flutter/material.dart';

// ============================================================================
// TEMA APLIKASI (hasil implementasi mockup UI)
// Gradasi utama biru -> ungu -> pink, latar abu kebiruan terang,
// kartu putih radius besar. Warna teks/kartu/garis di layar diambil
// dari Theme colorScheme supaya mode gelap ikut berubah; aksen dan
// gradasi tetap dari sini supaya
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
    onSurface: WarnaAplikasi.teksUtama,
    onSurfaceVariant: WarnaAplikasi.teksKedua,
    outlineVariant: WarnaAplikasi.garis,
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

/// Tema gelap: latar biru sangat gelap, kartu biru-abu gelap,
/// teks terang. Gradasi biru-ungu-pink tetap sama.
ThemeData buatTemaAplikasiGelap() {
  const latarGelap = Color(0xFF0F172A);
  const kartuGelap = Color(0xFF1E293B);
  const teksUtamaGelap = Color(0xFFF1F5F9);
  const teksKeduaGelap = Color(0xFFA8B3C7);
  const garisGelap = Color(0xFF334155);
  final skema = ColorScheme.fromSeed(
    seedColor: WarnaAplikasi.ungu,
    brightness: Brightness.dark,
    primary: const Color(0xFFA78BFA),
    secondary: const Color(0xFF60A5FA),
    surface: kartuGelap,
    onSurface: teksUtamaGelap,
    onSurfaceVariant: teksKeduaGelap,
    outlineVariant: garisGelap,
  );
  return ThemeData(
    colorScheme: skema,
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: latarGelap,
    appBarTheme: const AppBarTheme(
      backgroundColor: latarGelap,
      foregroundColor: teksUtamaGelap,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: teksUtamaGelap,
        fontSize: 20,
        fontWeight: FontWeight.w800,
      ),
    ),
    cardTheme: CardThemeData(
      color: kartuGelap,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: garisGelap),
      ),
      margin: EdgeInsets.zero,
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: kartuGelap,
      titleTextStyle: TextStyle(
        color: teksUtamaGelap,
        fontSize: 18,
        fontWeight: FontWeight.w800,
      ),
      contentTextStyle: TextStyle(color: teksKeduaGelap, height: 1.5),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF16213A),
      hintStyle: const TextStyle(color: Color(0xFF7C8DA6)),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: garisGelap),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: garisGelap),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFA78BFA), width: 1.6),
      ),
      labelStyle: const TextStyle(color: teksKeduaGelap),
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: Color(0xFFA78BFA),
      thumbColor: Color(0xFFA78BFA),
      inactiveTrackColor: Color(0xFF334155),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: const Color(0xFF2A3550),
      labelStyle: const TextStyle(
        color: Color(0xFFC4B5FD),
        fontWeight: FontWeight.w700,
        fontSize: 12,
      ),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
    ),
    dividerTheme: const DividerThemeData(color: garisGelap),
    listTileTheme: const ListTileThemeData(
      textColor: teksUtamaGelap,
      iconColor: teksKeduaGelap,
    ),
  );
}
