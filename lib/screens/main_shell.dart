import 'package:flutter/material.dart';

import '../models/user_model.dart';
import 'dosen/beranda_dosen.dart';
import 'dosen/jadwal_dosen_screen.dart';
import 'dosen/ketersediaan_screen.dart';
import 'mahasiswa/beranda_mahasiswa.dart';
import 'mahasiswa/daftar_bimbingan_screen.dart';
import 'shared/profil_screen.dart';

/// Bottom navigation: mahasiswa 3 tab, dosen 4 tab.
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.user});
  final UserModel user;
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final u = widget.user;
    final pages = u.isDosen
        ? <Widget>[
            BerandaDosen(user: u, onKeJadwal: () => setState(() => _index = 1)),
            JadwalDosenScreen(user: u),
            KetersediaanScreen(user: u),
            ProfilScreen(user: u),
          ]
        : <Widget>[
            BerandaMahasiswa(
              user: u,
              onKeBimbingan: () => setState(() => _index = 1),
            ),
            DaftarBimbinganScreen(user: u),
            ProfilScreen(user: u),
          ];
    final dests = u.isDosen
        ? const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_today_outlined),
              selectedIcon: Icon(Icons.calendar_today),
              label: 'Jadwal',
            ),
            NavigationDestination(
              icon: Icon(Icons.event_available_outlined),
              selectedIcon: Icon(Icons.event_available),
              label: 'Ketersediaan',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profil',
            ),
          ]
        : const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_today_outlined),
              selectedIcon: Icon(Icons.calendar_today),
              label: 'Bimbingan',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profil',
            ),
          ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: dests,
      ),
    );
  }
}
