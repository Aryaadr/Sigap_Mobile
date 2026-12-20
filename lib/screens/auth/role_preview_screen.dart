
import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../dashboard/dashboard_screen.dart';

class RolePreviewScreen extends StatelessWidget {
  const RolePreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final roles = [
      {
        'name': 'Mahasiswa',
        'role': 'MAHASISWA',
        'icon': Icons.school_outlined,
      },
      {
        'name': 'Petugas',
        'role': 'PETUGAS',
        'icon': Icons.engineering_outlined,
      },
      {
        'name': 'Administrator',
        'role': 'ADMIN',
        'icon': Icons.admin_panel_settings_outlined,
      },
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Pilih Peran SIGAP')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Uji Dashboard',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppTheme.textMain,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Pilih peran untuk melihat tampilan dashboard masing-masing.',
              style: TextStyle(color: AppTheme.textMuted),
            ),
            const SizedBox(height: 24),
            ...roles.map((item) {
              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: Icon(
                    item['icon'] as IconData,
                    color: AppTheme.primary,
                    size: 30,
                  ),
                  title: Text(item['name'] as String),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DashboardScreen(
                          role: item['role'] as String,
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
