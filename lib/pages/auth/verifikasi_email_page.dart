import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../services/auth_service.dart';

class VerifikasiEmailPage extends StatelessWidget {
  const VerifikasiEmailPage({super.key});

  Future<void> _aksi(
    BuildContext context,
    Future<String> Function() proses,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final pesan = await proses();
      messenger.showSnackBar(SnackBar(content: Text(pesan)));
    } on AuthException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.pesan)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    final email = FirebaseAuth.instance.currentUser?.email ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('Verifikasi Email')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.mark_email_unread, size: 80),
              const SizedBox(height: 16),
              const Text('Tautan verifikasi telah dikirim ke:'),
              Text(
                email,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Buka email (cek juga folder spam), klik tautannya, '
                'lalu tekan tombol di bawah.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => _aksi(context, () async {
                  final ok = await auth.cekVerifikasi();
                  return ok ? 'Email terverifikasi' : 'Belum terverifikasi';
                }),
                child: const Text('Saya sudah verifikasi'),
              ),
              TextButton(
                onPressed: () => _aksi(context, () async {
                  await auth.kirimUlangVerifikasi();
                  return 'Email verifikasi dikirim ulang';
                }),
                child: const Text('Kirim ulang email'),
              ),
              TextButton(
                onPressed: auth.keluar,
                child: const Text('Keluar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}