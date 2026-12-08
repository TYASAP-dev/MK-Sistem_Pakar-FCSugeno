import 'package:flutter/material.dart';

import '../data/app_data.dart';
import 'hasil_screen.dart';

class RiwayatScreen extends StatelessWidget {
  const RiwayatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Konsultasi')),
      body: riwayatLokal.isEmpty
          ? const Center(child: Text('Belum ada konsultasi.'))
          : ListView.builder(
              itemCount: riwayatLokal.length,
              itemBuilder: (context, i) {
                final h = riwayatLokal[i];
                return ListTile(
                  title: Text(h.namaSiswa),
                  subtitle: Text(h.rekomendasiUtama?.nama ??
                      'Belum ada rekomendasi pasti'),
                  trailing: Text(
                      '${h.waktu.hour.toString().padLeft(2, '0')}:${h.waktu.minute.toString().padLeft(2, '0')}'),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => HasilScreen(hasil: h)),
                  ),
                );
              },
            ),
    );
  }
}
