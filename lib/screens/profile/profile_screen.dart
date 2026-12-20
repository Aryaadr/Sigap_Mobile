
import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../auth/login_screen.dart';
import '../notifications/notification_settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String role;

  const ProfileScreen({
    super.key,
    required this.role,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late TextEditingController nameController;
  late TextEditingController emailController;

  static const Color primary = Color(0xFF2563EB);
  static const Color background = Color(0xFFF3F4F6);

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.role == 'ADMIN'
          ? 'Admin SIGAP'
          : widget.role == 'PETUGAS'
              ? 'Petugas SIGAP'
              : 'Mahasiswa SIGAP',
    );

    emailController = TextEditingController(
      text: widget.role == 'ADMIN'
          ? 'admin@sigap.com'
          : widget.role == 'PETUGAS'
              ? 'petugas@sigap.com'
              : 'mahasiswa@sigap.com',
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  String get roleName {
    switch (widget.role) {
      case 'ADMIN':
        return 'Administrator';
      case 'PETUGAS':
        return 'Petugas SIGAP';
      default:
        return 'Mahasiswa';
    }
  }

  String get roleDescription {
    switch (widget.role) {
      case 'ADMIN':
        return 'Pengelola Sistem';
      case 'PETUGAS':
        return 'Tim Penanganan Laporan';
      default:
        return 'Pengguna SIGAP';
    }
  }

  Color get roleColor {
    switch (widget.role) {
      case 'ADMIN':
        return const Color(0xFF8954C8);
      case 'PETUGAS':
        return const Color(0xFFE58A16);
      default:
        return primary;
    }
  }

  IconData get roleIcon {
    switch (widget.role) {
      case 'ADMIN':
        return Icons.admin_panel_settings_outlined;
      case 'PETUGAS':
        return Icons.badge_outlined;
      default:
        return Icons.school_outlined;
    }
  }

  String get initials {
    final parts = nameController.text.trim().split(' ');

    if (parts.length > 1) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }

    return nameController.text.isNotEmpty
        ? nameController.text[0].toUpperCase()
        : '?';
  }

  void editProfile() {
    final nameTemp = TextEditingController(text: nameController.text);
    final emailTemp = TextEditingController(text: emailController.text);
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          titlePadding: const EdgeInsets.fromLTRB(22, 22, 22, 8),
          contentPadding: const EdgeInsets.fromLTRB(22, 12, 22, 8),
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: Color(0xFFEFF6FF),
                child: Icon(
                  Icons.person_outline,
                  color: Color(0xFF2563EB),
                  size: 27,
                ),
              ),
              SizedBox(height: 14),
              Text(
                'Edit Profil',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF172554),
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Perbarui informasi akun Anda.',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.normal,
                ),
              ),
            ],
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameTemp,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: 'Nama Lengkap',
                      prefixIcon: const Icon(Icons.person_outline),
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: Color(0xFFE2E8F0),
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nama tidak boleh kosong.';
                      }
                      if (value.trim().length < 3) {
                        return 'Nama minimal 3 karakter.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),
                  TextFormField(
                    controller: emailTemp,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: 'Alamat Email',
                      prefixIcon: const Icon(Icons.email_outlined),
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: Color(0xFFE2E8F0),
                        ),
                      ),
                    ),
                    validator: (value) {
                      final email = value?.trim() ?? '';

                      if (email.isEmpty) {
                        return 'Email tidak boleh kosong.';
                      }

                      if (!RegExp(
                        r'^[^@]+@[^@]+\.[^@]+$',
                      ).hasMatch(email)) {
                        return 'Format email tidak valid.';
                      }

                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Batal',
                style: TextStyle(color: Color(0xFF64748B)),
              ),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 17,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.save_outlined, size: 18),
              label: const Text('Simpan'),
              onPressed: () {
                if (!formKey.currentState!.validate()) return;

                setState(() {
                  nameController.text = nameTemp.text.trim();
                  emailController.text = emailTemp.text.trim();
                });

                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    behavior: SnackBarBehavior.floating,
                    content: Text('Profil berhasil diperbarui.'),
                  ),
                );
              },
            ),
          ],
        );
      },
    ).then((_) {
      nameTemp.dispose();
      emailTemp.dispose();
    });
  }

  Future<void> logout() async {
    await ApiService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  void showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          icon: const Icon(
            Icons.logout_rounded,
            color: Colors.red,
            size: 35,
          ),
          title: const Text('Keluar dari Akun?'),
          content: const Text(
            'Apakah Anda yakin ingin keluar dari aplikasi SIGAP?',
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                Navigator.pop(dialogContext);
                await logout();
              },
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );
  }

  Widget buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        left: 3,
        bottom: 11,
        top: 23,
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1E293B),
        ),
      ),
    );
  }

  Widget buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color color = primary,
    bool danger = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8EDF5)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 5,
        ),
        leading: Container(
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
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: danger ? Colors.red : const Color(0xFF1E293B),
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF94A3B8),
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: danger ? Colors.red : const Color(0xFF94A3B8),
        ),
        onTap: onTap,
      ),
    );
  }

  Widget buildInformationTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Icon(icon, color: primary, size: 21),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF334155),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildProfileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE8EDF5)),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 43,
            backgroundColor: primary.withValues(alpha: 0.10),
            child: Text(
              initials,
              style: const TextStyle(
                color: primary,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 15),
          Text(
            nameController.text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF172554),
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            emailController.text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: roleColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(roleIcon, color: roleColor, size: 16),
                const SizedBox(width: 7),
                Text(
                  roleName,
                  style: TextStyle(
                    color: roleColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            roleDescription,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Profil Saya',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: Color(0xFF172554),
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Informasi akun dan pengaturan aplikasi.',
              style: TextStyle(
                color: Color(0xFF64748B),
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 20),
            buildProfileHeader(),
            buildSectionTitle('Informasi Akun'),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: const Color(0xFFE8EDF5)),
              ),
              child: Column(
                children: [
                  buildInformationTile(
                    icon: Icons.person_outline,
                    title: 'Nama Lengkap',
                    value: nameController.text,
                  ),
                  const Divider(
                    height: 1,
                    color: Color(0xFFEDF1F7),
                  ),
                  buildInformationTile(
                    icon: Icons.email_outlined,
                    title: 'Alamat Email',
                    value: emailController.text,
                  ),
                  const Divider(
                    height: 1,
                    color: Color(0xFFEDF1F7),
                  ),
                  buildInformationTile(
                    icon: roleIcon,
                    title: 'Hak Akses',
                    value: roleName,
                  ),
                ],
              ),
            ),
            buildSectionTitle('Pengaturan'),
            buildMenuItem(
              icon: Icons.edit_outlined,
              title: 'Edit Profil',
              subtitle: 'Ubah nama dan informasi akun',
              onTap: editProfile,
            ),
            buildMenuItem(
              icon: Icons.lock_outline,
              title: 'Keamanan Akun',
              subtitle: 'Pengaturan keamanan akun',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Fitur keamanan akan segera tersedia.',
                    ),
                  ),
                );
              },
            ),
            buildMenuItem(
              icon: Icons.notifications_active_outlined,
              title: 'Pengaturan Notifikasi',
              subtitle: 'Atur jenis pemberitahuan aplikasi',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const NotificationSettingsScreen(),
                  ),
                );
              },
            ),
            buildSectionTitle('Tentang Aplikasi'),
            buildMenuItem(
              icon: Icons.info_outline,
              title: 'Tentang SIGAP',
              subtitle: 'Informasi aplikasi dan versi',
              onTap: () {
                showAboutDialog(
                  context: context,
                  applicationName: 'SIGAP',
                  applicationVersion: '1.0.0',
                  applicationLegalese:
                      'Aplikasi Sistem Informasi Pengaduan.',
                );
              },
            ),
            const SizedBox(height: 10),
            buildMenuItem(
              icon: Icons.logout_rounded,
              title: 'Keluar dari Akun',
              subtitle: 'Keluar dari aplikasi SIGAP',
              color: Colors.red,
              danger: true,
              onTap: showLogoutConfirmation,
            ),
            const SizedBox(height: 12),
            const Center(
              child: Text(
                'SIGAP Mobile • Versi 1.0.0',
                style: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
