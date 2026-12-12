import 'package:flutter/material.dart';

// ============================================================================
// TEMA APLIKASI — NOIR GOLD (gelap) & WARM IVORY GOLD (terang)
// Palet final pilihan pengguna (2026-12-12):
//   Gelap : latar #0E0E10, permukaan #1A1A1D, teks #F4EFE6,
//           aksen #C9A24B, redup #8A8478.
//   Terang: latar #F9F6F0, permukaan #EFECE6, teks #141416,
//           aksen #B89038, redup #6E695F.
// Semua warna layar diambil dari sini / Theme colorScheme supaya
// kedua mode selalu harmonis. Dipanggil lewat satu pintu:
// frontend/tema/tema.dart
// ============================================================================

class WarnaAplikasi {
  // --- Palet gelap (Noir Gold) ---
  static const latarGelap = Color(0xFF0E0E10);
  static const permukaanGelap = Color(0xFF1A1A1D);
  static const teksGelap = Color(0xFFF4EFE6);
  static const aksenGelap = Color(0xFFC9A24B);
  static const redupGelap = Color(0xFF8A8478);

  // --- Palet terang (Warm Ivory & Gold) ---
  static const latarTerang = Color(0xFFF9F6F0);
  static const permukaanTerang = Color(0xFFEFECE6);
  static const teksTerang = Color(0xFF141416);
  static const aksenTerang = Color(0xFFB89038);
  static const redupTerang = Color(0xFF6E695F);

  // --- Turunan emas/netral untuk ikon & aksen sekunder ---
  static const emas = aksenTerang;
  static const emasTua = Color(0xFF8A6A24);
  static const perunggu = Color(0xFF9A7B4F);
  static const zaitunEmas = Color(0xFF7A6A3A);
  static const emasMuda = Color(0xFFE3C878);
  static const noir = Color(0xFF141416);
  static const ivory = Color(0xFFF4EFE6);
  static const garisTerang = Color(0xFFE3DDD0);
  static const garisGelap = Color(0xFF2C2C30);

  /// Hero selalu noir-emas di kedua mode, teks ivory di atasnya.
  static const gradasiUtama = LinearGradient(
    colors: [Color(0xFF0E0E10), Color(0xFF241E12), Color(0xFF4A3A17)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Kartu rekomendasi: noir hangat dengan kilau emas.
  static const gradasiRekomendasi = LinearGradient(
    colors: [Color(0xFF1A1A1D), Color(0xFF33290F)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Tombol utama emas; teks di atasnya noir agar kontras.
  static const gradasiTombol = LinearGradient(
    colors: [Color(0xFFB89038), Color(0xFFC9A24B)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}

ThemeData _tema({
  required Brightness brightness,
  required Color latar,
  required Color permukaan,
  required Color teks,
  required Color aksen,
  required Color redup,
  required Color garis,
  required Color isianInput,
  required Color latarChip,
  required Color teksChip,
}) {
  final gelap = brightness == Brightness.dark;
  final skema = ColorScheme.fromSeed(
    seedColor: aksen,
    brightness: brightness,
    primary: aksen,
    onPrimary: WarnaAplikasi.noir,
    secondary: gelap ? WarnaAplikasi.emasMuda : WarnaAplikasi.emasTua,
    onSecondary: gelap ? WarnaAplikasi.noir : WarnaAplikasi.ivory,
    surface: permukaan,
    onSurface: teks,
    onSurfaceVariant: redup,
    outline: redup,
    outlineVariant: garis,
  );
  return ThemeData(
    colorScheme: skema,
    useMaterial3: true,
    brightness: brightness,
    scaffoldBackgroundColor: latar,
    appBarTheme: AppBarTheme(
      backgroundColor: latar,
      foregroundColor: teks,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: teks,
        fontSize: 20,
        fontWeight: FontWeight.w800,
      ),
    ),
    cardTheme: CardThemeData(
      color: permukaan,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: garis),
      ),
      margin: EdgeInsets.zero,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: permukaan,
      titleTextStyle: TextStyle(
        color: teks,
        fontSize: 18,
        fontWeight: FontWeight.w800,
      ),
      contentTextStyle: TextStyle(color: redup, height: 1.5),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isianInput,
      hintStyle: TextStyle(color: redup),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: garis),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: garis),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: aksen, width: 1.6),
      ),
      labelStyle: TextStyle(color: redup),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: aksen,
      thumbColor: aksen,
      inactiveTrackColor: garis,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: latarChip,
      selectedColor: aksen,
      labelStyle: TextStyle(
        color: teksChip,
        fontWeight: FontWeight.w700,
        fontSize: 12,
      ),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
    ),
    dividerTheme: DividerThemeData(color: garis),
    listTileTheme: ListTileThemeData(textColor: teks, iconColor: redup),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? aksen : redup,
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? WarnaAplikasi.noir : redup,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? aksen : garis,
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: aksen),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: aksen),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor:
          gelap ? WarnaAplikasi.permukaanGelap : WarnaAplikasi.noir,
      contentTextStyle: const TextStyle(color: WarnaAplikasi.ivory),
    ),
  );
}

/// Tema terang Warm Ivory & Gold.
ThemeData buatTemaAplikasi() => _tema(
      brightness: Brightness.light,
      latar: WarnaAplikasi.latarTerang,
      permukaan: WarnaAplikasi.permukaanTerang,
      teks: WarnaAplikasi.teksTerang,
      aksen: WarnaAplikasi.aksenTerang,
      redup: WarnaAplikasi.redupTerang,
      garis: WarnaAplikasi.garisTerang,
      isianInput: const Color(0xFFFFFCF5),
      latarChip: const Color(0xFFF1EAD9),
      teksChip: WarnaAplikasi.emasTua,
    );

/// Tema gelap Noir Gold.
ThemeData buatTemaAplikasiGelap() => _tema(
      brightness: Brightness.dark,
      latar: WarnaAplikasi.latarGelap,
      permukaan: WarnaAplikasi.permukaanGelap,
      teks: WarnaAplikasi.teksGelap,
      aksen: WarnaAplikasi.aksenGelap,
      redup: WarnaAplikasi.redupGelap,
      garis: WarnaAplikasi.garisGelap,
      isianInput: const Color(0xFF141416),
      latarChip: const Color(0xFF26221A),
      teksChip: WarnaAplikasi.emasMuda,
    );
