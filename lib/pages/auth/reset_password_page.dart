import 'package:flutter/material.dart';
import '../../services/auth_service.dart';

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _emailC = TextEditingController();

  @override
  void dispose() {
    _emailC.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await AuthService().resetPassword(_emailC.text);
      navigator.pop();
      messenger.showSnackBar(const SnackBar(
        content: Text('Jika email terdaftar, tautan reset telah dikirim.'),
      ));
    } on AuthException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(e.pesan), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reset Password')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'Masukkan email akun Anda. Tautan untuk membuat '
            'password baru akan dikirim ke email tersebut.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _emailC,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _kirim, child: const Text('Kirim')),
        ],
      ),
    );
  }
}