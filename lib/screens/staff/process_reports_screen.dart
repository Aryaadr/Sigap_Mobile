
import 'package:flutter/material.dart';
import '../../config/app_theme.dart';

class ProcessReportsScreen extends StatefulWidget {
  const ProcessReportsScreen({super.key});

  @override
  State<ProcessReportsScreen> createState() =>
      _ProcessReportsScreenState();
}

class _ProcessReportsScreenState extends State<ProcessReportsScreen> {
  String selectedFilter = 'SEMUA';

  final List<Map<String, dynamic>> reports = [
    {
      'id': 'LPR-001',
      'title': 'Kerusakan AC Ruang Kelas',
      'category': 'Elektronik',
      'location': 'Gedung A - Ruang 201',
      'reporter': 'Andi Saputra',
      'date': '11 Desember 2026',
      'description':
          'AC ruang kelas tidak dapat dinyalakan dan mengeluarkan suara berisik.',
      'status': 'MENUNGGU',
    },
    {
      'id': 'LPR-002',
      'title': 'Lampu Ruang Kelas Mati',
      'category': 'Kelistrikan',
      'location': 'Gedung B - Ruang 102',
      'reporter': 'Siti Rahma',
      'date': '10 Desember 2026',
      'description':
          'Beberapa lampu di ruang kelas tidak menyala sehingga ruangan gelap.',
      'status': 'DIPROSES',
    },
    {
      'id': 'LPR-003',
      'title': 'Kerusakan Meja',
      'category': 'Perabot',
      'location': 'Gedung C - Ruang 301',
      'reporter': 'Budi Santoso',
      'date': '9 Desember 2026',
      'description':
          'Kaki meja mengalami kerusakan dan perlu diperbaiki.',
      'status': 'SELESAI',
    },
    {
      'id': 'LPR-004',
      'title': 'Kebocoran Keran Air',
      'category': 'Sanitasi',
      'location': 'Gedung D - Toilet Lantai 1',
      'reporter': 'Rina Amelia',
      'date': '8 Desember 2026',
      'description':
          'Keran air mengalami kebocoran dan air terus mengalir.',
      'status': 'MENUNGGU',
    },
  ];

  List<Map<String, dynamic>> get filteredReports {
    if (selectedFilter == 'SEMUA') {
      return reports;
    }

    return reports
        .where((report) => report['status'] == selectedFilter)
        .toList();
  }

  Color statusColor(String status) {
    switch (status) {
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

  void updateStatus(
    Map<String, dynamic> report,
    String newStatus,
  ) {
    setState(() {
      report['status'] = newStatus;
    });

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Status ${report['id']} berhasil diubah menjadi $newStatus.',
        ),
      ),
    );
  }

  void showReportDetail(Map<String, dynamic> report) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        final status = report['status'] as String;

        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                24,
                20,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Container(
                        width: 45,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    const Text(
                      'Detail Laporan',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textMain,
                      ),
                    ),
                    const SizedBox(height: 20),

                    Text(
                      report['id'],
                      style: const TextStyle(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Text(
                      report['title'],
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    _detailRow(
                      Icons.category_outlined,
                      'Kategori',
                      report['category'],
                    ),
                    _detailRow(
                      Icons.location_on_outlined,
                      'Lokasi',
                      report['location'],
                    ),
                    _detailRow(
                      Icons.person_outline,
                      'Pelapor',
                      report['reporter'],
                    ),
                    _detailRow(
                      Icons.calendar_today_outlined,
                      'Tanggal',
                      report['date'],
                    ),

                    const SizedBox(height: 16),
                    const Text(
                      'Deskripsi Pengaduan',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      report['description'],
                      style: const TextStyle(
                        color: AppTheme.textMuted,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 22),
                    const Text(
                      'Perbarui Status',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 12),

                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        'MENUNGGU',
                        'DIPROSES',
                        'SELESAI',
                        'DITOLAK',
                      ].map((value) {
                        final isSelected = status == value;

                        return ChoiceChip(
                          label: Text(value),
                          selected: isSelected,
                          selectedColor:
                              statusColor(value).withValues(alpha: 0.18),
                          onSelected: (_) {
                            setSheetState(() {
                              report['status'] = value;
                            });
                          },
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          updateStatus(
                            report,
                            report['status'],
                          );
                        },
                        icon: const Icon(Icons.save_outlined),
                        label: const Text('Simpan Perubahan'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            vertical: 15,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _detailRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 19,
            color: AppTheme.primary,
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 75,
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textMuted,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildReportCard(Map<String, dynamic> report) {
    final status = report['status'] as String;
    final color = statusColor(status);

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => showReportDetail(report),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    report['id'],
                    style: const TextStyle(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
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
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                report['title'],
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textMain,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: AppTheme.textMuted,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      report['location'],
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.person_outline,
                    size: 16,
                    color: AppTheme.textMuted,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    report['reporter'],
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textMuted,
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    'Lihat Detail',
                    style: TextStyle(
                      color: AppTheme.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: AppTheme.primary,
                    size: 18,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 6),
              child: Text(
                'Proses Laporan',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textMain,
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Kelola dan tindak lanjuti pengaduan fasilitas kampus.',
                style: TextStyle(
                  fontSize: 13,
                  color: AppTheme.textMuted,
                ),
              ),
            ),
            const SizedBox(height: 20),

            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  'SEMUA',
                  'MENUNGGU',
                  'DIPROSES',
                  'SELESAI',
                  'DITOLAK',
                ].map((filter) {
                  final active = selectedFilter == filter;

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(filter),
                      selected: active,
                      onSelected: (_) {
                        setState(() {
                          selectedFilter = filter;
                        });
                      },
                      selectedColor: AppTheme.primary,
                      labelStyle: TextStyle(
                        color: active
                            ? Colors.white
                            : AppTheme.textMain,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 14),

            Expanded(
              child: filteredReports.isEmpty
                  ? const Center(
                      child: Text(
                        'Tidak ada laporan pada status ini.',
                        style: TextStyle(
                          color: AppTheme.textMuted,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        0,
                        16,
                        20,
                      ),
                      itemCount: filteredReports.length,
                      itemBuilder: (context, index) {
                        return buildReportCard(
                          filteredReports[index],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
