import 'package:flutter/material.dart';

import '../models/models.dart';
import 'jurusan_screen.dart';

class HasilScreen extends StatelessWidget {
  final HasilKonsultasi hasil;
  const HasilScreen({super.key, required this.hasil});

  @override
  Widget build(BuildContext context) {
    final utama = hasil.rekomendasiUtama;
    return Scaffold(
      appBar: AppBar(title: const Text('Hasil Rekomendasi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Halo, ${hasil.namaSiswa}!',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          if (utama == null) ...[
            const Text(
              'Belum ada aturan yang terpenuhi penuh, jadi sistem belum bisa '
              'memberikan rekomendasi pasti. Coba naikkan nilai / minat yang '
              'paling kamu kuasai, atau tambahkan aturan baru di knowledge_base.dart.',
            ),
          ] else ...[
            Card(
              color: Colors.indigo.shade50,
              child: ListTile(
                leading: const Icon(Icons.recommend, color: Colors.indigo),
                title: Text(utama.nama),
                subtitle: Text(
                    'Jalur ${utama.jalur} - Rumpun ${utama.rumpun}\n${utama.prospek}'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => DetailJurusanScreen(jurusan: utama)),
                ),
              ),
            ),
            if (hasil.alternatif.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('Alternatif lain',
                  style: Theme.of(context).textTheme.titleMedium),
              for (final j in hasil.alternatif)
                ListTile(
                  title: Text(j.nama),
                  subtitle: Text('Jalur ${j.jalur} - ${j.rumpun}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => DetailJurusanScreen(jurusan: j)),
                  ),
                ),
            ],
          ],
          const SizedBox(height: 20),
          Text('Jejak Penalaran Forward Chaining',
              style: Theme.of(context).textTheme.titleMedium),
          const Text(
              'Aturan yang terpicu, berurutan - ini yang ditunjukkan saat presentasi:'),
          const SizedBox(height: 8),
          for (final a in hasil.aturanTerpicu)
            ListTile(
              dense: true,
              leading: Chip(label: Text(a.id)),
              title: Text('IF ${a.premis.join(' AND ')} THEN ${a.kesimpulan}'),
              subtitle: Text(a.penjelasan),
            ),
          const SizedBox(height: 12),
          Text('Fakta akhir', style: Theme.of(context).textTheme.titleMedium),
          Wrap(
            spacing: 6,
            children: [
              for (final f in hasil.faktaAkhir) Chip(label: Text(f)),
            ],
          ),
        ],
      ),
    );
  }
}
