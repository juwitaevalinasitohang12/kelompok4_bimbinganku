import 'package:flutter/material.dart';

import '../models/bimbingan_model.dart';
import '../models/user_model.dart';
import '../theme/app_theme.dart';
import 'bimbingan_card.dart';
import 'common.dart';

class TabSpec {
  final String label;
  final bool Function(Bimbingan) filter;
  final String kosong;
  const TabSpec(this.label, this.filter, this.kosong);
}

/// Daftar bimbingan dengan tab (dipakai "Bimbingan saya" & "Pengajuan masuk").
/// Satu stream untuk semua tab; data terakhir tetap tampil saat sinyal lemah.
class BimbinganTabs extends StatelessWidget {
  const BimbinganTabs({
    super.key,
    required this.stream,
    required this.user,
    required this.tabs,
    this.ringkasan,
  });
  final Stream<List<Bimbingan>> stream;
  final UserModel user;
  final List<TabSpec> tabs;
  final String Function(List<Bimbingan>)? ringkasan;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: tabs.length,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            child: TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              dividerColor: Colors.transparent,
              indicatorSize: TabBarIndicatorSize.tab,
              indicatorPadding: const EdgeInsets.symmetric(horizontal: 2),
              indicator: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(14),
              ),
              labelColor: Colors.white,
              unselectedLabelColor: AppColors.teksRedup,
              labelStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              tabs: tabs.map((t) => Tab(text: t.label)).toList(),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Bimbingan>>(
              stream: stream,
              builder: (context, snap) {
                if (!snap.hasData) {
                  if (snap.hasError) return const ErrorView();
                  return const SingleChildScrollView(
                    padding: EdgeInsets.all(16),
                    child: SkeletonList(),
                  );
                }
                final all = snap.data!;
                return Column(
                  children: [
                    if (ringkasan != null)
                      Container(
                        margin: const EdgeInsets.fromLTRB(16, 2, 16, 0),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.mint,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.auto_awesome_outlined,
                              size: 16,
                              color: AppColors.mintGelap,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                ringkasan!(all),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.teks,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Expanded(
                      child: TabBarView(
                        children: tabs.map((t) {
                          final list = all.where(t.filter).toList()
                            ..sort(Bimbingan.urutTerbaru);
                          if (list.isEmpty) return EmptyView(t.kosong);
                          return ListView(
                            padding: const EdgeInsets.all(16),
                            children: list
                                .map((b) => BimbinganCard(b: b, user: user))
                                .toList(),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
