import 'package:flutter/material.dart';

// ============================================================================
// NOTIFIKASI POPUP SUKSES & GAGAL
// Dipakai setiap kali sebuah aksi/input BERHASIL, supaya pengguna dapat
// konfirmasi yang jelas (bukan cuma halaman langsung pindah):
// login berhasil, register berhasil, konsultasi berhasil, logout berhasil.
// Popup ini menunggu user menekan OK dulu (await), baru halaman berpindah -
// urutan pemanggilannya: aksi sukses -> popupSukses(...) -> navigasi.
// ============================================================================

Future<void> popupSukses(
  BuildContext context, {
  required String judul,
  required String pesan,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => AlertDialog(
      icon: const Icon(Icons.check_circle, color: Color(0xFF5B8C5A), size: 48),
      title: Text(judul, textAlign: TextAlign.center),
      content: pesan.isEmpty
          ? null
          : Text(pesan, textAlign: TextAlign.center),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

/// Popup untuk aksi/input yang GAGAL: ikon silang merah, pesan errornya
/// ditampilkan apa adanya dari hasil validasi / AuthService / API.
/// Sama seperti popupSukses: menunggu user tekan OK dulu.
Future<void> popupGagal(
  BuildContext context, {
  required String judul,
  required String pesan,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => AlertDialog(
      icon: const Icon(Icons.cancel, color: Color(0xFFB5544A), size: 48),
      title: Text(judul, textAlign: TextAlign.center),
      content: pesan.isEmpty
          ? null
          : Text(pesan, textAlign: TextAlign.center),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}
