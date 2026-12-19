import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/bimbingan_model.dart';
import '../../models/pesan_bimbingan_model.dart';
import '../../models/user_model.dart';
import '../../services/chat_service.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_utils.dart';
import '../../widgets/common.dart';

class ChatBimbinganScreen extends StatefulWidget {
  const ChatBimbinganScreen({
    super.key,
    required this.bimbingan,
    required this.user,
  });

  final Bimbingan bimbingan;
  final UserModel user;

  @override
  State<ChatBimbinganScreen> createState() => _ChatBimbinganScreenState();
}

class _ChatBimbinganScreenState extends State<ChatBimbinganScreen> {
  final _pesan = TextEditingController();
  late final Stream<List<PesanBimbingan>> _stream = FirestoreService.instance
      .pesanUntuk(widget.bimbingan.id);
  bool _mengirim = false;

  String get _namaLawan => widget.user.isDosen
      ? widget.bimbingan.mahasiswaNama
      : widget.bimbingan.dosenNama;

  @override
  void dispose() {
    _pesan.dispose();
    super.dispose();
  }

  Future<void> _kirimTeks() async {
    if (_mengirim || _pesan.text.trim().isEmpty) return;
    final text = _pesan.text.trim();
    setState(() => _mengirim = true);
    try {
      await ChatService.instance.kirimTeks(
        bimbinganId: widget.bimbingan.id,
        pengirim: widget.user,
        text: text,
      );
      if (mounted) _pesan.clear();
    } on ChatGagal catch (e) {
      if (mounted) showSnack(e.pesan, warna: warnaGagal);
    } finally {
      if (mounted) setState(() => _mengirim = false);
    }
  }

  Future<void> _kirimPdf() async {
    if (_mengirim || !mounted) return;
    setState(() => _mengirim = true);
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['pdf'],
      );
      if (file == null || !mounted) return;
      final fileSize = await file.length();
      if (!mounted) return;
      if (fileSize == null) {
        showSnack(
          'File tidak dapat dibaca. Pilih PDF lain.',
          warna: warnaGagal,
        );
        return;
      }
      if (fileSize > ChatService.batasLampiran) {
        showSnack('Ukuran maksimal lampiran adalah 10 MB.', warna: warnaGagal);
        return;
      }
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      await ChatService.instance.kirimPdf(
        bimbinganId: widget.bimbingan.id,
        pengirim: widget.user,
        bytes: bytes,
        fileName: file.name,
        text: _pesan.text,
      );
      if (mounted) _pesan.clear();
    } on ChatGagal catch (e) {
      if (mounted) showSnack(e.pesan, warna: warnaGagal);
    } on PlatformException catch (e) {
      if (mounted) {
        showSnack(
          'Pemilih file gagal dibuka (${e.code}). Coba lagi.',
          warna: warnaGagal,
        );
      }
    } finally {
      if (mounted) setState(() => _mengirim = false);
    }
  }

  Future<void> _bukaLampiran(PesanBimbingan pesan) async {
    try {
      final url = await ChatService.instance.urlLampiran(pesan.storagePath);
      final terbuka = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!terbuka && mounted) {
        showSnack(
          'PDF tidak dapat dibuka di perangkat ini.',
          warna: warnaGagal,
        );
      }
    } on ChatGagal catch (e) {
      if (mounted) showSnack(e.pesan, warna: warnaGagal);
    } on PlatformException catch (e) {
      if (mounted) {
        showSnack('PDF gagal dibuka (${e.code}).', warna: warnaGagal);
      }
    }
  }

  String _ukuran(int bytes) => bytes >= 1024 * 1024
      ? '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB'
      : '${(bytes / 1024).ceil()} KB';

  Widget _gelembung(PesanBimbingan pesan) {
    final milikSaya = pesan.senderId == widget.user.uid;
    final warna = milikSaya ? AppColors.mint : AppColors.surface;
    return Align(
      alignment: milikSaya ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.8,
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 5),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: warna,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(milikSaya ? 18 : 5),
              bottomRight: Radius.circular(milikSaya ? 5 : 18),
            ),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!milikSaya)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    pesan.senderNama,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              if (pesan.text.isNotEmpty)
                Text(
                  pesan.text,
                  style: const TextStyle(fontSize: 13, height: 1.4),
                ),
              if (pesan.memilikiLampiran) ...[
                if (pesan.text.isNotEmpty) const SizedBox(height: 8),
                Material(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(13),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(13),
                    onTap: () => _bukaLampiran(pesan),
                    child: Padding(
                      padding: const EdgeInsets.all(9),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 35,
                            height: 38,
                            decoration: BoxDecoration(
                              color: AppColors.coral,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.picture_as_pdf_rounded,
                              color: AppColors.danger,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 9),
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pesan.fileName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  _ukuran(pesan.fileSize),
                                  style: const TextStyle(
                                    color: AppColors.teksRedup,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.open_in_new_rounded,
                            size: 16,
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 5),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  formatWaktuLengkap(pesan.waktuDibuat),
                  style: const TextStyle(
                    color: AppColors.teksRedup,
                    fontSize: 9,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Row(
        children: [
          Avatar(inisial(_namaLawan), size: 36),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_namaLawan, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(
                  widget.bimbingan.topik,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.teksRedup,
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    body: Column(
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.lavender,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.event_available_outlined,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${formatTanggalSingkat(widget.bimbingan.tanggal)} · '
                  '${widget.bimbingan.rentangJam} WIB',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<List<PesanBimbingan>>(
            stream: _stream,
            builder: (context, snap) {
              if (snap.hasError) return const ErrorView();
              if (!snap.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: SkeletonList(count: 2),
                );
              }
              final messages = snap.data!;
              if (messages.isEmpty) {
                return const EmptyView(
                  'Belum ada pesan. Mulai percakapan tentang bimbingan ini.',
                );
              }
              return ListView.builder(
                reverse: true,
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                itemCount: messages.length,
                itemBuilder: (context, index) => _gelembung(messages[index]),
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: 'Lampirkan PDF',
                  onPressed: _mengirim ? null : _kirimPdf,
                  icon: const Icon(Icons.attach_file_rounded),
                  color: AppColors.primary,
                ),
                Expanded(
                  child: TextField(
                    controller: _pesan,
                    minLines: 1,
                    maxLines: 4,
                    maxLength: 2000,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'Tulis pesan...',
                      counterText: '',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: 'Kirim pesan',
                  onPressed: _mengirim || _pesan.text.trim().isEmpty
                      ? null
                      : _kirimTeks,
                  icon: _mengirim
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_rounded, size: 18),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
