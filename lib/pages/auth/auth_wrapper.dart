import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../home_page.dart';
import 'login_page.dart';
import 'verifikasi_email_page.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.userChanges(),
      builder: (context, snapshot) {
        // 1. Menunggu Firebase memulihkan sesi
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // 2. Belum login
        final user = snapshot.data;
        if (user == null) return const LoginPage();

        // 3. Login email/password tetapi belum verifikasi
        final pakaiPassword =
            user.providerData.any((p) => p.providerId == 'password');
        if (pakaiPassword && !user.emailVerified) {
          return const VerifikasiEmailPage();
        }

        // 4. Sudah login
        return const HomePage();
      },
    );
  }
}