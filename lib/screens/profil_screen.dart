import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/riwayat_service.dart';
import '../services/tema_service.dart';
import '../utils/tema_aplikasi.dart';
import '../widgets/komponen_ui.dart';
import 'edit_profil_screen.dart';
import 'keamanan_akun_screen.dart';
import 'login_screen.dart';
import 'riwayat_screen.dart';
import 'tema_screen.dart';
import 'tentang_screen.dart';

// ============================================================================
// PROFIL PENGGUNA (tampilan mockup)
// Foto profil besar, nama/email/nomor HP dari akun aktif, statistik nyata
// dari riwayat lokal akun ini, menu Edit Profil, Riwayat Saya,
// Keamanan Akun, Tentang Kelompok, dan Keluar (popup logout lama tetap).
// Tujuan file: lib/screens/profil_screen.dart (file baru)
// ============================================================================

class ProfilScreen extends StatefulWidget {
  final ValueChanged<int>? onPindahTab;

  const ProfilScreen({super.key, this.onPindahTab});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  int _penandaFoto = 0;

  Future<void> _logout() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Yakin mau keluar dari aplikasi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (yakin != true) return;
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _bukaEditProfil() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EditProfilScreen()),
    );
    if (!mounted) return;
    // Muat ulang avatar setelah kembali dari Edit Profil.
    setState(() => _penandaFoto++);
  }

  @override
  Widget build(BuildContext context) {
    final pengguna = AuthService.penggunaAktif;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<List<HasilKonsultasi>>(
          future: RiwayatService.muat(),
          builder: (context, snapshot) {
            final daftar = snapshot.data ?? [];
            final berhasil =
                daftar.where((h) => h.rekomendasiUtama != null).length;
            final terakhir = daftar.isEmpty ? null : daftar.first;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 26, 20, 110),
              children: [
                Center(
                  child: AvatarProfil(
                    ukuran: 112,
                    penandaMuatUlang: _penandaFoto,
                  ),
                ),
                SizedBox(height: 15),
                Text(
                  pengguna?.nama ?? 'Pengguna',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 20),
                KartuPutih(
                  child: Row(
                    children: [
                      _Statistik(
                        nilai: '${daftar.length}',
                        label: 'Konsultasi',
                      ),
                      _Statistik(
                        nilai: '$berhasil',
                        label: 'Ada Rekomendasi',
                      ),
                      _Statistik(
                        nilai: terakhir?.rekomendasiUtama?.kode ?? '-',
                        label: 'Terakhir',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                KartuPutih(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Column(
                    children: [
                      BarisMenu(
                        ikon: Icons.person_outline,
                        warnaLatar: const Color(0xFFDBEAFE),
                        warnaIkon: WarnaAplikasi.biru,
                        judul: 'Edit Profil',
                        keterangan: 'Ganti foto profil dan lihat data akun',
                        onTap: _bukaEditProfil,
                      ),
                      Divider(
                          height: 1,
                          color: Theme.of(context).colorScheme.outlineVariant),
                      BarisMenu(
                        ikon: Icons.history,
                        warnaLatar: const Color(0xFFFCE7F3),
                        warnaIkon: WarnaAplikasi.pink,
                        judul: 'Riwayat Saya',
                        keterangan: daftar.isEmpty
                            ? 'Belum ada hasil konsultasi'
                            : '${daftar.length} hasil konsultasi akun ini',
                        // Dibuka sebagai halaman di atas Profil, sama
                        // seperti Edit Profil/Keamanan, supaya tombol
                        // back kembali ke Profil (bukan keluar apk).
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (konteksRiwayat) => RiwayatScreen(
                              sebagaiHalaman: true,
                              onMulaiKonsultasi: () {
                                Navigator.pop(konteksRiwayat);
                                widget.onPindahTab?.call(2);
                              },
                            ),
                          ),
                        ),
                      ),
                      Divider(
                          height: 1,
                          color: Theme.of(context).colorScheme.outlineVariant),
                      BarisMenu(
                        ikon: Icons.brightness_6_outlined,
                        warnaLatar: const Color(0xFFEDE9FE),
                        warnaIkon: WarnaAplikasi.ungu,
                        judul: 'Tema Aplikasi',
                        keterangan: 'Mode aktif: '
                            '${TemaService.labelModeAktif}',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const TemaScreen(),
                          ),
                        ),
                      ),
                      Divider(
                          height: 1,
                          color: Theme.of(context).colorScheme.outlineVariant),
                      BarisMenu(
                        ikon: Icons.shield_outlined,
                        warnaLatar: const Color(0xFFEDE9FE),
                        warnaIkon: WarnaAplikasi.ungu,
                        judul: 'Keamanan Akun',
                        keterangan: 'Status kata sandi dan data akun',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const KeamananAkunScreen(),
                          ),
                        ),
                      ),
                      Divider(
                          height: 1,
                          color: Theme.of(context).colorScheme.outlineVariant),
                      BarisMenu(
                        ikon: Icons.groups_outlined,
                        warnaLatar: const Color(0xFFFEF3C7),
                        warnaIkon: const Color(0xFFD97706),
                        judul: 'Tentang Kelompok',
                        keterangan: 'Judul dan anggota kelompok UAS',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const TentangScreen(),
                          ),
                        ),
                      ),
                      Divider(
                          height: 1,
                          color: Theme.of(context).colorScheme.outlineVariant),
                      BarisMenu(
                        ikon: Icons.logout,
                        warnaLatar: const Color(0xFFCCFBF1),
                        warnaIkon: WarnaAplikasi.teal,
                        judul: 'Keluar',
                        keterangan: 'Riwayat tetap tersimpan di akunmu',
                        onTap: _logout,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Statistik extends StatelessWidget {
  final String nilai;
  final String label;

  const _Statistik({required this.nilai, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            nilai,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
