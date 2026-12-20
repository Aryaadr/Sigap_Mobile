
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../widgets/glass_container.dart';

import '../student/create_report_screen.dart';
import '../student/my_reports_screen.dart';
import '../staff/process_reports_screen.dart';
import '../staff/history_reports_screen.dart';
import '../admin/manage_reports_screen.dart';
import '../admin/users_screen.dart';
import '../profile/profile_screen.dart';
import '../notifications/notifications_screen.dart';

class DashboardScreen extends StatefulWidget {
  final String role;

  const DashboardScreen({
    super.key,
    required this.role,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int selectedIndex = 0;

  String get roleName {
    switch (widget.role) {
      case 'MAHASISWA':
        return 'Mahasiswa';
      case 'PETUGAS':
        return 'Petugas';
      case 'ADMIN':
        return 'Administrator';
      default:
        return 'Pengguna';
    }
  }

  List<String> get menuItems {
    switch (widget.role) {
      case 'MAHASISWA':
        return ['Dashboard', 'Buat Laporan', 'Laporan Saya', 'Profil'];
      case 'PETUGAS':
        return ['Dashboard', 'Proses Laporan', 'Riwayat', 'Profil'];
      case 'ADMIN':
        return ['Dashboard', 'Kelola Laporan', 'Pengguna', 'Profil'];
      default:
        return ['Dashboard', 'Profil'];
    }
  }

  List<IconData> get menuIcons {
    switch (widget.role) {
      case 'MAHASISWA':
        return [
          Icons.dashboard_outlined,
          Icons.add_box_outlined,
          Icons.assignment_outlined,
          Icons.person_outline,
        ];
      case 'PETUGAS':
        return [
          Icons.dashboard_outlined,
          Icons.build_outlined,
          Icons.history,
          Icons.person_outline,
        ];
      case 'ADMIN':
        return [
          Icons.dashboard_outlined,
          Icons.assignment_outlined,
          Icons.people_outline,
          Icons.person_outline,
        ];
      default:
        return [
          Icons.dashboard_outlined,
          Icons.person_outline,
        ];
    }
  }

  List<Map<String, dynamic>> get statistics {
    switch (widget.role) {
      case 'MAHASISWA':
        return [
          {
            'title': 'Total Laporan',
            'value': '3',
            'icon': Icons.assignment_outlined,
            'color': AppTheme.primary,
          },
          {
            'title': 'Menunggu',
            'value': '1',
            'icon': Icons.hourglass_empty,
            'color': Colors.orange,
          },
          {
            'title': 'Diproses',
            'value': '1',
            'icon': Icons.build_outlined,
            'color': Colors.blue,
          },
          {
            'title': 'Selesai',
            'value': '1',
            'icon': Icons.check_circle_outline,
            'color': Colors.green,
          },
        ];

      case 'PETUGAS':
        return [
          {
            'title': 'Tugas Saya',
            'value': '12',
            'icon': Icons.assignment_outlined,
            'color': AppTheme.primary,
          },
          {
            'title': 'Menunggu',
            'value': '4',
            'icon': Icons.hourglass_empty,
            'color': Colors.orange,
          },
          {
            'title': 'Diproses',
            'value': '5',
            'icon': Icons.build_outlined,
            'color': Colors.blue,
          },
          {
            'title': 'Selesai',
            'value': '3',
            'icon': Icons.check_circle_outline,
            'color': Colors.green,
          },
        ];

      default:
        return [
          {
            'title': 'Total Laporan',
            'value': '24',
            'icon': Icons.assignment_outlined,
            'color': AppTheme.primary,
          },
          {
            'title': 'Menunggu',
            'value': '8',
            'icon': Icons.hourglass_empty,
            'color': Colors.orange,
          },
          {
            'title': 'Diproses',
            'value': '10',
            'icon': Icons.build_outlined,
            'color': Colors.blue,
          },
          {
            'title': 'Selesai',
            'value': '6',
            'icon': Icons.check_circle_outline,
            'color': Colors.green,
          },
        ];
    }
  }

  String get welcomeTitle {
    switch (widget.role) {
      case 'PETUGAS':
        return 'Siap Menangani Laporan?';
      case 'ADMIN':
        return 'Kelola SIGAP dengan Mudah';
      default:
        return 'Ada Fasilitas Kampus yang Rusak?';
    }
  }

  String get welcomeDescription {
    switch (widget.role) {
      case 'PETUGAS':
        return 'Pantau tugas dan selesaikan pengaduan fasilitas kampus.';
      case 'ADMIN':
        return 'Pantau seluruh laporan dan aktivitas pengguna SIGAP.';
      default:
        return 'Laporkan permasalahan fasilitas kampus melalui SIGAP.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,

      // HEADER LIQUID GLASS
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'assets/images/logo.png',
              width: 34,
              height: 34,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 9),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'SIGAP',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                    letterSpacing: 1.2,
                    color: AppTheme.textMain,
                  ),
                ),
                Text(
                  'Sistem Informasi Pengaduan',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 9,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: 18,
              sigmaY: 18,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.72),
                border: const Border(
                  bottom: BorderSide(
                    color: Color(0x80FFFFFF),
                  ),
                ),
              ),
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: GlassContainer(
              padding: EdgeInsets.zero,
              borderRadius: 14,
              blur: 12,
              width: 42,
              height: 42,
              child: IconButton(
                tooltip: 'Notifikasi',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => NotificationsScreen(
                        role: widget.role,
                      ),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: AppTheme.primary,
                  size: 23,
                ),
              ),
            ),
          ),
        ],
      ),

      body: _buildContent(),

      // BOTTOM NAVIGATION LIQUID GLASS
      bottomNavigationBar: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 22,
            sigmaY: 22,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.76),
              border: const Border(
                top: BorderSide(
                  color: Color(0xCCFFFFFF),
                  width: 1,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.blueGrey.withValues(alpha: 0.07),
                  blurRadius: 20,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: BottomNavigationBar(
              currentIndex: selectedIndex,
              onTap: (index) {
                setState(() {
                  selectedIndex = index;
                });
              },
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.transparent,
              elevation: 0,
              selectedItemColor: AppTheme.primary,
              unselectedItemColor: AppTheme.textMuted,
              selectedFontSize: 11,
              unselectedFontSize: 10,
              showUnselectedLabels: true,
              items: List.generate(
                menuItems.length,
                (index) => BottomNavigationBarItem(
                  icon: Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Icon(menuIcons[index]),
                  ),
                  activeIcon: Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Icon(
                      menuIcons[index],
                      size: 25,
                    ),
                  ),
                  label: menuItems[index],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (widget.role == 'MAHASISWA' && selectedIndex == 1) {
      return const CreateReportScreen();
    }

    if (widget.role == 'MAHASISWA' && selectedIndex == 2) {
      return const MyReportsScreen();
    }

    if (widget.role == 'PETUGAS' && selectedIndex == 1) {
      return const ProcessReportsScreen();
    }

    if (widget.role == 'PETUGAS' && selectedIndex == 2) {
      return const HistoryReportsScreen();
    }

    if (widget.role == 'ADMIN' && selectedIndex == 1) {
      return const ManageReportsScreen();
    }

    if (widget.role == 'ADMIN' && selectedIndex == 2) {
      return const UsersScreen();
    }

    if (selectedIndex == 3) {
      return ProfileScreen(role: widget.role);
    }

    if (selectedIndex != 0) {
      return _buildComingSoon(menuItems[selectedIndex]);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Selamat Datang, $roleName!',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppTheme.textMain,
            ),
          ),

          const SizedBox(height: 7),

          const Text(
            'Sistem Informasi Pengaduan Fasilitas Kampus',
            style: TextStyle(
              fontSize: 13,
              color: AppTheme.textMuted,
            ),
          ),

          const SizedBox(height: 24),

          _buildWelcomeCard(),

          const SizedBox(height: 27),

          const Text(
            'Ringkasan Laporan',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppTheme.textMain,
            ),
          ),

          const SizedBox(height: 15),

          GridView.builder(
            itemCount: statistics.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 13,
              mainAxisSpacing: 13,
              childAspectRatio: 1.35,
            ),
            itemBuilder: (context, index) {
              final item = statistics[index];

              return _buildStatCard(
                item['title'],
                item['value'],
                item['icon'],
                item['color'],
              );
            },
          ),

          const SizedBox(height: 27),

          Text(
            widget.role == 'MAHASISWA'
                ? 'Laporan Terbaru'
                : widget.role == 'PETUGAS'
                    ? 'Tugas Terbaru'
                    : 'Aktivitas Terbaru',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppTheme.textMain,
            ),
          ),

          const SizedBox(height: 15),

          _buildReportItem(
            'Kerusakan AC Ruang Kelas',
            'Gedung A - Ruang 201',
            'MENUNGGU',
            Colors.orange,
          ),

          _buildReportItem(
            'Lampu Ruang Kelas Mati',
            'Gedung B - Ruang 102',
            'DIPROSES',
            Colors.blue,
          ),

          _buildReportItem(
            'Kerusakan Meja',
            'Gedung C - Ruang 301',
            'SELESAI',
            Colors.green,
          ),
        ],
      ),
    );
  }

  // WELCOME GLASS CARD
  Widget _buildWelcomeCard() {
    return GlassContainer(
      padding: const EdgeInsets.all(1),
      borderRadius: 23,
      blur: 18,
      color: const Color(0x80FFFFFF),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(21),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF3B82F6),
              Color(0xFF1E40AF),
              Color(0xFF1D4ED8),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withValues(alpha: 0.20),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -15,
              top: -25,
              child: Container(
                width: 125,
                height: 125,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                    ),
                  ),
                  child: const Icon(
                    Icons.campaign_outlined,
                    color: Colors.white,
                    size: 27,
                  ),
                ),

                const SizedBox(height: 17),

                Text(
                  welcomeTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  welcomeDescription,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 12,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  
// STATISTIC GLASS CARD
Widget _buildStatCard(
  String title,
  String value,
  IconData icon,
  Color color,
) {
  return GlassContainer(
    padding: const EdgeInsets.all(12),
    borderRadius: 19,
    blur: 14,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            color: color,
            size: 21,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
            color: AppTheme.textMain,
          ),
        ),
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 10,
            color: AppTheme.textMuted,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}


  // REPORT GLASS CARD
  Widget _buildReportItem(
    String title,
    String location,
    String status,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassContainer(
        padding: const EdgeInsets.all(15),
        borderRadius: 17,
        blur: 12,
        child: Row(
          children: [
            Container(
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.description_outlined,
                color: AppTheme.primary,
                size: 23,
              ),
            ),

            const SizedBox(width: 13),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      color: AppTheme.textMain,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    location,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 9,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.11),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: color.withValues(alpha: 0.15),
                ),
              ),
              child: Text(
                status,
                style: TextStyle(
                  color: color,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComingSoon(String page) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: GlassContainer(
          padding: const EdgeInsets.all(28),
          borderRadius: 22,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.construction_outlined,
                size: 60,
                color: AppTheme.primary,
              ),

              const SizedBox(height: 16),

              Text(
                page,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textMain,
                ),
              ),

              const SizedBox(height: 9),

              const Text(
                'Halaman sedang dalam tahap pengembangan.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
