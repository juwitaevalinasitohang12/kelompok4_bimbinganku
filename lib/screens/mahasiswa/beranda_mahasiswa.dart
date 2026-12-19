import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/bimbingan_model.dart';
import '../../models/user_model.dart';
import '../../screens/shared/detail_bimbingan_screen.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_utils.dart';
import '../../widgets/common.dart';
import '../../widgets/dashboard_header.dart';
import '../../widgets/status_badge.dart';
import 'ajukan_bimbingan_screen.dart';

class BerandaMahasiswa extends StatefulWidget {
  const BerandaMahasiswa({
    super.key,
    required this.user,
    required this.onKeBimbingan,
  });

  final UserModel user;
  final VoidCallback onKeBimbingan;

  @override
  State<BerandaMahasiswa> createState() => _BerandaMahasiswaState();
}

class _BerandaMahasiswaState extends State<BerandaMahasiswa> {
  late final Stream<List<Bimbingan>> _stream = FirestoreService.instance
      .bimbinganUntuk(widget.user);

  Future<void> _ajukan() async {
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AjukanBimbinganScreen(user: widget.user),
      ),
    );
    if (ok == true) widget.onKeBimbingan();
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              DashboardHeader(
                user: user,
                subtitle: 'Selangkah lebih dekat menuju kelulusan',
                actionTooltip: 'Lihat pengajuan',
                onAction: widget.onKeBimbingan,
              ),
              Expanded(
                child: StreamBuilder<List<Bimbingan>>(
                  stream: _stream,
                  builder: (context, snap) {
                    final loading = !snap.hasData && !snap.hasError;
                    final reduceMotion = MediaQuery.of(context)
                        .disableAnimations;
                    return AnimatedSwitcher(
                      duration: reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 200),
                      child: loading
                          ? const _BerandaSkeleton(key: ValueKey('loading'))
                          : snap.hasError
                          ? const _BerandaError(key: ValueKey('error'))
                          : _BerandaContent(
                              key: const ValueKey('content'),
                              user: user,
                              bimbingan: snap.data!,
                              onKeBimbingan: widget.onKeBimbingan,
                              onAjukan: _ajukan,
                            ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: _PrimaryCta(onPressed: _ajukan),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BerandaContent extends StatelessWidget {
  const _BerandaContent({
    super.key,
    required this.user,
    required this.bimbingan,
    required this.onKeBimbingan,
    required this.onAjukan,
  });

  final UserModel user;
  final List<Bimbingan> bimbingan;
  final VoidCallback onKeBimbingan;
  final VoidCallback onAjukan;

  @override
  Widget build(BuildContext context) {
    final hariIni = hanyaTanggal(DateTime.now());
    final berikut =
        bimbingan
            .where(
              (b) =>
                  b.status == StatusBimbingan.disetujui &&
                  !b.tanggal.isBefore(hariIni),
            )
            .toList()
          ..sort(Bimbingan.urutJadwal);
    final pengajuan = bimbingan.toList()..sort(Bimbingan.urutTerbaru);
    return ListView(
      key: const PageStorageKey('beranda-mahasiswa'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Bimbingan berikutnya',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
            OutlinedButton(
              onPressed: onAjukan,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 30),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                textStyle: const TextStyle(fontSize: 10),
                foregroundColor: AppColors.teks,
              ),
              child: const Text('Cari Jadwal'),
            ),
          ],
        ),
        if (berikut.isEmpty)
          const _JadwalBerikut()
        else
          _JadwalBerikut(bimbingan: berikut.first, user: user),
        const SizedBox(height: 5),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Pengajuan saya',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
            TextButton(
              onPressed: onKeBimbingan,
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 32),
                padding: const EdgeInsets.symmetric(horizontal: 3),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                foregroundColor: AppColors.primary,
                textStyle: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: const Text('Lihat semua ↗'),
            ),
          ],
        ),
        if (pengajuan.isEmpty)
          const _EmptyBimbingan(
            icon: Icons.assignment_outlined,
            judul: 'Belum ada pengajuan',
            text: 'Ajukan bimbingan untuk mulai berdiskusi dengan dosenmu.',
            warna: AppColors.biruMuda,
          )
        else
          ...pengajuan
              .take(2)
              .map((b) => _PengajuanCard(bimbingan: b, user: user)),
      ],
    );
  }
}

class _HomeSurface extends StatelessWidget {
  const _HomeSurface({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: AppColors.border),
      boxShadow: const [
        BoxShadow(
          color: Color(0x180D1B2A),
          blurRadius: 9,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Padding(padding: const EdgeInsets.all(11), child: child),
      ),
    ),
  );
}

