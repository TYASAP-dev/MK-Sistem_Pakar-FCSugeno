import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/auth_service.dart';
import '../utils/notifikasi.dart';
import '../utils/validators.dart';
import 'home_screen.dart';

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
      await popupGagal(context, judul: 'Register Gagal', pesan: error);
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
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _namaCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama Lengkap',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              validator: Validators.nama,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
              validator: Validators.email,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _hpCtrl,
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Nomor HP (WhatsApp)',
                hintText: 'Contoh: 081234567890',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ),
              validator: Validators.noHp,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordCtrl,
              obscureText: _sembunyikanPassword,
              decoration: InputDecoration(
                labelText: 'Password',
                hintText: 'Minimal 8 karakter, ada huruf dan angka',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.key),
                suffixIcon: IconButton(
                  icon: Icon(_sembunyikanPassword
                      ? Icons.visibility
                      : Icons.visibility_off),
                  onPressed: () => setState(
                      () => _sembunyikanPassword = !_sembunyikanPassword),
                ),
              ),
              validator: Validators.password,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _konfirmasiCtrl,
              obscureText: _sembunyikanPassword,
              decoration: const InputDecoration(
                labelText: 'Konfirmasi Password',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.key_outlined),
              ),
              // Dibandingkan dengan isi password SAAT tombol ditekan
              // (dibaca langsung dari controller, bukan hasil build lama).
              validator: (v) {
                if ((v ?? '').isEmpty) {
                  return 'Konfirmasi password wajib diisi';
                }
                if (v != _passwordCtrl.text) {
                  return 'Konfirmasi password tidak sama';
                }
                return null;
              },
            ),
            CheckboxListTile(
              value: _setuju,
              onChanged: (v) => setState(() {
                _setuju = v ?? false;
                if (_setuju) _errorSetuju = null;
              }),
              title: const Text(
                'Saya menyetujui data yang saya isi adalah benar dan '
                'boleh dipakai untuk keperluan konsultasi di aplikasi ini.',
              ),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
            if (_errorSetuju != null)
              Text(_errorSetuju!,
                  style: TextStyle(color: Colors.red.shade700, fontSize: 12)),
            const SizedBox(height: 12),
            FilledButton.icon(
              icon: const Icon(Icons.app_registration),
              label: Text(_sedangProses ? 'Memproses...' : 'Register'),
              onPressed: _sedangProses ? null : _register,
            ),
          ],
        ),
      ),
    );
  }
}
