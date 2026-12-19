import 'package:flutter/material.dart';

import '../models/bimbingan_model.dart';
import '../models/user_model.dart';
import '../screens/shared/detail_bimbingan_screen.dart';
import '../theme/app_theme.dart';
import '../utils/app_utils.dart';
import 'common.dart';
import 'status_badge.dart';

class BimbinganCard extends StatelessWidget {
  const BimbinganCard({
    super.key,
    required this.b,
    required this.user,
    this.sorot = false,
    this.aksi,
  });
  final Bimbingan b;
  final UserModel user;
  final bool sorot; // latar biru muda (bimbingan berikutnya)
  final Widget? aksi; // mis. tombol Tolak / Setujui

  @override
  Widget build(BuildContext context) {
    final nama = user.isDosen ? b.mahasiswaNama : b.dosenNama;
    final sub = user.isDosen
        ? '${b.mahasiswaNim} · ${b.mahasiswaProdi}'
        : 'Dosen pembimbing';
    return AppCard(
      color: sorot ? AppColors.mint : AppColors.surface,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => DetailBimbinganScreen(id: b.id, user: user),
        ),
      ),
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Avatar(inisial(nama), size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      b.topik,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$nama · $sub',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.teksRedup,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.teksRedup,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xE6FFFFFF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.calendar_month_rounded,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      b.jadwalSingkat,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge(b.status, menungguKoneksi: b.menungguKoneksi),
            ],
          ),
          if (aksi != null) ...[const SizedBox(height: 10), aksi!],
        ],
      ),
    );
  }
}
