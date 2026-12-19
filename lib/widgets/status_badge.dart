import 'package:flutter/material.dart';

import '../models/bimbingan_model.dart';
import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key, this.menungguKoneksi = false});
  final StatusBimbingan status;
  final bool menungguKoneksi;

  @override
  Widget build(BuildContext context) {
    final s = menungguKoneksi ? styleOffline : styleStatus(status);
    final label = menungguKoneksi ? 'Menunggu koneksi' : status.label;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: s.bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: s.fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: s.fg,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
