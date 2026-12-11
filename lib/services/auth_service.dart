import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthException implements Exception {
  const AuthException(this.pesan);
  final String pesan;

  @override
  String toString() => pesan;
}

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Future<void> daftar({
    required String nama,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user!;
      await user.updateDisplayName(nama.trim());
      await user.sendEmailVerification();
      await _simpanProfil(user, nama: nama.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(_pesanError(e.code));
    }
  }

  Future<void> masuk({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(_pesanError(e.code));
    }
  }

  /// google_sign_in 7.x. Mengembalikan false jika dibatalkan.
  Future<bool> masukDenganGoogle() async {
    try {
      final akun = await GoogleSignIn.instance.authenticate();
      final idToken = akun.authentication.idToken;
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final hasil = await _auth.signInWithCredential(credential);
      await _simpanProfil(hasil.user!);
      return true;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return false;
      throw AuthException('Login Google gagal (${e.code.name})');
    } on FirebaseAuthException catch (e) {
      throw AuthException(_pesanError(e.code));
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(_pesanError(e.code));
    }
  }

  Future<void> kirimUlangVerifikasi() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw AuthException(_pesanError(e.code));
    }
  }

  /// Muat ulang data user; true jika email sudah diverifikasi.
  Future<bool> cekVerifikasi() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    await user.reload();
    final segar = _auth.currentUser!;
    // paksa refresh token agar userChanges() memancarkan event
    if (segar.emailVerified) await segar.getIdToken(true);
    return segar.emailVerified;
  }

  Future<void> updateNama(String nama) async {
    final user = _auth.currentUser;
    if (user == null) throw const AuthException('Belum login');
    await user.updateDisplayName(nama.trim());
    await _db.collection('users').doc(user.uid).set(
      {'nama': nama.trim()},
      SetOptions(merge: true),
    );
  }

  Future<void> keluar() async {
    await GoogleSignIn.instance.signOut();
    await _auth.signOut();
  }

  Future<void> _simpanProfil(User user, {String? nama}) {
    return _db.collection('users').doc(user.uid).set({
      'nama': nama ?? user.displayName ?? '',
      'email': user.email,
      'fotoUrl': user.photoURL,
      'terakhirLogin': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  String _pesanError(String code) => switch (code) {
        // proyek baru: email/password salah -> invalid-credential
        'invalid-credential' ||
        'user-not-found' ||
        'wrong-password' =>
          'Email atau password salah.',
        'email-already-in-use' => 'Email sudah terdaftar.',
        'weak-password' => 'Password terlalu lemah.',
        'invalid-email' => 'Format email tidak valid.',
        'user-disabled' => 'Akun dinonaktifkan administrator.',
        'too-many-requests' => 'Terlalu banyak percobaan. Coba lagi nanti.',
        'network-request-failed' => 'Tidak ada koneksi internet.',
        'requires-recent-login' => 'Silakan login ulang.',
        _ => 'Terjadi kesalahan ($code).',
      };
}