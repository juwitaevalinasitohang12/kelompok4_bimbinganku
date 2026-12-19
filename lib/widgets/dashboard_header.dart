import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../theme/app_theme.dart';
import '../utils/app_utils.dart';
import 'common.dart';

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    super.key,
    required this.user,
    required this.subtitle,
    required this.actionTooltip,
    required this.onAction,
  });

  final UserModel user;
  final String subtitle;
  final String actionTooltip;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.headerMint, AppColors.headerMintGelap],
      ),
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'BimbinganKu',
                style: TextStyle(
                  color: AppColors.headerTeks,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Material(
              color: Colors.white,
              shape: const CircleBorder(),
              child: IconButton(
                tooltip: actionTooltip,
                onPressed: onAction,
                visualDensity: VisualDensity.standard,
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  size: 19,
                  color: AppColors.teks,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Avatar(inisial(user.nama), size: 40),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          formatTanggal(DateTime.now()),
          style: const TextStyle(
            color: AppColors.headerTeksRedup,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'Halo, ${namaPendek(user.nama)} 👋',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.headerTeks,
            fontSize: 24,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.35,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            color: AppColors.headerTeksRedup,
            fontSize: 13,
          ),
        ),
      ],
    ),
  );
}
