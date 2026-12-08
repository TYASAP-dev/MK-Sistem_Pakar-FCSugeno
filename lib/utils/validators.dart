// ============================================================================
// VALIDATOR TERPUSAT
// Semua field input di aplikasi (register, login, konsultasi) divalidasi
// lewat fungsi-fungsi di file ini, supaya aturan validasinya konsisten dan
// gampang ditunjukkan/dijelaskan saat presentasi.
// Setiap validator mengembalikan null kalau isian BENAR, atau teks pesan
// error (Bahasa Indonesia) kalau SALAH - pola standar Form Flutter.
// ============================================================================

class Validators {
  /// Nama: wajib diisi, minimal 3 karakter, hanya huruf/spasi/titik/apostrof.
  static String? nama(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Nama wajib diisi';
    if (s.length < 3) return 'Nama minimal 3 karakter';
    if (!RegExp(r"^[a-zA-Z\s.']+$").hasMatch(s)) {
      return 'Nama hanya boleh berisi huruf';
    }
    return null;
  }

  /// Email: wajib diisi dan formatnya harus valid (ada @, domain, dan TLD).
  static String? email(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Email wajib diisi';
    final pola = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!pola.hasMatch(s)) return 'Format email tidak valid (contoh: nama@email.com)';
    return null;
  }

  /// No HP Indonesia: wajib, diawali 08, total 10-14 digit angka.
  static String? noHp(String? v) {
    final s = (v ?? '').trim().replaceAll(RegExp(r'[\s-]'), '');
    if (s.isEmpty) return 'Nomor HP wajib diisi';
    if (!RegExp(r'^08\d{8,12}$').hasMatch(s)) {
      return 'Nomor HP harus diawali 08 dan berisi 10-14 digit angka';
    }
    return null;
  }

  /// Password: wajib, minimal 8 karakter, mengandung huruf DAN angka.
  static String? password(String? v) {
    final s = v ?? '';
    if (s.isEmpty) return 'Password wajib diisi';
    if (s.length < 8) return 'Password minimal 8 karakter';
    if (!RegExp(r'[a-zA-Z]').hasMatch(s)) return 'Password harus mengandung huruf';
    if (!RegExp(r'[0-9]').hasMatch(s)) return 'Password harus mengandung angka';
    return null;
  }

  /// Konfirmasi password: wajib dan harus sama persis dengan password asal.
  static String? Function(String?) konfirmasiPassword(String passwordAsal) {
    return (v) {
      if ((v ?? '').isEmpty) return 'Konfirmasi password wajib diisi';
      if (v != passwordAsal) return 'Konfirmasi password tidak sama';
      return null;
    };
  }

  /// Nilai rapor: wajib diisi, harus angka bulat, rentang 0-100.
  static String? nilaiRapor(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Wajib diisi';
    final n = int.tryParse(s);
    if (n == null) return 'Harus angka';
    if (n < 0 || n > 100) return 'Nilai harus 0-100';
    return null;
  }

  /// Dropdown/pilihan: wajib dipilih (tidak boleh null/kosong).
  static String? wajibPilih(String? v) {
    if (v == null || v.isEmpty) return 'Wajib dipilih';
    return null;
  }
}