class _JadwalBerikut extends StatelessWidget {
  const _JadwalBerikut({this.bimbingan, this.user});

  final Bimbingan? bimbingan;
  final UserModel? user;

  @override
  Widget build(BuildContext context) {
    final b = bimbingan;
    if (b == null) {
      return _HomeSurface(
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.mint,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(
                Icons.calendar_month_rounded,
                color: AppColors.mintGelap,
                size: 18,
              ),
            ),
            const SizedBox(width: 9),
            const Expanded(
              child: Text(
                'Belum ada jadwal bimbingan yang disetujui.',
                maxLines: 2,
                style: TextStyle(
                  color: AppColors.teksRedup,
                  fontSize: 10,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final currentUser = user;
    return _HomeSurface(
      onTap: currentUser == null
          ? null
          : () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    DetailBimbinganScreen(id: b.id, user: currentUser),
              ),
            ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.mint,
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(
              Icons.calendar_month_rounded,
              color: AppColors.mintGelap,
              size: 18,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  b.topik,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${formatTanggalSingkat(b.tanggal)} · ${b.rentangJam}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.teksRedup,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.teksRedup,
            size: 20,
          ),
        ],
      ),
    );
  }
}

class _PengajuanCard extends StatelessWidget {
  const _PengajuanCard({required this.bimbingan, required this.user});

  final Bimbingan bimbingan;
  final UserModel user;

  @override
  Widget build(BuildContext context) => _HomeSurface(
    onTap: () => Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DetailBimbinganScreen(id: bimbingan.id, user: user),
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                bimbingan.topik,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.teksRedup,
              size: 20,
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          bimbingan.dosenNama,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 10, color: AppColors.teksRedup),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            const Icon(
              Icons.calendar_month_outlined,
              color: AppColors.teksRedup,
              size: 13,
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                bimbingan.jadwalSingkat,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 9, color: AppColors.teksRedup),
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        StatusBadge(
          bimbingan.status,
          menungguKoneksi: bimbingan.menungguKoneksi,
        ),
      ],
    ),
  );
}

class _PrimaryCta extends StatelessWidget {
  const _PrimaryCta({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Container(
    height: 48,
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.primary, AppColors.primaryGelap],
      ),
      borderRadius: BorderRadius.circular(12),
      boxShadow: const [
        BoxShadow(
          color: Color(0x33073F75),
          blurRadius: 10,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_rounded, color: Colors.white, size: 20),
            SizedBox(width: 7),
            Text(
              'Ajukan bimbingan',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _EmptyBimbingan extends StatelessWidget {
  const _EmptyBimbingan({
    required this.icon,
    required this.judul,
    required this.text,
    required this.warna,
  });

  final IconData icon;
  final String judul;
  final String text;
  final Color warna;

  @override
  Widget build(BuildContext context) => AppCard(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
    child: Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: warna,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(icon, size: 20, color: AppColors.teks),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                judul,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                text,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.teksRedup,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _BerandaError extends StatelessWidget {
  const _BerandaError({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: ErrorView(text: 'Data beranda gagal dimuat. Periksa koneksi Anda.'),
  );
}

class _BerandaSkeleton extends StatefulWidget {
  const _BerandaSkeleton({super.key});

  @override
  State<_BerandaSkeleton> createState() => _BerandaSkeletonState();
}

class _BerandaSkeletonState extends State<_BerandaSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  bool? _reducedMotion;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reducedMotion = MediaQuery.of(context).disableAnimations;
    if (_reducedMotion == reducedMotion) return;
    _reducedMotion = reducedMotion;
    if (reducedMotion) {
      _pulse.stop();
    } else {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Widget _bar(double width, double height) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: AppColors.border,
      borderRadius: BorderRadius.circular(6),
    ),
  );

  Widget _card() => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(11),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _bar(145, 13),
        const SizedBox(height: 9),
        _bar(105, 10),
        const SizedBox(height: 9),
        _bar(double.infinity, 10),
        const SizedBox(height: 9),
        _bar(78, 16),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final content = ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      children: [
        _bar(146, 15),
        const SizedBox(height: 10),
        _card(),
        const SizedBox(height: 8),
        _bar(108, 15),
        const SizedBox(height: 10),
        _card(),
      ],
    );
    if (MediaQuery.of(context).disableAnimations) return content;
    return FadeTransition(
      opacity: Tween<double>(begin: 0.76, end: 1).animate(_pulse),
      child: content,
    );
  }
}
