import 'package:flutter/material.dart';

import '../../../backend/layanan/auth.dart';
import '../../komponen/notifikasi.dart';
import '../../../backend/data/validator.dart';
import '../../komponen/komponen_ui.dart';
import '../../tema/tema.dart';
import 'register.dart';
import '../main_container.dart';
import '../profil/atur_password.dart';

// ============================================================================
// LOGIN (tampilan mockup: hero gradasi + kartu form)
// Logika sama seperti sebelumnya: validasi lama, popup sukses/gagal,
// lalu masuk shell utama. Tombol demo mengisi akun demo presentasi.
// Tujuan file: lib/screens/login_screen.dart (menimpa yang lama)
// ============================================================================

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _sembunyikanPassword = true;
  bool _sedangProses = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _sedangProses = true);
    final error =
        await AuthService.login(_emailCtrl.text.trim(), _passwordCtrl.text);
    if (!mounted) return;
    setState(() => _sedangProses = false);
    if (error != null) {
      await popupGagal(
        context,
        judul: 'Login Gagal',
        pesan: error == 'TIDAK_ADA_INTERNET'
            ? 'Pastikan terhubung ke internet.'
            : 'Email atau password salah.',
      );
      return;
    }
    // Popup dulu: login berhasil. Navigasi setelah user tekan OK.
    await popupSukses(
      context,
      judul: 'Login Berhasil',
      pesan: '',
    );
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const ShellUtamaScreen()),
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
    // Akun Google yang belum punya password diminta membuat dulu
    // (boleh "Nanti Saja", pengingatnya ada di Keamanan Akun).
    if (!(AuthService.penggunaAktif?.punyaPassword ?? true)) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const AturPasswordScreen(bolehNanti: true),
        ),
      );
      if (!mounted) return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const ShellUtamaScreen()),
    );
  }

  void _loginDemo() {
    _emailCtrl.text = AuthService.akunDemo.email;
    _passwordCtrl.text = AuthService.akunDemo.password;
    _login();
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
            const HeroGradasi(
              padding: EdgeInsets.fromLTRB(24, 54, 24, 52),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _LogoKecil(),
                  SizedBox(height: 20),
                  Text(
                    'ArahMasaDepan',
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
                    'Temukan arah masa depanmu. Rekomendasi jalur dan '
                    'jurusan SMA/SMK dengan metode Forward Chaining.',
                    style: TextStyle(color: Color(0xFFD8CFBB), height: 1.55),
                  ),
                ],
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -24),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: KartuPutih(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Selamat datang kembali',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Masuk untuk melanjutkan konsultasi dan melihat '
                        'riwayat rekomendasi kamu.',
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, height: 1.5),
                      ),
                      const SizedBox(height: 18),
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Alamat email',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: Validators.email,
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
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'Kata sandi wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 20),
                      TombolGradasi(
                        teks: _sedangProses
                            ? 'Memproses...'
                            : 'Masuk ke Aplikasi',
                        ikon: Icons.login,
                        onPressed: _sedangProses ? null : _login,
                      ),
                      const SizedBox(height: 11),
                      TombolGoogle(
                        onPressed: _sedangProses ? null : _masukGoogle,
                      ),
                      const SizedBox(height: 11),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: _sedangProses ? null : _loginDemo,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'Coba Akun Demo',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          children: [
                            const Text('Belum punya akun? '),
                            GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const RegisterScreen(),
                                ),
                              ),
                              child: const Text(
                                'Daftar sekarang',
                                style: TextStyle(
                                  color: Color(0xFF8A6A24),
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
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

class _LogoKecil extends StatelessWidget {
  const _LogoKecil();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 62,
      height: 62,
      decoration: BoxDecoration(
        color: WarnaAplikasi.ivory.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Icon(Icons.explore_outlined, color: WarnaAplikasi.ivory, size: 34),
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
