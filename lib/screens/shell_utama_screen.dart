import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/status_koneksi_service.dart';
import '../utils/tema_aplikasi.dart';
import 'hasil_screen.dart';
import 'home_screen.dart';
import 'jurusan_screen.dart';
import 'konsultasi_screen.dart';
import 'profil_screen.dart';
import 'riwayat_screen.dart';

// ============================================================================
// SHELL UTAMA: nav bar bawah melayang 5 tab
// Beranda, Jurusan, Konsultasi, Riwayat, Profil.
// Tab berpindah tanpa menumpuk route (IndexedStack), jadi form konsultasi
// dan filter jurusan tidak hilang saat pindah tab sebentar.
// Dashboard/Riwayat/Profil dimuat ulang setiap kali tabnya dibuka supaya
// data riwayat dan foto profil selalu yang terbaru.
// Tujuan file: lib/screens/shell_utama_screen.dart (file baru)
// ============================================================================

class ShellUtamaScreen extends StatefulWidget {
  const ShellUtamaScreen({super.key});

  @override
  State<ShellUtamaScreen> createState() => _ShellUtamaScreenState();
}

class _ShellUtamaScreenState extends State<ShellUtamaScreen> {
  int _tabAktif = 0;

  // Popup internet terputus: hanya saat transisi online -> offline
  // setelah login, sekali per episode putus, tidak menumpuk.
  bool _sebelumnyaOnline = true;
  bool _popupOfflineTampil = false;

  @override
  void initState() {
    super.initState();
    _sebelumnyaOnline = StatusKoneksiService.online.value;
    StatusKoneksiService.mulai();
    StatusKoneksiService.online.addListener(_padaKoneksiBerubah);
  }

  @override
  void dispose() {
    StatusKoneksiService.online.removeListener(_padaKoneksiBerubah);
    StatusKoneksiService.berhenti();
    super.dispose();
  }

  void _padaKoneksiBerubah() {
    final online = StatusKoneksiService.online.value;
    final baruPutus = _sebelumnyaOnline && !online;
    _sebelumnyaOnline = online;
    if (baruPutus && mounted && !_popupOfflineTampil) {
      _tampilkanPopupOffline();
    }
  }

  Future<void> _tampilkanPopupOffline() async {
    _popupOfflineTampil = true;
    var masihOffline = true;
    while (masihOffline && mounted) {
      final cobaLagi = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (konteksDialog) => AlertDialog(
          icon: const Icon(Icons.wifi_off, color: Colors.red, size: 48),
          title: const Text('Internet Terputus', textAlign: TextAlign.center),
          content: const Text(
            'Koneksi internetmu terputus. Periksa Wi-Fi atau data '
            'selulermu, lalu coba lagi.',
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(konteksDialog, false),
              child: const Text('OK'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(konteksDialog, true),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
      if (cobaLagi != true) break; // OK: tutup, tidak diulang episode ini
      // Coba Lagi: cek koneksi saat itu juga.
      masihOffline = !await StatusKoneksiService.cekSekarang();
      // Kalau masih offline, popup tampil lagi dengan keterangan sama;
      // kalau sudah online, keluar dari loop dan popup tertutup.
    }
    _popupOfflineTampil = false;
  }

  // Naik setiap pindah tab; dipakai sebagai key untuk memuat ulang
  // Dashboard, Riwayat, dan Profil.
  int _kunjungan = 0;

  void _pindahTab(int tab) {
    if (tab == _tabAktif) return;
    setState(() {
      _tabAktif = tab;
      _kunjungan++;
    });
  }

  void _tampilkanHasil(HasilKonsultasi hasil) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (konteksHasil) => HasilScreen(
          hasil: hasil,
          onLihatRiwayat: () {
            Navigator.pop(konteksHasil);
            _pindahTab(3);
          },
          onKonsultasiLagi: () {
            Navigator.pop(konteksHasil);
            _pindahTab(2);
          },
          onMulaiKonsultasi: () {
            Navigator.pop(konteksHasil);
            _pindahTab(2);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final halaman = <Widget>[
      HomeScreen(
        key: ValueKey('beranda-$_kunjungan'),
        onPindahTab: _pindahTab,
        onTampilkanHasil: _tampilkanHasil,
      ),
      DaftarJurusanScreen(
        onMulaiKonsultasi: () => _pindahTab(2),
      ),
      KonsultasiScreen(onHasil: _tampilkanHasil),
      RiwayatScreen(
        key: ValueKey('riwayat-$_kunjungan'),
        onTampilkanHasil: _tampilkanHasil,
        onMulaiKonsultasi: () => _pindahTab(2),
      ),
      ProfilScreen(
        key: ValueKey('profil-$_kunjungan'),
        onPindahTab: _pindahTab,
      ),
    ];

    // Tombol back HP: kalau sedang di tab selain Beranda, kembali
    // ke Beranda dulu; di Beranda baru benar-benar keluar aplikasi.
    return PopScope(
      canPop: _tabAktif == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _pindahTab(0);
      },
      child: Scaffold(
        body: Stack(
          children: [
            IndexedStack(index: _tabAktif, children: halaman),
            Positioned(
              left: 14,
              right: 14,
              bottom: 14,
              child: _NavBarMelayang(
                tabAktif: _tabAktif,
                onPindahTab: _pindahTab,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavBarMelayang extends StatelessWidget {
  final int tabAktif;
  final ValueChanged<int> onPindahTab;

  const _NavBarMelayang({
    required this.tabAktif,
    required this.onPindahTab,
  });

  static const _menu = <(IconData, String)>[
    (Icons.home_outlined, 'Beranda'),
    (Icons.menu_book_outlined, 'Jurusan'),
    (Icons.explore_outlined, 'Konsultasi'),
    (Icons.history, 'Riwayat'),
    (Icons.person_outline, 'Profil'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1F2D50).withValues(alpha: 0.16),
            blurRadius: 34,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Row(
        children: [
          for (var i = 0; i < _menu.length; i++)
            Expanded(
              child: _TombolNav(
                ikon: _menu[i].$1,
                label: _menu[i].$2,
                aktif: i == tabAktif,
                onTap: () => onPindahTab(i),
              ),
            ),
        ],
      ),
    );
  }
}

class _TombolNav extends StatelessWidget {
  final IconData ikon;
  final String label;
  final bool aktif;
  final VoidCallback onTap;

  const _TombolNav({
    required this.ikon,
    required this.label,
    required this.aktif,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            gradient: aktif ? WarnaAplikasi.gradasiTombol : null,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                ikon,
                size: 21,
                color: aktif
                    ? Colors.white
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: aktif
                      ? Colors.white
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
