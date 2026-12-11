import 'dart:async';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import '../config.dart';

class StorageService {
  final FirebaseStorage _storage = storageInstance();

  Future<String> uploadFotoProfil({
    required String uid,
    required File file,
    void Function(double progress)? onProgress,
  }) async {
    final nama = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final ref = _storage.ref('profil/$uid/$nama');
    await _upload(ref, file, 'image/jpeg', onProgress);
    final url = await ref.getDownloadURL();

    final isi = await _storage.ref('profil/$uid').listAll();
    for (final item in isi.items) {
      if (item.fullPath != ref.fullPath) await item.delete();
    }
    return url;
  }

  Future<void> uploadDokumen({
    required String uid,
    required File file,
    required String nama,
    void Function(double progress)? onProgress,
  }) {
    final tipe =
        nama.toLowerCase().endsWith('.png') ? 'image/png' : 'image/jpeg';
    return _upload(
      _storage.ref('dokumen/$uid/$nama'),
      file,
      tipe,
      onProgress,
    );
  }

  Future<List<FullMetadata>> listDokumen(String uid) async {
    final hasil = await _storage.ref('dokumen/$uid').listAll();
    return Future.wait(hasil.items.map((r) => r.getMetadata()));
  }

  Future<void> hapus(String fullPath) => _storage.ref(fullPath).delete();

  Future<void> _upload(
    Reference ref,
    File file,
    String contentType,
    void Function(double)? onProgress,
  ) async {
    final task = ref.putFile(
      file,
      SettableMetadata(contentType: contentType),
    );
    final sub = task.snapshotEvents.listen((s) {
      if (s.totalBytes > 0) {
        onProgress?.call(s.bytesTransferred / s.totalBytes);
      }
    });
    try {
      await task;
    } finally {
      await sub.cancel();
    }
  }
}