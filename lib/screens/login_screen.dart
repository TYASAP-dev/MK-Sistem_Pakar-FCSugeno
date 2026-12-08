import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../utils/notifikasi.dart';
import '../utils/validators.dart';
import 'home_screen.dart';
import 'register_screen.dart';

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

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _sedangProses = true);
    final error =
        await AuthService.login(_emailCtrl.text.trim(), _passwordCtrl.text);
    if (!mounted) return;
    setState(() => _sedangProses = false);
    if (error != null) {
      await popupGagal(context, judul: 'Login Gagal', pesan: error);
      return;
    }
    // Popup dulu: login berhasil. Navigasi setelah user tekan OK.
    await popupSukses(
      context,
      judul: 'Login Berhasil',
      pesan: 'Selamat datang, ${AuthService.penggunaAktif?.nama ?? ''}!',
    );
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Icon(Icons.lock, size: 64, color: Colors.indigo),
            const SizedBox(height: 8),
            const Text(
              'Silakan login dulu untuk menggunakan aplikasi.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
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
              controller: _passwordCtrl,
              obscureText: _sembunyikanPassword,
              decoration: InputDecoration(
                labelText: 'Password',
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
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Password wajib diisi' : null,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              icon: const Icon(Icons.login),
              label: Text(_sedangProses ? 'Memproses...' : 'Login'),
              onPressed: _sedangProses ? null : _login,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RegisterScreen()),
              ),
              child: const Text('Belum punya akun? Register di sini'),
            ),
            const SizedBox(height: 12),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Akun demo untuk presentasi:\n'
                  'Email: demo@sispakar.id\n'
                  'Password: demo1234',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
