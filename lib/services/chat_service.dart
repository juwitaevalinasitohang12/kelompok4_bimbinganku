import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';
import 'firestore_service.dart';

class ChatGagal implements Exception {
  const ChatGagal(this.pesan);
  final String pesan;

  @override
  String toString() => pesan;
}

class ChatService {
  ChatService._();
  static final ChatService instance = ChatService._();

  final _firestore = FirestoreService.instance;

  Future<void> kirimTeks({
    required String bimbinganId,
    required UserModel pengirim,
    required String text,
  }) async {
    final isi = text.trim();
    if (isi.isEmpty) throw const ChatGagal('Pesan tidak boleh kosong.');
    try {
      await _firestore.kirimPesan(
        bimbinganId: bimbinganId,
        senderId: pengirim.uid,
        senderNama: pengirim.nama,
        text: isi,
      );
    } on FirebaseException catch (e) {
      throw ChatGagal(_pesanFirebase(e));
    }
  }

  String _pesanFirebase(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return 'Akses Firestore ditolak. Pastikan Anda peserta bimbingan dan '
            'aturan Firestore sudah dipublikasikan.';
      case 'unavailable':
        return 'Firestore tidak dapat dijangkau. Periksa koneksi internet.';
      default:
        return 'Pesan gagal disimpan ke Firestore (${e.code}).';
    }
  }
}
