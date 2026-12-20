
import 'package:flutter/material.dart';

class NotificationsScreen extends StatefulWidget {
  final String role;

  const NotificationsScreen({
    super.key,
    required this.role,
  });

  @override
  State<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color backgroundColor = Color(0xFFF5F7FB);
  static const Color textColor = Color(0xFF172B4D);
  static const Color secondaryText = Color(0xFF8492A6);

  String selectedFilter = 'SEMUA';

  final List<Map<String, dynamic>> notifications = [
    {
      'title': 'Laporan berhasil dikirim',
      'message':
          'Laporan pengaduan Anda berhasil dikirim dan sedang menunggu proses verifikasi.',
      'time': 'Baru saja',
      'type': 'success',
      'read': false,
    },
    {
      'title': 'Laporan sedang diproses',
      'message':
          'Petugas sedang menindaklanjuti laporan yang telah Anda kirim.',
      'time': '1 jam yang lalu',
      'type': 'process',
      'read': false,
    },
    {
      'title': 'Status laporan diperbarui',
      'message':
          'Status laporan Anda telah diperbarui. Silakan periksa detail laporan.',
      'time': 'Kemarin',
      'type': 'info',
      'read': true,
    },
    {
      'title': 'Laporan selesai',
      'message':
          'Laporan Anda telah selesai ditangani oleh petugas.',
      'time': '2 hari yang lalu',
      'type': 'success',
      'read': true,
    },
    {
      'title': 'Selamat datang di SIGAP',
      'message':
          'Terima kasih telah menggunakan aplikasi SIGAP untuk menyampaikan pengaduan.',
      'time': '3 hari yang lalu',
      'type': 'info',
      'read': true,
    },
  ];

  int get unreadCount =>
      notifications.where((item) => item['read'] == false).length;

  List<Map<String, dynamic>> get filteredNotifications {
    if (selectedFilter == 'BELUM DIBACA') {
      return notifications.where((item) => item['read'] == false).toList();
    }

    if (selectedFilter == 'SUDAH DIBACA') {
      return notifications.where((item) => item['read'] == true).toList();
    }

    return notifications;
  }

  IconData getNotificationIcon(String type) {
    switch (type) {
      case 'success':
        return Icons.check_circle_outline_rounded;
      case 'process':
        return Icons.sync_rounded;
      default:
        return Icons.notifications_active_outlined;
    }
  }

  Color getNotificationColor(String type) {
    switch (type) {
      case 'success':
        return const Color(0xFF16A36A);
      case 'process':
        return const Color(0xFFF59E0B);
      default:
        return primaryBlue;
    }
  }

  void markAllAsRead() {
    setState(() {
      for (final notification in notifications) {
        notification['read'] = true;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Semua notifikasi telah ditandai dibaca.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void openNotification(int index) {
    final notification = filteredNotifications[index];

    setState(() {
      notification['read'] = true;
    });

    showDialog(
      context: context,
      builder: (dialogContext) {
        final type = notification['type'] as String;
        final color = getNotificationColor(type);

        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(
                getNotificationIcon(type),
                color: color,
                size: 25,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  notification['title'],
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            notification['message'],
            style: const TextStyle(
              fontSize: 14,
              height: 1.6,
              color: Color(0xFF64748B),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Tutup',
                style: TextStyle(
                  color: primaryBlue,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Notifikasi',
          style: TextStyle(
            color: textColor,
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),
        iconTheme: const IconThemeData(color: textColor),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                children: [
                  // Ringkasan notifikasi
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: const Color(0xFFE9EEF5),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF1FF),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Icon(
                            Icons.notifications_active_outlined,
                            color: primaryBlue,
                            size: 27,
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Notifikasi Anda',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: textColor,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                unreadCount == 0
                                    ? 'Semua notifikasi sudah dibaca'
                                    : '$unreadCount notifikasi belum dibaca',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF1FF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '$unreadCount',
                            style: const TextStyle(
                              color: primaryBlue,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 27),

                  // Judul dan aksi
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Aktivitas Terbaru',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (unreadCount > 0)
                        TextButton(
                          onPressed: markAllAsRead,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                            ),
                          ),
                          child: const Text(
                            'Tandai dibaca',
                            style: TextStyle(
                              color: primaryBlue,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 13),

                  // Filter
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilter('SEMUA'),
                        const SizedBox(width: 9),
                        _buildFilter('BELUM DIBACA'),
                        const SizedBox(width: 9),
                        _buildFilter('SUDAH DIBACA'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Daftar notifikasi
                  if (filteredNotifications.isEmpty)
                    _buildEmptyState()
                  else
                    ...filteredNotifications.asMap().entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildNotificationCard(
                          entry.value,
                          entry.key,
                        ),
                      );
                    }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilter(String label) {
    final isSelected = selectedFilter == label;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: () {
          setState(() {
            selectedFilter = label;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: isSelected ? primaryBlue : Colors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: isSelected
                  ? primaryBlue
                  : const Color(0xFFE2E8F0),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : const Color(0xFF64748B),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationCard(
    Map<String, dynamic> notification,
    int index,
  ) {
    final type = notification['type'] as String;
    final isRead = notification['read'] as bool;
    final color = getNotificationColor(type);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => openNotification(index),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isRead
                  ? const Color(0xFFE9EEF5)
                  : const Color(0xFFD7E5FF),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  getNotificationIcon(type),
                  color: color,
                  size: 22,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            notification['title'],
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.35,
                              fontWeight: isRead
                                  ? FontWeight.w600
                                  : FontWeight.w700,
                              color: textColor,
                            ),
                          ),
                        ),
                        if (!isRead) ...[
                          const SizedBox(width: 8),
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(top: 5),
                            decoration: const BoxDecoration(
                              color: primaryBlue,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      notification['message'],
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: secondaryText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time_rounded,
                          size: 13,
                          color: secondaryText,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          notification['time'],
                          style: const TextStyle(
                            fontSize: 10,
                            color: secondaryText,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'Lihat detail',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: primaryBlue,
                          ),
                        ),
                        const SizedBox(width: 3),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: primaryBlue,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 25,
        vertical: 45,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE9EEF5),
        ),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.notifications_off_outlined,
            size: 48,
            color: Color(0xFFB7C2D0),
          ),
          SizedBox(height: 15),
          Text(
            'Tidak ada notifikasi',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
          SizedBox(height: 7),
          Text(
            'Belum ada notifikasi pada kategori ini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
