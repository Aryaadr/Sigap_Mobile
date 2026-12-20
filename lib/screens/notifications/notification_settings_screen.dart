
import 'package:flutter/material.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  static const Color primary = Color(0xFF2563EB);
  static const Color background = Color(0xFFF3F4F6);

  bool allNotifications = true;
  bool newReport = true;
  bool reportProcessed = true;
  bool reportCompleted = true;
  bool reportRejected = true;
  bool systemUpdates = false;

  Widget buildSettingItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    Color color = primary,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8EDF5)),
      ),
      child: SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 7,
        ),
        secondary: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 21),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E293B),
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF94A3B8),
            ),
          ),
        ),
        value: value,
        activeThumbColor: primary,
        onChanged: onChanged,
      ),
    );
  }

  void updateAllNotifications(bool value) {
    setState(() {
      allNotifications = value;
      newReport = value;
      reportProcessed = value;
      reportCompleted = value;
      reportRejected = value;
      systemUpdates = value;
    });
  }

  void updateIndividualSetting({
    required bool value,
    required ValueChanged<bool> update,
  }) {
    setState(() {
      update(value);

      allNotifications = newReport &&
          reportProcessed &&
          reportCompleted &&
          reportRejected &&
          systemUpdates;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: const Color(0xFF172554),
        title: const Text(
          'Pengaturan Notifikasi',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE8EDF5)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.notifications_active_outlined,
                      color: primary,
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Atur Pemberitahuan',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF172554),
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Pilih pemberitahuan yang ingin Anda terima dari SIGAP.',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 23),
            const Padding(
              padding: EdgeInsets.only(left: 3, bottom: 11),
              child: Text(
                'Notifikasi Utama',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
            ),
            buildSettingItem(
              icon: Icons.notifications_outlined,
              title: 'Semua Notifikasi',
              subtitle: 'Aktifkan atau nonaktifkan semua pemberitahuan.',
              value: allNotifications,
              onChanged: updateAllNotifications,
            ),
            const SizedBox(height: 13),
            const Padding(
              padding: EdgeInsets.only(left: 3, bottom: 11),
              child: Text(
                'Jenis Pemberitahuan',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
            ),
            buildSettingItem(
              icon: Icons.assignment_add,
              title: 'Laporan Baru',
              subtitle: 'Pemberitahuan ketika laporan baru diterima.',
              value: newReport,
              onChanged: (value) {
                updateIndividualSetting(
                  value: value,
                  update: (v) => newReport = v,
                );
              },
              color: Colors.blue,
            ),
            buildSettingItem(
              icon: Icons.sync,
              title: 'Laporan Diproses',
              subtitle: 'Pemberitahuan ketika laporan mulai ditangani.',
              value: reportProcessed,
              onChanged: (value) {
                updateIndividualSetting(
                  value: value,
                  update: (v) => reportProcessed = v,
                );
              },
              color: Colors.orange,
            ),
            buildSettingItem(
              icon: Icons.check_circle_outline,
              title: 'Laporan Selesai',
              subtitle: 'Pemberitahuan ketika laporan telah diselesaikan.',
              value: reportCompleted,
              onChanged: (value) {
                updateIndividualSetting(
                  value: value,
                  update: (v) => reportCompleted = v,
                );
              },
              color: Colors.green,
            ),
            buildSettingItem(
              icon: Icons.cancel_outlined,
              title: 'Laporan Ditolak',
              subtitle: 'Pemberitahuan ketika laporan tidak diterima.',
              value: reportRejected,
              onChanged: (value) {
                updateIndividualSetting(
                  value: value,
                  update: (v) => reportRejected = v,
                );
              },
              color: Colors.red,
            ),
            buildSettingItem(
              icon: Icons.info_outline,
              title: 'Informasi Sistem',
              subtitle: 'Pemberitahuan mengenai pembaruan aplikasi.',
              value: systemUpdates,
              onChanged: (value) {
                updateIndividualSetting(
                  value: value,
                  update: (v) => systemUpdates = v,
                );
              },
              color: Colors.purple,
            ),
            const SizedBox(height: 12),
            const Center(
              child: Text(
                'Pengaturan ini berlaku untuk perangkat saat ini.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  color: Color(0xFF94A3B8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
