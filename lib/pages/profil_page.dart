import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/foto_profil_uploader.dart';

class ProfilPage extends StatelessWidget {
  const ProfilPage({super.key});

  Future<void> _editNama(BuildContext context, String namaLama) async {
    final c = TextEditingController(text: namaLama);
    final namaBaru = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Nama'),
        content: TextField(controller: c, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, c.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (namaBaru == null || namaBaru.isEmpty) return;
    await AuthService().updateNama(namaBaru);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Saya')),
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.userChanges(),
        builder: (context, snap) {
          final user = snap.data;
          if (user == null) return const SizedBox.shrink();
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              FotoProfilUploader(user: user),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.badge_outlined),
                title: Text(user.displayName ?? '-'),
                subtitle: const Text('Nama'),
                trailing: IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () =>
                      _editNama(context, user.displayName ?? ''),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.email_outlined),
                title: Text(user.email ?? '-'),
                subtitle: Text(user.emailVerified
                    ? 'Terverifikasi'
                    : 'Belum terverifikasi'),
              ),
              ListTile(
                leading: const Icon(Icons.login),
                title: Text(user.providerData
                    .map((p) => p.providerId)
                    .join(', ')),
                subtitle: const Text('Metode login'),
              ),
            ],
          );
        },
      ),
    );
  }
}