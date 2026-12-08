import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../services/auth_service.dart';
import '../utils/notifikasi.dart';
import 'jurusan_screen.dart';
import 'konsultasi_screen.dart';
import 'login_screen.dart';
import 'riwayat_screen.dart';
import 'tentang_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Yakin mau keluar dari aplikasi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (yakin != true) return;
    await AuthService.logout();
    if (!context.mounted) return;
    // Popup dulu: logout berhasil. Ke Login setelah user tekan OK.
    await popupSukses(
      context,
      judul: 'Logout Berhasil',
      pesan: 'Kamu sudah keluar. Sampai jumpa lagi!',
    );
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pengguna = AuthService.penggunaAktif;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sistem Pakar Pilih Jurusan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(Icons.school, size: 72, color: Colors.indigo),
          const SizedBox(height: 12),
          if (pengguna != null) ...[
            Text(
              'Halo, ${pengguna.nama}!',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
          ],
          Text(judulSkripsi,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          const Text(
            'Bingung mau lanjut SMA atau SMK? Isi nilai dan minatmu, '
            'sistem pakar akan menalar dengan metode Forward Chaining '
            'dan memberikan rekomendasi jalur dan jurusan yang paling cocok.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            icon: const Icon(Icons.play_arrow),
            label: const Text('Mulai Konsultasi'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const KonsultasiScreen()),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.list),
            label: const Text('Lihat Daftar Jurusan'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DaftarJurusanScreen()),
            ),
          ),
          OutlinedButton.icon(
            icon: const Icon(Icons.history),
            label: const Text('Riwayat Konsultasi'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RiwayatScreen()),
            ),
          ),
          OutlinedButton.icon(
            icon: const Icon(Icons.group),
            label: const Text('Tentang Kelompok'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TentangScreen()),
            ),
          ),
        ],
      ),
    );
  }
}
