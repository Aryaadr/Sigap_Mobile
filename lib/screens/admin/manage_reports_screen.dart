
import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class ManageReportsScreen extends StatefulWidget {
  const ManageReportsScreen({super.key});

  @override
  State<ManageReportsScreen> createState() =>
      _ManageReportsScreenState();
}

class _ManageReportsScreenState extends State<ManageReportsScreen> {
  static const Color primary = Color(0xFF2563EB);
  static const Color background = Color(0xFFF4F7FC);

  String selectedFilter = 'SEMUA';

  List<Map<String, dynamic>> reports = [];

  bool isLoading = true;
  bool isUpdating = false;
  String? errorMessage;

  final List<String> filters = [
    'SEMUA',
    'MENUNGGU',
    'DIPROSES',
    'SELESAI',
    'DITOLAK',
  ];

  @override
  void initState() {
    super.initState();
    loadReports();
  }

  // MENGAMBIL DATA LAPORAN DARI BACKEND
  Future<void> loadReports() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await ApiService.getWebReports();

      if (!mounted) return;

      setState(() {
        reports = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  // FILTER LAPORAN
  List<Map<String, dynamic>> get filteredReports {
    if (selectedFilter == 'SEMUA') {
      return reports;
    }

    return reports.where((report) {
      return report['status']?.toString() == selectedFilter;
    }).toList();
  }

  // FORMAT TANGGAL
  String formatDate(dynamic value) {
    if (value == null) return '-';

    try {
      final date = DateTime.parse(value.toString()).toLocal();

      const months = [
        'Januari',
        'Februari',
        'Maret',
        'April',
        'Mei',
        'Juni',
        'Juli',
        'Agustus',
        'September',
        'Oktober',
        'November',
        'Desember',
      ];

      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (_) {
      return value.toString();
    }
  }

  // MENGAMBIL JUDUL LAPORAN
  String reportTitle(Map<String, dynamic> report) {
    return report['facility']?.toString() ?? 'Tanpa judul';
  }

  // MENGAMBIL NAMA PELAPOR
  String reporterName(Map<String, dynamic> report) {
    final reporter = report['reporter'];

    if (reporter is Map) {
      return reporter['name']?.toString() ?? '-';
    }

    return reporter?.toString() ?? '-';
  }

  // MENGAMBIL KATEGORI
  String categoryName(Map<String, dynamic> report) {
    final category = report['category'];

    if (category is Map) {
      return category['name']?.toString() ?? '-';
    }

    return category?.toString() ?? '-';
  }

  // MENGAMBIL WARNA STATUS
  Color statusColor(String status) {
    switch (status) {
      case 'MENUNGGU':
        return const Color(0xFFE58A16);
      case 'DIPROSES':
        return const Color(0xFF2563EB);
      case 'SELESAI':
        return const Color(0xFF16A36A);
      case 'DITOLAK':
        return const Color(0xFFDC5252);
      default:
        return Colors.grey;
    }
  }

  // MENGAMBIL IKON STATUS
  IconData statusIcon(String status) {
    switch (status) {
      case 'MENUNGGU':
        return Icons.hourglass_empty;
      case 'DIPROSES':
        return Icons.sync;
      case 'SELESAI':
        return Icons.check_circle_outline;
      case 'DITOLAK':
        return Icons.cancel_outlined;
      default:
        return Icons.info_outline;
    }
  }

  // BADGE STATUS
  Widget buildStatusBadge(String status) {
    final color = statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            statusIcon(status),
            size: 14,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            status,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  // ITEM INFORMASI DETAIL
  Widget buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: primary,
            size: 19,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: Color(0xFF1E293B),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // STATUS YANG DIPERBOLEHKAN BACKEND
  List<String> availableStatuses(String currentStatus) {
    switch (currentStatus) {
      case 'MENUNGGU':
        return ['DIPROSES', 'DITOLAK'];
      case 'DIPROSES':
        return ['SELESAI', 'DITOLAK'];
      default:
        return [];
    }
  }

  // MEMBUKA DETAIL LAPORAN
  Future<void> showReportDetail(
    Map<String, dynamic> report,
  ) async {
    final reportId = report['id']?.toString();

    if (reportId == null || reportId.isEmpty) {
      showMessage('ID laporan tidak valid.');
      return;
    }

    try {
      final detail = await ApiService.getReportDetail(reportId);

      if (!mounted) return;

      showReportDetailSheet(detail);
    } catch (e) {
      if (!mounted) return;

      showMessage(
        e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  // BOTTOM SHEET DETAIL LAPORAN
  void showReportDetailSheet(Map<String, dynamic> report) {
    final currentStatus = report['status']?.toString() ?? 'MENUNGGU';

    final allowedStatuses = availableStatuses(currentStatus);

    String? newStatus =
        allowedStatuses.isNotEmpty ? allowedStatuses.first : null;

    final noteController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        bool saving = false;

        return StatefulBuilder(
          builder: (context, setSheetState) {
            final reporter = report['reporter'];
            final category = report['category'];

            final reporterText = reporter is Map
                ? reporter['name']?.toString() ?? '-'
                : reporter?.toString() ?? '-';

            final categoryText = category is Map
                ? category['name']?.toString() ?? '-'
                : category?.toString() ?? '-';

            final title = report['facility']?.toString() ?? '-';
            final location = report['location']?.toString() ?? '-';
            final description =
                report['description']?.toString() ?? '-';
            final date = formatDate(report['createdAt']);
            final status = report['status']?.toString() ?? 'MENUNGGU';
            final id = report['id']?.toString() ?? '-';

            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.90,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(26),
                ),
              ),
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    12,
                    20,
                    MediaQuery.of(context).viewInsets.bottom + 24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 42,
                          height: 5,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE2E8F0),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),

                      const SizedBox(height: 22),

                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Detail Laporan',
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF172554),
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: saving
                                ? null
                                : () => Navigator.pop(sheetContext),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(17),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F7FC),
                          borderRadius: BorderRadius.circular(17),
                          border: Border.all(
                            color: const Color(0xFFE8EDF5),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              id,
                              style: const TextStyle(
                                color: primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 9),
                            Text(
                              title,
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF172554),
                              ),
                            ),
                            const SizedBox(height: 12),
                            buildStatusBadge(status),
                          ],
                        ),
                      ),

