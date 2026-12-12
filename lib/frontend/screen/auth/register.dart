import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../backend/layanan/auth.dart';
import '../../komponen/notifikasi.dart';
import '../../../backend/data/validator.dart';
import '../../komponen/komponen_ui.dart';
import '../../tema/tema.dart';
import '../main_container.dart';
import '../profil/atur_password.dart';

// ============================================================================
// REGISTER (tampilan mockup: hero gradasi + kartu form)
// Logika sama seperti sebelumnya: validasi lengkap, checkbox persetujuan,
// popup sukses/gagal, dan auto-login setelah register berhasil.
// Tujuan file: lib/screens/register_screen.dart (menimpa yang lama)
// ============================================================================

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _hpCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _konfirmasiCtrl = TextEditingController();
  bool _sembunyikanPassword = true;
  bool _setuju = false;
  String? _errorSetuju;
  bool _sedangProses = false;

  @override
  void dispose() {
    _namaCtrl.dispose();
    _emailCtrl.dispose();
    _hpCtrl.dispose();
    _passwordCtrl.dispose();
    _konfirmasiCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    setState(() => _errorSetuju =
        _setuju ? null : 'Centang dulu persetujuan untuk melanjutkan');
    if (!_formKey.currentState!.validate() || !_setuju) {
      await popupGagal(
        context,
        judul: 'Register Gagal',
        pesan: 'Masih ada isian yang belum benar, periksa yang '
            'ditandai merah ya.',
      );
      return;
    }
    setState(() => _sedangProses = true);
    final error = await AuthService.register(AkunPengguna(
      nama: _namaCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      noHp: _hpCtrl.text.trim(),
      password: _passwordCtrl.text,
    ));
    if (error == null) {
      // Register berhasil -> langsung login otomatis dengan akun barunya.
      await AuthService.login(_emailCtrl.text.trim(), _passwordCtrl.text);
    }
    if (!mounted) return;
    setState(() => _sedangProses = false);
    if (error != null) {
      await popupGagal(
        context,
        judul: 'Register Gagal',
        pesan: error == 'TIDAK_ADA_INTERNET'
            ? 'Pastikan terhubung ke internet.'
            : error,
      );
      if (!mounted) return;
      return;
    }
    // Popup dulu: register (dan login otomatis) berhasil.
    await popupSukses(
      context,
      judul: 'Register Berhasil',
      pesan: 'Akun kamu sudah dibuat dan tersimpan. Selamat datang, '
          '${_namaCtrl.text.trim()}!',
    );
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const ShellUtamaScreen()),
      (route) => false,
    );
  }

  Future<void> _masukGoogle() async {
    setState(() => _sedangProses = true);
    final error = await AuthService.masukDenganGoogle();
    if (!mounted) return;
    setState(() => _sedangProses = false);
    if (error != null) {
      await popupGagal(
        context,
        judul: 'Login Gagal',
        pesan: error == 'TIDAK_ADA_INTERNET'
            ? 'Pastikan terhubung ke internet.'
            : error,
      );
      return;
    }
    await popupSukses(context, judul: 'Login Berhasil', pesan: '');
    if (!mounted) return;
    if (!(AuthService.penggunaAktif?.punyaPassword ?? true)) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const AturPasswordScreen(bolehNanti: true),
        ),
      );
      if (!mounted) return;
    }
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const ShellUtamaScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            HeroGradasi(
              padding: const EdgeInsets.fromLTRB(16, 44, 24, 52),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: WarnaAplikasi.ivory),
                    tooltip: 'Kembali',
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Buat akun\nbarumu.',
                          style: TextStyle(
                            color: WarnaAplikasi.ivory,
                            fontSize: 29,
                            height: 1.12,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                        ),
                        SizedBox(height: 9),
                        Text(
                          'Akun tersimpan online, riwayat konsultasi '
                          'mengikuti akunmu.',
                          style:
                              TextStyle(color: Color(0xFFD8CFBB), height: 1.55),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -24),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                child: KartuPutih(
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _namaCtrl,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Nama lengkap',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: Validators.nama,
                      ),
                      const SizedBox(height: 13),
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Alamat email',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: Validators.emailGmail,
                      ),
                      const SizedBox(height: 13),
                      TextFormField(
                        controller: _hpCtrl,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Nomor HP (WhatsApp)',
                          hintText: 'Contoh: 081234567890',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        validator: Validators.noHp,
                      ),
                      const SizedBox(height: 13),
                      TextFormField(
                        controller: _passwordCtrl,
                        obscureText: _sembunyikanPassword,
                        decoration: InputDecoration(
                          labelText: 'Kata sandi',
                          prefixIcon: const Icon(Icons.key_outlined),
                          suffixIcon: IconButton(
                            icon: Icon(_sembunyikanPassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined),
                            onPressed: () => setState(() =>
                                _sembunyikanPassword = !_sembunyikanPassword),
                          ),
                        ),
                        validator: Validators.password,
                        onChanged: (_) => setState(() {}),
                      ),
                      // Persyaratan kata sandi di BAWAH kolomnya
                      // (bukan di dalam kotak), tercentang otomatis
                      // saat syaratnya terpenuhi.
                      const SizedBox(height: 8),
                      _SyaratSandi(
                        terpenuhi: _passwordCtrl.text.length >= 8,
                        teks: 'Minimal 8 karakter',
                      ),
                      _SyaratSandi(
                        terpenuhi:
                            RegExp(r'[A-Z]').hasMatch(_passwordCtrl.text),
                        teks: 'Memiliki 1 huruf besar',
                      ),
                      _SyaratSandi(
                        terpenuhi: RegExp(r'[^a-zA-Z0-9]')
                            .hasMatch(_passwordCtrl.text),
                        teks: 'Memiliki 1 simbol (contoh: ! @ # \$ %)',
                      ),
                      const SizedBox(height: 13),
                      TextFormField(
                        controller: _konfirmasiCtrl,
                        obscureText: _sembunyikanPassword,
                        decoration: const InputDecoration(
                          labelText: 'Konfirmasi kata sandi',
                          prefixIcon: Icon(Icons.key_outlined),
                        ),
                        // Konfirmasi hanya divalidasi kesamaannya.
                        validator: (v) => (v ?? '') != _passwordCtrl.text
                            ? 'Kata sandi tidak sama'
                            : null,
                      ),
                      CheckboxListTile(
                        value: _setuju,
                        onChanged: (v) => setState(() {
                          _setuju = v ?? false;
                          if (_setuju) _errorSetuju = null;
                        }),
                        title: const Text(
                          'Saya menyetujui data yang saya isi adalah benar '
                          'dan boleh dipakai untuk keperluan konsultasi di '
                          'aplikasi ini.',
                          style: TextStyle(fontSize: 13, height: 1.45),
                        ),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                      ),
                      if (_errorSetuju != null)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _errorSetuju!,
                            style: TextStyle(
                              color: Color(0xFFA94438),
                              fontSize: 12,
                            ),
                          ),
                        ),
                      const SizedBox(height: 14),
                      TombolGradasi(
                        teks: _sedangProses
                            ? 'Memproses...'
                            : 'Daftar dan Masuk',
                        ikon: Icons.app_registration,
                        onPressed: _sedangProses ? null : _register,
                      ),
                      const SizedBox(height: 11),
                      TombolGoogle(
                        onPressed: _sedangProses ? null : _masukGoogle,
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          const Text('Sudah punya akun? '),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: const Text(
                              'Masuk',
                              style: TextStyle(
                                color: Color(0xFF8A6A24),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


/// Satu baris persyaratan kata sandi di bawah kolom kata sandi:
/// centang hijau kalau terpenuhi, lingkaran abu-abu kalau belum.
class _SyaratSandi extends StatelessWidget {
  final bool terpenuhi;
  final String teks;

  const _SyaratSandi({required this.terpenuhi, required this.teks});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 4, bottom: 3),
      child: Row(
        children: [
          Icon(
            terpenuhi ? Icons.check_circle : Icons.circle_outlined,
            size: 16,
            color: terpenuhi
                ? Color(0xFF5B8C5A)
                : Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          SizedBox(width: 7),
          Text(
            teks,
            style: TextStyle(
              fontSize: 12,
              color: terpenuhi
                  ? Color(0xFF4A7350)
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tombol Masuk dengan Google (logo G teks, tanpa aset eksternal).
class TombolGoogle extends StatelessWidget {
  final VoidCallback? onPressed;
  const TombolGoogle({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE3DDD0)),
              ),
              child: const Text(
                'G',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF4285F4),
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Masuk dengan Google',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}
