import 'package:flutter/material.dart';

import '../services/tema_service.dart';
import '../utils/tema_aplikasi.dart';
import '../widgets/komponen_ui.dart';

// ============================================================================
// PENGATURAN TEMA APLIKASI (dari Profil > Tema Aplikasi)
// Tiga pilihan: Terang, Gelap, Ikuti Sistem. Pilihan langsung berlaku
// dan tersimpan persisten; pintasan di Beranda hanya Terang <-> Gelap.
// Tujuan file: lib/screens/tema_screen.dart (file baru)
// ============================================================================

class TemaScreen extends StatelessWidget {
  const TemaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pilihan = <(ThemeMode, IconData, String, String)>[
      (
        ThemeMode.light,
        Icons.light_mode_outlined,
        'Terang',
        'Tampilan cerah seperti semula.',
      ),
      (
        ThemeMode.dark,
        Icons.dark_mode_outlined,
        'Gelap',
        'Tampilan gelap, nyaman di mata saat malam.',
      ),
      (
        ThemeMode.system,
        Icons.brightness_auto_outlined,
        'Ikuti Sistem',
        'Mengikuti pengaturan terang/gelap HP kamu.',
      ),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Tema Aplikasi')),
      body: ValueListenableBuilder<ThemeMode>(
        valueListenable: TemaService.mode,
        builder: (context, modeAktif, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
          children: [
            KartuPutih(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Column(
                children: [
                  for (var i = 0; i < pilihan.length; i++) ...[
                    if (i > 0)
                      Divider(
                        height: 1,
                        indent: 56,
                        color: Theme.of(context).colorScheme.outlineVariant,
                      ),
                    RadioListTile<ThemeMode>(
                      value: pilihan[i].$1,
                      groupValue: modeAktif,
                      onChanged: (mode) {
                        if (mode != null) TemaService.atur(mode);
                      },
                      activeColor: WarnaAplikasi.ungu,
                      secondary: Icon(
                        pilihan[i].$2,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      title: Text(
                        pilihan[i].$3,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(pilihan[i].$4),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Pintasan matahari/bulan di Beranda hanya berganti '
              'Terang dan Gelap. Pilihan Ikuti Sistem ada di sini.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.55,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
