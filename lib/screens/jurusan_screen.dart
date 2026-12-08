import 'package:flutter/material.dart';

import '../data/knowledge_base.dart';
import '../models/models.dart';

class DaftarJurusanScreen extends StatelessWidget {
  const DaftarJurusanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Jurusan')),
      body: ListView.builder(
        itemCount: daftarJurusan.length,
        itemBuilder: (context, i) {
          final j = daftarJurusan[i];
          return ListTile(
            title: Text(j.nama),
            subtitle: Text('Jalur ${j.jalur} - ${j.rumpun}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => DetailJurusanScreen(jurusan: j)),
            ),
          );
        },
      ),
    );
  }
}

class DetailJurusanScreen extends StatelessWidget {
  final Jurusan jurusan;
  const DetailJurusanScreen({super.key, required this.jurusan});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(jurusan.nama)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Jalur: ${jurusan.jalur}'),
          Text('Rumpun: ${jurusan.rumpun}'),
          const SizedBox(height: 12),
          Text(jurusan.deskripsi),
          const SizedBox(height: 12),
          Text('Prospek: ${jurusan.prospek}'),
        ],
      ),
    );
  }
}
