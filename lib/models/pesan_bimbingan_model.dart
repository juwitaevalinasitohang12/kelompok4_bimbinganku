import 'package:cloud_firestore/cloud_firestore.dart';

class PesanBimbingan {
  const PesanBimbingan({
    required this.id,
    required this.senderId,
    required this.senderNama,
    required this.text,
    required this.storagePath,
    required this.fileName,
    required this.fileSize,
    required this.waktuDibuat,
    this.menungguKoneksi = false,
  });

  final String id;
  final String senderId;
  final String senderNama;
  final String text;
  final String storagePath;
  final String fileName;
  final int fileSize;
  final DateTime waktuDibuat;
  final bool menungguKoneksi;

  bool get memilikiLampiran => storagePath.isNotEmpty;

  factory PesanBimbingan.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final waktu = data['waktuDibuat'];
    return PesanBimbingan(
      id: doc.id,
      senderId: data['senderId'] ?? '',
      senderNama: data['senderNama'] ?? '',
      text: data['text'] ?? '',
      storagePath: data['storagePath'] ?? '',
      fileName: data['fileName'] ?? '',
      fileSize: data['fileSize'] ?? 0,
      waktuDibuat: waktu is Timestamp ? waktu.toDate() : DateTime.now(),
      menungguKoneksi: doc.metadata.hasPendingWrites,
    );
  }
}
