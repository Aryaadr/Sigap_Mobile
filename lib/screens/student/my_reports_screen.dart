
import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../services/api_service.dart';

class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({super.key});

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  final ScrollController _scrollController = ScrollController();

  String selectedFilter = 'SEMUA';

  List<Map<String, dynamic>> reports = [];

  bool isLoading = true;
  bool isLoadingMore = false;
  bool hasError = false;

  String errorMessage = '';

  int currentPage = 1;
  int totalPages = 1;

  static const int pageSize = 10;

  final List<Map<String, String>> filters = [
    {'value': 'SEMUA', 'label': 'Semua Laporan'},
    {'value': 'MENUNGGU', 'label': 'Menunggu'},
    {'value': 'DIPROSES', 'label': 'Diproses'},
    {'value': 'SELESAI', 'label': 'Selesai'},
    {'value': 'DITOLAK', 'label': 'Ditolak'},
  ];

  @override
  void initState() {
    super.initState();
    _loadReports();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // Memuat daftar laporan dari API
  Future<void> _loadReports({bool loadMore = false}) async {
    if (loadMore) {
      if (isLoadingMore || currentPage >= totalPages) return;

      setState(() {
        isLoadingMore = true;
      });
    } else {
      setState(() {
        isLoading = true;
        hasError = false;
        currentPage = 1;
        reports = [];
      });
    }

    try {
      final nextPage = loadMore ? currentPage + 1 : 1;

      final response = await ApiService.getMobileReports(
        page: nextPage,
        limit: pageSize,
        status: selectedFilter,
      );

      final rawData = response['data'];

      final List<Map<String, dynamic>> newReports = rawData is List
          ? rawData
              .map((item) => Map<String, dynamic>.from(item as Map))
              .toList()
          : [];

      final pagination = response['pagination'] is Map
          ? Map<String, dynamic>.from(response['pagination'])
          : <String, dynamic>{};

      if (!mounted) return;

      setState(() {
        if (loadMore) {
          reports.addAll(newReports);
        } else {
          reports = newReports;
        }

        currentPage = nextPage;
        totalPages = int.tryParse(
              pagination['totalPages']?.toString() ?? '1',
            ) ??
            1;

        isLoading = false;
        isLoadingMore = false;
        hasError = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        isLoadingMore = false;
        hasError = true;
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  // Refresh dan pagination
  Future<void> _refreshReports() async {
    await _loadReports();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.position.extentAfter < 300) {
      if (!isLoading && !isLoadingMore && currentPage < totalPages) {
        _loadReports(loadMore: true);
      }
    }
  }

  // Filter berdasarkan status di server
  void _changeFilter(String? value) {
    if (value == null || value == selectedFilter) return;

    setState(() {
      selectedFilter = value;
    });

    _loadReports();
  }

  // Warna status
  Color getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'MENUNGGU':
        return Colors.orange;
      case 'DIPROSES':
        return Colors.blue;
      case 'SELESAI':
        return Colors.green;
      case 'DITOLAK':
        return Colors.red;
      default:
        return AppTheme.textMuted;
    }
  }

  // Label tanggal
  String formatDate(dynamic value) {
    if (value == null) return '-';

    final date = DateTime.tryParse(value.toString());

    if (date == null) return '-';

    final months = [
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
  }

  // Detail laporan dari API
  void _showReportDetail(String reportId) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: FutureBuilder<Map<String, dynamic>>(
            future: ApiService.getReportDetail(reportId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              if (snapshot.hasError) {
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 42,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Gagal memuat detail laporan',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        snapshot.error.toString().replaceFirst(
                              'Exception: ',
                              '',
                            ),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: const Text('Tutup'),
                      ),
                    ],
                  ),
                );
              }

              final report = snapshot.data ?? {};
              final category = report['category'];

              final categoryName = category is Map
                  ? category['name']?.toString() ?? '-'
                  : '-';

              final status = report['status']?.toString() ?? '-';
              final color = getStatusColor(status);

              return Padding(
                padding: const EdgeInsets.all(22),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Detail Laporan',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textMain,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () =>
                                Navigator.pop(dialogContext),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      _detailItem(
                        'Nama fasilitas',
                        report['facility']?.toString() ?? '-',
                      ),
                      _detailItem('Kategori', categoryName),
                      _detailItem(
                        'Lokasi',
                        report['location']?.toString() ?? '-',
                      ),
                      _detailItem(
                        'Tanggal laporan',
                        formatDate(report['createdAt']),
                      ),
                      _detailItem(
                        'Deskripsi',
                        report['description']?.toString() ?? '-',
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Status',
                        style: TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      if (report['histories'] is List &&
                          (report['histories'] as List).isNotEmpty) ...[
                        const Text(
                          'Riwayat Status',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: AppTheme.textMain,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...(report['histories'] as List).map((item) {
                          final history =
                              Map<String, dynamic>.from(item as Map);

                          final historyStatus =
                              history['status']?.toString() ?? '-';

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.circle,
                                  size: 9,
                                  color: getStatusColor(historyStatus),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        historyStatus,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                      if (history['note'] != null)
                                        Text(
                                          history['note'].toString(),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.textMuted,
                                          ),
                                        ),
                                      Text(
                                        formatDate(history['createdAt']),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppTheme.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _detailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              color: AppTheme.textMain,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // Kartu laporan
  Widget _buildReportCard(Map<String, dynamic> report) {
    final status = report['status']?.toString() ?? '-';
    final color = getStatusColor(status);

    final category = report['category'];

    final categoryName = category is Map
        ? category['name']?.toString() ?? '-'
        : '-';

    final facility = report['facility']?.toString() ?? '-';
    final location = report['location']?.toString() ?? '-';
    final date = formatDate(report['createdAt']);
    final reportId = report['id']?.toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.description_outlined,
                  color: AppTheme.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      facility,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textMain,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      categoryName,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 16,
                color: AppTheme.textMuted,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  location,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 15,
                color: AppTheme.textMuted,
              ),
              const SizedBox(width: 7),
              Text(
                date,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              TextButton(
                onPressed: reportId == null
                    ? null
                    : () => _showReportDetail(reportId),
                child: const Text('Lihat Detail'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Tampilan ketika belum ada laporan
  Widget _buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: const [
        SizedBox(height: 100),
        Icon(
          Icons.inbox_outlined,
          size: 64,
          color: AppTheme.textMuted,
        ),
        SizedBox(height: 14),
        Center(
          child: Text(
            'Belum ada laporan',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: AppTheme.textMain,
            ),
          ),
        ),
        SizedBox(height: 6),
        Center(
          child: Text(
            'Laporan yang kamu buat akan muncul di sini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.textMuted,
            ),
          ),
        ),
      ],
    );
  }

  // Tampilan ketika gagal mengambil data
  Widget _buildErrorState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 90),
        const Icon(
          Icons.cloud_off_outlined,
          size: 58,
          color: Colors.redAccent,
        ),
        const SizedBox(height: 14),
        const Center(
          child: Text(
            'Gagal memuat laporan',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            errorMessage,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textMuted,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: OutlinedButton.icon(
            onPressed: _loadReports,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba Lagi'),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Laporan Saya',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textMain,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Pantau perkembangan laporan fasilitas kampus Anda.',
                style: TextStyle(
                  fontSize: 13,
                  color: AppTheme.textMuted,
                ),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                initialValue: selectedFilter,
                decoration: const InputDecoration(
                  labelText: 'Filter Status',
                  prefixIcon: Icon(Icons.filter_list),
                ),
                items: filters.map((filter) {
                  return DropdownMenuItem(
                    value: filter['value'],
                    child: Text(filter['label']!),
                  );
                }).toList(),
                onChanged: _changeFilter,
              ),
            ],
          ),
        ),
        Expanded(
          child: isLoading
              ? const Center(
                  child: CircularProgressIndicator(),
                )
              : hasError
                  ? _buildErrorState()
                  : reports.isEmpty
                      ? RefreshIndicator(
                          onRefresh: _refreshReports,
                          child: _buildEmptyState(),
                        )
                      : RefreshIndicator(
                          onRefresh: _refreshReports,
                          child: ListView.builder(
                            controller: _scrollController,
                            physics:
                                const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(
                              20,
                              12,
                              20,
                              20,
                            ),
                            itemCount:
                                reports.length + (isLoadingMore ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index >= reports.length) {
                                return const Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                );
                              }

                              return _buildReportCard(reports[index]);
                            },
                          ),
                        ),
        ),
      ],
    );
  }
}
