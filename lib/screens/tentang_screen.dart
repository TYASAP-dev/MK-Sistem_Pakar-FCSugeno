import 'package:flutter/material.dart';

import '../data/app_data.dart';

class TentangScreen extends StatelessWidget {
  const TentangScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang Kelompok')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(judulSkripsi, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          const Text('Anggota kelompok:'),
          for (var i = 0; i < anggotaKelompok.length; i++)
            ListTile(
              leading: CircleAvatar(child: Text('${i + 1}')),
              title: Text(anggotaKelompok[i]),
            ),
          const SizedBox(height: 12),
          const Text(
            'Metode: Forward Chaining. Teknologi: Flutter (Dart), '
            'API PHP Native, database MySQL di Laragon.',
          ),
        ],
      ),
    );
  }
}
