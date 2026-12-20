
import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  static const Color primary = Color(0xFF2563EB);
  static const Color background = Color(0xFFF4F7FC);

  final TextEditingController searchController = TextEditingController();

  String selectedRole = 'SEMUA';
  String searchQuery = '';

  List<Map<String, dynamic>> users = [];

  bool isLoading = true;
  String? errorMessage;
  String? updatingUserId;

  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // =========================
  // MEMUAT DATA PENGGUNA
  // =========================

  Future<void> loadUsers() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await ApiService.getUsers();

      if (!mounted) return;

      setState(() {
        users = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
        isLoading = false;
      });
    }
  }

  // =========================
  // FILTER DAN PENCARIAN
  // =========================

  List<Map<String, dynamic>> get filteredUsers {
    final query = searchQuery.trim().toLowerCase();

    return users.where((user) {
      final role = user['role']?.toString() ?? '';
      final name = user['name']?.toString() ?? '';
      final email = user['email']?.toString() ?? '';

      final roleMatch =
          selectedRole == 'SEMUA' || role == selectedRole;

      final searchMatch =
          name.toLowerCase().contains(query) ||
          email.toLowerCase().contains(query);

      return roleMatch && searchMatch;
    }).toList();
  }

  int countRole(String role) {
    return users.where((user) => user['role'] == role).length;
  }

  // =========================
  // WARNA ROLE
  // =========================

  Color roleColor(String role) {
    switch (role) {
      case 'MAHASISWA':
        return const Color(0xFF2563EB);
      case 'PETUGAS':
        return const Color(0xFFE58A16);
      case 'ADMIN':
        return const Color(0xFF8954C8);
      default:
        return Colors.grey;
    }
  }

  // =========================
  // INISIAL NAMA
  // =========================

  String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));

    if (parts.isEmpty || parts.first.isEmpty) {
      return '?';
    }

    if (parts.length > 1) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }

    return parts[0][0].toUpperCase();
  }

  // =========================
  // SNACKBAR
  // =========================

  void showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red.shade700 : null,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // =========================
  // MENGUBAH ROLE PENGGUNA
  // =========================

  Future<void> changeRole(Map<String, dynamic> user) async {
    final userId = user['id']?.toString();

    if (userId == null || userId.isEmpty) {
      showMessage(
        'ID pengguna tidak ditemukan.',
        isError: true,
      );
      return;
    }

    String newRole = user['role']?.toString() ?? 'MAHASISWA';

    final selected = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Ubah Peran Pengguna',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user['name']?.toString() ?? '-',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    user['email']?.toString() ?? '-',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 18),
                  DropdownButtonFormField<String>(
                    initialValue: newRole,
                    decoration: InputDecoration(
                      labelText: 'Pilih Peran',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'MAHASISWA',
                        child: Text('Mahasiswa'),
                      ),
                      DropdownMenuItem(
                        value: 'PETUGAS',
                        child: Text('Petugas'),
                      ),
                      DropdownMenuItem(
                        value: 'ADMIN',
                        child: Text('Admin'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() {
                          newRole = value;
                        });
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, newRole);
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    if (selected == null || selected == user['role']) {
      return;
    }

    setState(() {
      updatingUserId = userId;
    });

    try {
      final updatedUser = await ApiService.updateUserRole(
        userId: userId,
        role: selected,
      );

      if (!mounted) return;

      setState(() {
        final index = users.indexWhere(
          (item) => item['id'].toString() == userId,
        );

        if (index != -1) {
          users[index] = {
            ...users[index],
            ...updatedUser,
          };
        }

        updatingUserId = null;
      });

      showMessage('Role pengguna berhasil diperbarui.');
    } catch (e) {
      if (!mounted) return;

      setState(() {
        updatingUserId = null;
      });

      showMessage(
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    }
  }

  // =========================
  // KARTU STATISTIK
  // =========================

  Widget buildStatCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: const Color(0xFFE8EDF5),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: color,
                size: 19,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              value.toString(),
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF172554),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================
  // KARTU PENGGUNA
  // =========================

  Widget buildUserCard(Map<String, dynamic> user) {
    final role = user['role']?.toString() ?? '-';
    final name = user['name']?.toString() ?? 'Tanpa nama';
    final email = user['email']?.toString() ?? '-';

    final color = roleColor(role);
    final userId = user['id']?.toString() ?? '';
    final isUpdating = updatingUserId == userId;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE8EDF5),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: color.withValues(alpha: 0.12),
                child: Text(
                  initials(name),
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              if (isUpdating)
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              else
                PopupMenuButton<String>(
                  tooltip: 'Pengaturan pengguna',
                  icon: const Icon(
                    Icons.more_horiz,
                    color: Color(0xFF64748B),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onSelected: (value) {
                    if (value == 'role') {
                      changeRole(user);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'role',
                      child: Row(
                        children: [
                          Icon(
                            Icons.manage_accounts_outlined,
                            size: 19,
                          ),
                          SizedBox(width: 9),
                          Text('Ubah Peran'),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(
            height: 1,
            color: Color(0xFFEDF1F7),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  role,
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.cloud_done_outlined,
                size: 14,
                color: Color(0xFF16A36A),
              ),
              const SizedBox(width: 5),
              const Text(
                'Terdaftar',
                style: TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================
  // PENCARIAN
  // =========================

  Widget buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: const Color(0xFFE8EDF5),
        ),
      ),
      child: TextField(
        controller: searchController,
        onChanged: (value) {
          setState(() {
            searchQuery = value;
          });
        },
        decoration: InputDecoration(
          hintText: 'Cari nama atau email pengguna...',
          hintStyle: const TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 12,
          ),
          prefixIcon: const Icon(
            Icons.search,
            color: Color(0xFF64748B),
          ),
          suffixIcon: searchQuery.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    searchController.clear();

                    setState(() {
                      searchQuery = '';
                    });
                  },
                  icon: const Icon(Icons.close),
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 14,
          ),
        ),
      ),
    );
  }

  // =========================
  // FILTER ROLE
  // =========================

  Widget buildFilters() {
    const filters = [
      'SEMUA',
      'MAHASISWA',
      'PETUGAS',
      'ADMIN',
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final selected = selectedRole == filter;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(filter),
              selected: selected,
              showCheckmark: false,
              selectedColor: primary,
              backgroundColor: Colors.white,
              side: BorderSide(
                color: selected
                    ? primary
                    : const Color(0xFFE2E8F0),
              ),
              labelStyle: TextStyle(
                color: selected
                    ? Colors.white
                    : const Color(0xFF64748B),
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
              onSelected: (_) {
                setState(() {
                  selectedRole = filter;
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  // =========================
  // TAMPILAN DAFTAR PENGGUNA
  // =========================

  Widget buildUserList() {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 55),
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (errorMessage != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFE8EDF5),
          ),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 42,
              color: Color(0xFFDC5252),
            ),
            const SizedBox(height: 12),
            const Text(
              'Gagal Memuat Pengguna',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 15),
            OutlinedButton.icon(
              onPressed: loadUsers,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    final result = filteredUsers;

    if (result.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 45),
        child: const Column(
          children: [
            Icon(
              Icons.person_search_outlined,
              size: 48,
              color: Color(0xFF94A3B8),
            ),
            SizedBox(height: 10),
            Text(
              'Pengguna tidak ditemukan.',
              style: TextStyle(
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: result.map(buildUserCard).toList(),
    );
  }

  // =========================
  // BUILD HALAMAN
  // =========================

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      child: RefreshIndicator(
        onRefresh: loadUsers,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Kelola Pengguna',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF172554),
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Kelola akun dan hak akses pengguna SIGAP.',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 18),

              Row(
                children: [
                  buildStatCard(
                    title: 'Total',
                    value: users.length,
                    icon: Icons.people_alt_outlined,
                    color: primary,
                  ),
                  const SizedBox(width: 9),
                  buildStatCard(
                    title: 'Mahasiswa',
                    value: countRole('MAHASISWA'),
                    icon: Icons.school_outlined,
                    color: const Color(0xFF16A36A),
                  ),
                  const SizedBox(width: 9),
                  buildStatCard(
                    title: 'Petugas',
                    value: countRole('PETUGAS'),
                    icon: Icons.badge_outlined,
                    color: const Color(0xFFE58A16),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              buildSearchField(),

              const SizedBox(height: 13),

              buildFilters(),

              const SizedBox(height: 18),

              Row(
                children: [
                  const Text(
                    'Daftar Pengguna',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${filteredUsers.length} pengguna',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              buildUserList(),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