                      const SizedBox(height: 23),

                      const Text(
                        'Informasi Pelaporan',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),

                      const SizedBox(height: 12),

                      buildInfoItem(
                        icon: Icons.person_outline,
                        label: 'Nama Pelapor',
                        value: reporterText,
                      ),

                      const SizedBox(height: 9),

                      buildInfoItem(
                        icon: Icons.category_outlined,
                        label: 'Kategori',
                        value: categoryText,
                      ),

                      const SizedBox(height: 9),

                      buildInfoItem(
                        icon: Icons.location_on_outlined,
                        label: 'Lokasi',
                        value: location,
                      ),

                      const SizedBox(height: 9),

                      buildInfoItem(
                        icon: Icons.calendar_today_outlined,
                        label: 'Tanggal Laporan',
                        value: date,
                      ),

                      const SizedBox(height: 23),

                      const Text(
                        'Deskripsi Laporan',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),

                      const SizedBox(height: 10),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: const Color(0xFFE8EDF5),
                          ),
                        ),
                        child: Text(
                          description,
                          style: const TextStyle(
                            color: Color(0xFF475569),
                            fontSize: 13,
                            height: 1.6,
                          ),
                        ),
                      ),

                      if (report['photo'] != null &&
                          report['photo'].toString().isNotEmpty) ...[
                        const SizedBox(height: 23),
                        const Text(
                          'Foto Laporan',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(13),
                          child: Image.network(
                            report['photo'].toString(),
                            width: double.infinity,
                            height: 190,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) {
                              return Container(
                                height: 120,
                                width: double.infinity,
                                color: const Color(0xFFF1F5F9),
                                child: const Center(
                                  child: Text(
                                    'Foto tidak dapat ditampilkan.',
                                    style: TextStyle(
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],

                      const SizedBox(height: 23),

                      const Text(
                        'Perbarui Status Laporan',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),

                      const SizedBox(height: 10),

                      if (allowedStatuses.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Text(
                            'Status $status sudah final dan tidak dapat diubah.',
                            style: const TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 12,
                            ),
                          ),
                        )
                      else ...[
                        DropdownButtonFormField<String>(
                          initialValue: newStatus,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(
                              Icons.sync_alt,
                              color: primary,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(13),
                              borderSide: const BorderSide(
                                color: Color(0xFFE2E8F0),
                              ),
                            ),
                          ),
                          items: allowedStatuses.map((item) {
                            return DropdownMenuItem(
                              value: item,
                              child: Text(item),
                            );
                          }).toList(),
                          onChanged: saving
                              ? null
                              : (value) {
                                  setSheetState(() {
                                    newStatus = value;
                                  });
                                },
                        ),

                        const SizedBox(height: 14),

                        TextField(
                          controller: noteController,
                          maxLength: 500,
                          maxLines: 3,
                          enabled: !saving,
                          decoration: InputDecoration(
                            labelText: 'Catatan Petugas (Opsional)',
                            hintText: 'Tambahkan catatan perubahan status...',
                            alignLabelWithHint: true,
                            prefixIcon: const Padding(
                              padding: EdgeInsets.only(bottom: 40),
                              child: Icon(Icons.notes_outlined),
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(13),
                              borderSide: const BorderSide(
                                color: Color(0xFFE2E8F0),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 8),

                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: FilledButton.icon(
                            onPressed: saving || newStatus == null
                                ? null
                                : () async {
                                    setSheetState(() {
                                      saving = true;
                                    });

                                    try {
                                      await ApiService.updateReportStatus(
                                        reportId: id,
                                        status: newStatus!,
                                        note: noteController.text,
                                      );

                                      if (!mounted || !sheetContext.mounted) return;

                                        Navigator.pop(sheetContext);

                                        await loadReports();

                                        if (!mounted) return;

                                        showMessage('Status laporan berhasil diperbarui.');
                                    } catch (e) {
                                      setSheetState(() {
                                        saving = false;
                                      });

                                      if (!mounted) return;

                                      showMessage(
                                        e.toString().replaceFirst(
                                          'Exception: ',
                                          '',
                                        ),
                                      );
                                    }
                                  },
                            icon: saving
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.save_outlined),
                            label: Text(
                              saving
                                  ? 'Menyimpan...'
                                  : 'Simpan Perubahan',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13),
                              ),
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 10),

                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton(
                          onPressed: saving
                              ? null
                              : () => Navigator.pop(sheetContext),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF64748B),
                            side: const BorderSide(
                              color: Color(0xFFE2E8F0),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                          child: const Text('Tutup'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      noteController.dispose();
    });
  }

  // PESAN NOTIFIKASI
  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // KARTU LAPORAN
  Widget buildReportCard(Map<String, dynamic> report) {
    final status = report['status']?.toString() ?? 'MENUNGGU';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFFE8EDF5),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(17),
        child: InkWell(
          borderRadius: BorderRadius.circular(17),
          onTap: () => showReportDetail(report),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.assignment_outlined,
                    color: primary,
                    size: 23,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reportTitle(report),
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
                        report['id']?.toString() ?? '-',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF64748B),
                        ),
                      ),

                      const SizedBox(height: 5),

                      Row(
                        children: [
                          const Icon(
                            Icons.person_outline,
                            size: 13,
                            color: Color(0xFF94A3B8),
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              reporterName(report),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF94A3B8),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 5),

                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 13,
                            color: Color(0xFF94A3B8),
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              report['location']?.toString() ?? '-',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF94A3B8),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 9),

                      buildStatusBadge(status),
                    ],
                  ),
                ),

                PopupMenuButton<String>(
                  tooltip: 'Menu laporan',
                  icon: const Icon(
                    Icons.more_vert,
                    color: Color(0xFF64748B),
                  ),
                  onSelected: (value) {
                    if (value == 'detail') {
                      showReportDetail(report);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'detail',
                      child: Row(
                        children: [
                          Icon(
                            Icons.visibility_outlined,
                            size: 19,
                          ),
                          SizedBox(width: 9),
                          Text('Lihat Detail'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // TAMPILAN LOADING
  Widget buildLoading() {
    return const Center(
      child: CircularProgressIndicator(
        color: primary,
      ),
    );
  }

  // TAMPILAN ERROR
  Widget buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 48,
              color: Color(0xFF94A3B8),
            ),
            const SizedBox(height: 12),
            const Text(
              'Gagal Memuat Laporan',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 7),
            Text(
              errorMessage ?? 'Terjadi kesalahan.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: loadReports,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: FilledButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // TAMPILAN KOSONG
  Widget buildEmpty() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.assignment_outlined,
            size: 48,
            color: Color(0xFF94A3B8),
          ),
          SizedBox(height: 10),
          Text(
            'Tidak ada laporan.',
            style: TextStyle(
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentReports = filteredReports;

    return Material(
      color: background,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Kelola Laporan',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF172554),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: isLoading ? null : loadReports,
                  tooltip: 'Muat ulang laporan',
                  icon: const Icon(
                    Icons.refresh,
                    color: primary,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 5),

            const Text(
              'Pantau dan kelola seluruh laporan masyarakat.',
              style: TextStyle(
                color: Color(0xFF64748B),
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 18),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: filters.map((filter) {
                  final selected = selectedFilter == filter;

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
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) {
                        setState(() {
                          selectedFilter = filter;
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                const Text(
                  'Daftar Laporan',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const Spacer(),
                Text(
                  '${currentReports.length} laporan',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Expanded(
              child: isLoading
                  ? buildLoading()
                  : errorMessage != null
                      ? buildError()
                      : currentReports.isEmpty
                          ? buildEmpty()
                          : RefreshIndicator(
                              color: primary,
                              onRefresh: loadReports,
                              child: ListView.builder(
                                physics:
                                    const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.only(
                                  bottom: 16,
                                ),
                                itemCount: currentReports.length,
                                itemBuilder: (context, index) {
                                  return buildReportCard(
                                    currentReports[index],
                                  );
                                },
                              ),
                            ),
            ),
          ],
        ),
      ),
    );
  }
}
