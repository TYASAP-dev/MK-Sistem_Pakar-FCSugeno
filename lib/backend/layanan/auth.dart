import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api.dart';

// ============================================================================
// AUTENTIKASI VIA SUPABASE RPC (nama DB bahasa Indonesia)
// - Register: POST /rest/v1/rpc/daftar_pengguna
// - Login:    POST /rest/v1/rpc/masuk_pengguna
// Tabel public.akun_pengguna TIDAK bisa lagi dibaca/ditulis langsung pakai
// publishable key, dan password di database hanya berupa hash bcrypt.
// Aplikasi tidak pernah menerima password/hash dari server, dan password
// juga tidak disimpan di HP: cache sesi hanya berisi profil (id, nama,
// email, no_hp, url foto profil).
// - Foto profil: berkasnya di Supabase Storage bucket foto-profil,
//   URL publiknya di akun_pengguna.foto_profil dan ikut terbawa
//   saat login (lihat 05_foto_profil_supabase.sql).
// - Akun demo tetap lokal/hardcode untuk presentasi, tidak masuk database.
// SYARAT: jalankan migrasi database sampai
// 05_foto_profil_supabase.sql di SQL Editor Supabase
// sebelum memakai file ini.
// ============================================================================

class AkunPengguna {
  final int? id; // id di tabel akun_pengguna; null untuk akun demo
  final String nama;
  final String email;
  final String noHp;

  // URL publik foto profil di Supabase Storage
  // (akun_pengguna.foto_profil). Null = belum pasang foto,
  // atau akun demo yang fotonya hanya lokal di HP.
  final String? urlFotoProfil;

  // Hanya terisi sesaat saat register (dikirim ke RPC), tidak pernah
  // disimpan ke cache sesi dan tidak pernah datang dari server.
  final String password;

  /// false hanya untuk akun yang dibuat lewat login Google dan belum
  /// membuat password sendiri (SQL 14). Akun manual selalu true.
  final bool punyaPassword;

  const AkunPengguna({
    this.id,
    required this.nama,
    required this.email,
    required this.noHp,
    this.urlFotoProfil,
    this.password = '',
    this.punyaPassword = true,
  });

  AkunPengguna salinDenganUrlFotoProfil(String? url) => AkunPengguna(
        id: id,
        nama: nama,
        email: email,
        noHp: noHp,
        urlFotoProfil: url,
        password: password,
        punyaPassword: punyaPassword,
      );

  AkunPengguna salinDenganPunyaPassword(bool nilai) => AkunPengguna(
        id: id,
        nama: nama,
        email: email,
        noHp: noHp,
        urlFotoProfil: urlFotoProfil,
        password: password,
        punyaPassword: nilai,
      );

  // Cache sesi di HP: profil saja, TANPA password.
  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'email': email,
        'noHp': noHp,
        'url_foto_profil': urlFotoProfil,
        'punya_password': punyaPassword,
      };

  factory AkunPengguna.fromJson(Map<String, dynamic> j) => AkunPengguna(
        id: ((j['id'] ?? j['id_akun']) as num?)?.toInt(),
        nama: j['nama'] ?? j['nama_lengkap'] ?? '',
        email: j['email'] ?? j['alamat_email'] ?? '',
        // 'noHp' dari cache lokal, 'nomor_telepon' dari Supabase
        noHp: j['noHp'] ?? j['no_hp'] ?? j['nomor_telepon'] ?? '',
        urlFotoProfil: (j['foto_profil'] ?? j['url_foto_profil']) as String?,
        // Cache lama / server sebelum SQL 14 tidak punya penanda ini;
        // anggap sudah punya password supaya tidak diminta membuat.
        punyaPassword: j['punya_password'] as bool? ?? true,
      );
}

class AuthService {
  static const _keySesi = 'sesi_email';
  static const _keyCacheAkun = 'sesi_akun_json';

  static const akunDemo = AkunPengguna(
    nama: 'Siswa Demo',
    email: 'demo@arahmasadepan.id',
    noHp: '081234567890',
    password: 'demo1234',
  );

  static AkunPengguna? penggunaAktif;

  /// true kalau yang login akun demo. Akun demo murni untuk mencoba:
  /// tidak terhubung database, tidak menyimpan riwayat, dan tidak
  /// bisa mengubah profil/foto.
  static bool get apakahDemo =>
      penggunaAktif?.email.trim().toLowerCase() == akunDemo.email;

  static Map<String, String> get _headers => {
        'apikey': ApiService.supabaseAnonKey,
        'Authorization': 'Bearer ${ApiService.supabaseAnonKey}',
        'Content-Type': 'application/json',
      };

