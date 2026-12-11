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
    if (!pola.hasMatch(s))
      return 'Format email tidak valid (contoh: nama@email.com)';
    return null;
  }

  /// Email khusus register & edit profil: wajib @gmail.com.
  /// Login tetap memakai [email] biasa supaya akun lama/demo
  /// yang bukan gmail tetap bisa masuk.
  static String? emailGmail(String? v) {
    final s = (v ?? '').trim().toLowerCase();
    if (s.isEmpty) return 'Email wajib diisi';
    if (!RegExp(r'^[^@\s]+@gmail\.com$').hasMatch(s)) {
      return 'Email harus menggunakan @gmail.com';
    }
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

  /// Kata sandi: wajib, minimal 8 karakter, ada 1 huruf besar,
  /// dan ada 1 simbol (karakter selain huruf/angka).
  static String? password(String? v) {
    final s = v ?? '';
    if (s.isEmpty) return 'Kata sandi wajib diisi';
    if (s.length < 8) return 'Kata sandi minimal 8 karakter';
    if (!RegExp(r'[A-Z]').hasMatch(s)) {
      return 'Kata sandi harus memiliki 1 huruf besar';
    }
    if (!RegExp(r'[^a-zA-Z0-9]').hasMatch(s)) {
      return 'Kata sandi harus memiliki 1 simbol';
    }
    return null;
  }

  /// Konfirmasi kata sandi: hanya divalidasi kesamaannya dengan
  /// kata sandi pertama. Aturan kekuatan kata sandi cukup dicek
  /// di kolom pertama.
  static String? Function(String?) konfirmasiPassword(String passwordAsal) {
    return (v) {
      if ((v ?? '') != passwordAsal) return 'Kata sandi tidak sama';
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
