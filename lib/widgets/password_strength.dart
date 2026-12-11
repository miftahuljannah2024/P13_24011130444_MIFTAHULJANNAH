import 'package:flutter/material.dart';

String? validasiPassword(String? p) {
  if (p == null || p.length < 8) return 'Minimal 8 karakter';
  if (!RegExp(r'[A-Z]').hasMatch(p)) return 'Minimal 1 huruf kapital';
  if (!RegExp(r'[0-9]').hasMatch(p)) return 'Minimal 1 angka';
  return null;
}

/// Skor 0-4: panjang, kapital, angka, simbol/panjang >= 12.
int skorPassword(String p) {
  var skor = 0;
  if (p.length >= 8) skor++;
  if (RegExp(r'[A-Z]').hasMatch(p)) skor++;
  if (RegExp(r'[0-9]').hasMatch(p)) skor++;
  if (RegExp(r'[^A-Za-z0-9]').hasMatch(p) || p.length >= 12) skor++;
  return skor;
}

class IndikatorPassword extends StatelessWidget {
  const IndikatorPassword({super.key, required this.password});
  final String password;

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) return const SizedBox.shrink();
    final skor = skorPassword(password);
    final (label, warna) = switch (skor) {
      <= 1 => ('Lemah', Colors.red),
      <= 3 => ('Sedang', Colors.orange),
      _ => ('Kuat', Colors.green),
    };
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: LinearProgressIndicator(
              value: skor / 4,
              color: warna,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: warna)),
        ],
      ),
    );
  }
}