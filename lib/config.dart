import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';

const pakaiStorageEmulator = true;

/// Ganti dengan IPv4 laptop kamu dari perintah ipconfig (HP & laptop wajib 1 Wi-Fi)
const hostEmulator = '172.16.104.180';

FirebaseStorage storageInstance() {
  if (!pakaiStorageEmulator) return FirebaseStorage.instance;
  final projectId = Firebase.app().options.projectId;
  return FirebaseStorage.instanceFor(
    bucket: '$projectId.firebasestorage.app',
  );
}

Future<void> siapkanStorage() async {
  if (pakaiStorageEmulator) {
    await storageInstance().useStorageEmulator(hostEmulator, 9199);
  }
}