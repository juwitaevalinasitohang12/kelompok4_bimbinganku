import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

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

  static const batasLampiran = 10 * 1024 * 1024;
  final _storage = FirebaseStorage.instance;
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

  Future<void> kirimPdf({
    required String bimbinganId,
    required UserModel pengirim,
    required Uint8List bytes,
    required String fileName,
    String text = '',
  }) async {
    if (!fileName.toLowerCase().endsWith('.pdf')) {
      throw const ChatGagal('Lampiran hanya menerima file PDF.');
    }
    if (bytes.isEmpty) throw const ChatGagal('File PDF kosong.');
    if (bytes.lengthInBytes > batasLampiran) {
      throw const ChatGagal('Ukuran maksimal lampiran adalah 10 MB.');
    }

    final id = _firestore.idPesanBaru(bimbinganId);
    final file = _storage.ref('bimbingan/$bimbinganId/$id.pdf');
    try {
      await file.putData(
        bytes,
        SettableMetadata(
          contentType: 'application/pdf',
          customMetadata: {'pengirimId': pengirim.uid},
        ),
      );
    } on FirebaseException catch (e) {
      throw ChatGagal(_pesanFirebase(e));
    }

    try {
      await _firestore.kirimPesan(
        bimbinganId: bimbinganId,
        messageId: id,
        senderId: pengirim.uid,
        senderNama: pengirim.nama,
        text: text,
        storagePath: file.fullPath,
        fileName: fileName,
        fileSize: bytes.lengthInBytes,
      );
    } on FirebaseException catch (e) {
      try {
        await file.delete();
      } on FirebaseException catch (hapusError) {
        throw ChatGagal(
          'Pesan gagal disimpan (${e.code}) dan file sementara gagal '
          'dibersihkan (${hapusError.code}).',
        );
      }
      throw ChatGagal(_pesanFirebase(e));
    }
  }

  Future<String> urlLampiran(String storagePath) async {
    try {
      return await _storage.ref(storagePath).getDownloadURL();
    } on FirebaseException catch (e) {
      throw ChatGagal(_pesanFirebase(e));
    }
  }

  String _pesanFirebase(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
      case 'storage/unauthorized':
        return 'Akses Firebase ditolak. Pastikan Anda peserta bimbingan dan '
            'aturan Firestore/Storage sudah dipublikasikan.';
      case 'unavailable':
      case 'storage/retry-limit-exceeded':
        return 'Firebase tidak dapat dijangkau. Periksa koneksi internet.';
      case 'storage/bucket-not-found':
        return 'Firebase Storage belum aktif untuk proyek aplikasi ini.';
      case 'storage/unknown':
        return 'File gagal diproses Firebase Storage. Coba lagi.';
      default:
        return 'Pesan atau file gagal diproses Firebase (${e.code}).';
    }
  }
}
