import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/riwayat_service.dart';
import 'hasil_screen.dart';

// Riwayat sekarang DIMUAT dari penyimpanan persisten (RiwayatService),
// bukan lagi dari variabel di memori - jadi tidak hilang setelah
// logout, aplikasi ditutup, atau debug di-run ulang.
class RiwayatScreen extends StatelessWidget {
  const RiwayatScreen({super.key});

  String _formatWaktu(DateTime w) =>
      '${w.day.toString().padLeft(2, '0')}/'
      '${w.month.toString().padLeft(2, '0')} '
      '${w.hour.toString().padLeft(2, '0')}:'
      '${w.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Konsultasi')),
      body: FutureBuilder<List<HasilKonsultasi>>(
        future: RiwayatService.muat(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final daftar = snapshot.data ?? [];
          if (daftar.isEmpty) {
            return const Center(child: Text('Belum ada konsultasi.'));
          }
          return ListView.builder(
            itemCount: daftar.length,
            itemBuilder: (context, i) {
              final h = daftar[i];
              return ListTile(
                title: Text(h.namaSiswa),
                subtitle: Text(h.rekomendasiUtama?.nama ??
                    'Belum ada rekomendasi pasti'),
                trailing: Text(_formatWaktu(h.waktu)),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => HasilScreen(hasil: h)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