  static Future<void> _simpanSesi(AkunPengguna akun) async {
    penggunaAktif = akun;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keySesi, akun.email);
    await prefs.setString(_keyCacheAkun, jsonEncode(akun.toJson()));
  }

  /// Register lewat RPC. Mengembalikan pesan error, atau null kalau berhasil.
  static Future<String?> register(AkunPengguna akun) async {
    final email = akun.email.trim().toLowerCase();
    if (email == akunDemo.email) {
      return 'Email sudah terdaftar, silakan login';
    }
    try {
      final res = await http
          .post(
            Uri.parse(
                '${ApiService.supabaseUrl}/rest/v1/rpc/daftar_pengguna'),
            headers: _headers,
            body: jsonEncode({
              'p_nama': akun.nama.trim(),
              'p_email': email,
              'p_no_hp': akun.noHp.trim(),
              'p_kata_sandi': akun.password,
            }),
          )
          .timeout(const Duration(seconds: 8));
      if (res.statusCode >= 300) {
        if (res.body.contains('EMAIL_SUDAH_TERDAFTAR')) {
          return 'Email sudah terdaftar, silakan login';
        }
        if (res.body.contains('KATA_SANDI_TIDAK_MEMENUHI_SYARAT') ||
            res.body.contains('KATA_SANDI_TERLALU_PENDEK')) {
          return 'Password minimal 8 karakter, ada 1 huruf besar '
              'dan 1 simbol';
        }
        if (res.body.contains('NOMOR_TELEPON_TIDAK_VALID')) {
          return 'Nomor HP tidak valid, pakai format 08xxxxxxxxxx';
        }
        if (res.body.contains('EMAIL_HARUS_GMAIL')) {
          return 'Email harus menggunakan @gmail.com';
        }
        if (res.body.contains('EMAIL_HARUS_GMAIL')) {
          return 'Format email tidak valid';
        }
        throw Exception('HTTP ${res.statusCode}');
      }
      return null;
    } catch (_) {
      // Penanda khusus: layar login/register menerjemahkannya jadi
      // pesan "Pastikan terhubung ke internet."
      return 'TIDAK_ADA_INTERNET';
    }
  }

  /// Login lewat RPC. Mengembalikan pesan error, atau null kalau berhasil.
  static Future<String?> login(String email, String password) async {
    // Akun demo: cek lokal, tidak perlu database
    if (email.trim().toLowerCase() == akunDemo.email) {
      if (password != akunDemo.password) return 'Password salah';
      await _simpanSesi(akunDemo);
      return null;
    }
    try {
      final res = await http
          .post(
            Uri.parse('${ApiService.supabaseUrl}/rest/v1/rpc/masuk_pengguna'),
            headers: _headers,
            body: jsonEncode({
              'p_email': email.trim().toLowerCase(),
              'p_kata_sandi': password,
            }),
          )
          .timeout(const Duration(seconds: 8));
      if (res.statusCode >= 300) {
        throw Exception('HTTP ${res.statusCode}');
      }
      final List data = jsonDecode(res.body);
      if (data.isEmpty) {
        // Server sengaja tidak membedakan email tidak terdaftar dan
        // password salah, supaya tidak membocorkan email yang terdaftar.
        return 'Email atau password salah';
      }
      await _simpanSesi(
          AkunPengguna.fromJson(data.first as Map<String, dynamic>));
      return null;
    } catch (_) {
      // Penanda khusus: layar login/register menerjemahkannya jadi
      // pesan "Pastikan terhubung ke internet."
      return 'TIDAK_ADA_INTERNET';
    }
  }

  /// Pulihkan sesi saat aplikasi dibuka dari cache profil di HP.
  /// Tidak perlu koneksi: profil yang tersimpan tidak berisi password.
  static Future<bool> pulihkanSesi() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_keySesi);
    if (email == null) return false;
    if (email.toLowerCase() == akunDemo.email) {
      penggunaAktif = akunDemo;
      return true;
    }
    final mentah = prefs.getString(_keyCacheAkun);
    if (mentah == null) return false;
    penggunaAktif =
        AkunPengguna.fromJson(jsonDecode(mentah) as Map<String, dynamic>);
    return true;
  }

  /// Perbarui URL foto profil akun aktif di database lewat RPC
  /// ubah_foto_profil, lalu sinkronkan penggunaAktif + cache sesi.
  /// Akun demo (id null) tidak memanggil RPC, cukup cache lokalnya.
  /// Melempar Exception kalau server menolak/gagal, supaya pemanggil
  /// tidak mengira foto sudah tersimpan online padahal belum.
  static Future<void> perbaruiUrlFotoProfil(String? url) async {
    final akun = penggunaAktif;
    if (akun == null) return;
    if (akun.id != null) {
      final res = await http
          .post(
            Uri.parse(
                '${ApiService.supabaseUrl}/rest/v1/rpc/ubah_foto_profil'),
            headers: _headers,
            body: jsonEncode({
              'p_id_pengguna': akun.id,
              'p_foto_profil': url,
            }),
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode >= 300) {
        throw Exception('HTTP ${res.statusCode}: ${res.body}');
      }
    }
    await _simpanSesi(akun.salinDenganUrlFotoProfil(url));
  }

  /// Ganti nama/email/nomor HP akun terdaftar lewat RPC
  /// ubah_profil (SQL 08). Mengembalikan null kalau berhasil,
  /// pesan error ramah, atau 'TIDAK_ADA_INTERNET'.
  /// Kalau email berubah, kunci lokal riwayat & foto profil ikut
  /// dipindah ke email baru supaya data lokal tidak yatim.
  static Future<String?> perbaruiProfil({
    required String nama,
    required String email,
    required String noHp,
  }) async {
    final akun = penggunaAktif;
    if (akun == null || akun.id == null) {
      return 'Akun demo tidak bisa mengubah profil';
    }
    final emailBaru = email.trim().toLowerCase();
    try {
      final res = await http
          .post(
            Uri.parse(
                '${ApiService.supabaseUrl}/rest/v1/rpc/ubah_profil'),
            headers: _headers,
            body: jsonEncode({
              'p_id_pengguna': akun.id,
              'p_nama': nama.trim(),
              'p_email': emailBaru,
              'p_no_hp': noHp.trim(),
            }),
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode >= 300) {
        if (res.body.contains('EMAIL_SUDAH_TERDAFTAR')) {
          return 'Email sudah dipakai akun lain';
        }
        if (res.body.contains('EMAIL_HARUS_GMAIL')) {
          return 'Email harus menggunakan @gmail.com';
        }
        if (res.body.contains('DATA_TIDAK_VALID')) {
          return 'Data belum valid, periksa lagi isianmu';
        }
        throw Exception('HTTP ${res.statusCode}');
      }
      final List data = jsonDecode(res.body);
      if (data.isEmpty) return 'Data belum valid, periksa lagi isianmu';
      final emailLama = akun.email.trim().toLowerCase();
      await _simpanSesi(
          AkunPengguna.fromJson(data.first as Map<String, dynamic>));
      if (emailLama != emailBaru) {
        await _pindahKunciLokal(emailLama, emailBaru);
      }
      return null;
    } catch (_) {
      return 'TIDAK_ADA_INTERNET';
    }
  }

  /// Pindahkan catatan lokal per email (path cache foto profil) dari
  /// email lama ke email baru setelah ganti email. Riwayat konsultasi
  /// tidak ikut karena 100% di database, terhubung lewat id akun.
  static Future<void> _pindahKunciLokal(
      String emailLama, String emailBaru) async {
    final prefs = await SharedPreferences.getInstance();
    for (final awalan in ['foto_profil_']) {
      final nilai = prefs.getString('$awalan$emailLama');
      if (nilai != null) {
        await prefs.setString('$awalan$emailBaru', nilai);
        await prefs.remove('$awalan$emailLama');
      }
    }
  }

  /// Login/daftar dengan akun Google lewat Supabase Auth (OAuth).
  /// Setelah Google mengembalikan sesi terverifikasi, RPC
  /// masuk_dengan_google dipanggil dengan access token sesi itu;
  /// server membaca email/nama/foto dari token, bukan dari kiriman
  /// aplikasi, jadi tidak bisa dipalsukan.
  /// Mengembalikan null kalau berhasil, atau pesan error ramah /
  /// 'TIDAK_ADA_INTERNET'.
  static Future<String?> masukDenganGoogle() async {
    try {
      final auth = Supabase.instance.client.auth;
      final penunggu = Completer<Session>();
      late final StreamSubscription<AuthState> langganan;
      langganan = auth.onAuthStateChange.listen((keadaan) {
        final sesi = keadaan.session;
        if (sesi != null && !penunggu.isCompleted) {
          penunggu.complete(sesi);
        }
      });
      try {
        final terbuka = await auth.signInWithOAuth(
          OAuthProvider.google,
          redirectTo: 'io.supabase.arahmasadepan://login-callback/',
        );
        if (!terbuka) {
          return 'Login Google tidak bisa dibuka. Coba lagi ya.';
        }
        // Tunggu pengguna selesai di halaman Google. Batas 2 menit
        // supaya tidak menggantung kalau pengguna membatalkan.
        final sesi = await penunggu.future.timeout(
          const Duration(minutes: 2),
          onTimeout: () => throw TimeoutException('google'),
        );
        final res = await http
            .post(
              Uri.parse(
                  '${ApiService.supabaseUrl}/rest/v1/rpc/masuk_dengan_google'),
              headers: {
                'apikey': ApiService.supabaseAnonKey,
                'Authorization': 'Bearer ${sesi.accessToken}',
                'Content-Type': 'application/json',
              },
              body: '{}',
            )
            .timeout(const Duration(seconds: 15));
        if (res.statusCode >= 300) {
          return 'Login Google gagal. Coba lagi ya.';
        }
        final List data = jsonDecode(res.body);
        if (data.isEmpty) {
          return 'Login Google gagal. Coba lagi ya.';
        }
        await _simpanSesi(
            AkunPengguna.fromJson(data.first as Map<String, dynamic>));
        return null;
      } finally {
        await langganan.cancel();
      }
    } on TimeoutException {
      return 'Login Google dibatalkan atau terlalu lama. Coba lagi ya.';
    } on AuthException catch (e) {
      return 'Login Google gagal: ${e.message}';
    } on SocketException {
      return 'TIDAK_ADA_INTERNET';
    } catch (_) {
      return 'Login Google gagal. Coba lagi ya.';
    }
  }

  /// Buat password pertama untuk akun Google yang belum punya
  /// password (RPC buat_password, SQL 14). Mengembalikan null kalau
  /// berhasil, pesan error ramah, atau 'TIDAK_ADA_INTERNET'.
  /// Setelah berhasil, akun bisa login manual dengan email + password.
  static Future<String?> buatPassword(String passwordBaru) async {
    final akun = penggunaAktif;
    if (akun == null || akun.id == null) {
      return 'Akun demo tidak bisa membuat password';
    }
    try {
      final res = await http
          .post(
            Uri.parse(
                '${ApiService.supabaseUrl}/rest/v1/rpc/buat_password'),
            headers: _headers,
            body: jsonEncode({
              'p_id_pengguna': akun.id,
              'p_password_baru': passwordBaru,
            }),
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode >= 300) {
        if (res.body.contains('SUDAH_PUNYA_PASSWORD')) {
          await _simpanSesi(akun.salinDenganPunyaPassword(true));
          return 'Akun ini sudah punya password';
        }
        if (res.body.contains('KATA_SANDI_TIDAK_MEMENUHI_SYARAT')) {
          return 'Password minimal 8 karakter, ada 1 huruf besar '
              'dan 1 simbol';
        }
        throw Exception('HTTP ${res.statusCode}');
      }
      await _simpanSesi(akun.salinDenganPunyaPassword(true));
      return null;
    } catch (_) {
      return 'TIDAK_ADA_INTERNET';
    }
  }

  /// Ganti password akun yang sudah punya password (RPC
  /// ganti_password, SQL 14). Password lama diverifikasi server.
  /// Mengembalikan null kalau berhasil, pesan error ramah, atau
  /// 'TIDAK_ADA_INTERNET'.
  static Future<String?> gantiPassword({
    required String passwordLama,
    required String passwordBaru,
  }) async {
    final akun = penggunaAktif;
    if (akun == null || akun.id == null) {
      return 'Akun demo tidak bisa mengganti password';
    }
    try {
      final res = await http
          .post(
            Uri.parse(
                '${ApiService.supabaseUrl}/rest/v1/rpc/ganti_password'),
            headers: _headers,
            body: jsonEncode({
              'p_id_pengguna': akun.id,
              'p_password_lama': passwordLama,
              'p_password_baru': passwordBaru,
            }),
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode >= 300) {
        if (res.body.contains('PASSWORD_LAMA_SALAH')) {
          return 'Password lama salah';
        }
        if (res.body.contains('PASSWORD_BARU_SAMA')) {
          return 'Password baru tidak boleh sama dengan password lama';
        }
        if (res.body.contains('KATA_SANDI_TIDAK_MEMENUHI_SYARAT')) {
          return 'Password minimal 8 karakter, ada 1 huruf besar '
              'dan 1 simbol';
        }
        if (res.body.contains('BELUM_PUNYA_PASSWORD')) {
          await _simpanSesi(akun.salinDenganPunyaPassword(false));
          return 'Akun ini belum punya password, buat dulu ya';
        }
        throw Exception('HTTP ${res.statusCode}');
      }
      return null;
    } catch (_) {
      return 'TIDAK_ADA_INTERNET';
    }
  }

  static Future<void> logout() async {
    penggunaAktif = null;
    // Akhiri juga sesi Google di Supabase Auth bila ada.
    try {
      await Supabase.instance.client.auth.signOut();
    } catch (_) {
      // Abaikan: logout lokal tetap jalan walau offline.
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keySesi);
    await prefs.remove(_keyCacheAkun);
  }
}
