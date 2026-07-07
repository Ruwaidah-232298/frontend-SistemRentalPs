import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:ps_rental/providers/rental_provider.dart';

class RevenueReportScreen extends StatefulWidget {
  const RevenueReportScreen({Key? key}) : super(key: key);

  @override
  State<RevenueReportScreen> createState() => _RevenueReportScreenState();
}

class _RevenueReportScreenState extends State<RevenueReportScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadReport();
    });
  }

  Future<void> _loadReport() async {
    if (!mounted) return;
    final provider = context.read<RentalProvider>();
    await provider.fetchRevenueReport();
  }

  String _formatCurrency(dynamic value) {
    num numValue = 0;
    if (value is num) {
      numValue = value;
    } else if (value is String) {
      numValue = num.tryParse(value) ?? 0;
    }
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    ).format(numValue);
  }

  String _formatNumber(int value) {
    return NumberFormat('#,###', 'id_ID').format(value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Pendapatan'),
        centerTitle: true,
        backgroundColor: Colors.blue.shade700,
        elevation: 0,
      ),
      body: Consumer<RentalProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Memuat laporan...'),
                ],
              ),
            );
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${provider.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadReport,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          if (provider.revenueReport == null) {
            return const Center(
              child: Text('Tidak ada data laporan'),
            );
          }

          final report = provider.revenueReport!;
          
          // Convert string values to numbers
          final totalRevenueRaw = report['total_revenue'];
          final totalRevenue = totalRevenueRaw is String 
              ? num.tryParse(totalRevenueRaw) ?? 0
              : (totalRevenueRaw as num?) ?? 0;
          
          final completedRentals = (report['total_completed_rentals'] as int?) ?? 0;
          final activeRentals = (report['active_rentals'] as int?) ?? 0;
          final rentalsByPs =
              (report['rentals_by_playstation'] as List?) ?? [];

          return RefreshIndicator(
            onRefresh: _loadReport,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Summary Cards
                _buildSummaryCards(
                  totalRevenue,
                  completedRentals,
                  activeRentals,
                ),
                const SizedBox(height: 24),

                // Revenue by PlayStation
                if (rentalsByPs.isNotEmpty) ...[
                  Text(
                    'Pendapatan per Playstation',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  ..._buildPlaystationList(rentalsByPs, context),
                  const SizedBox(height: 16),
                ],

                // Summary Table
                _buildSummaryTable(context, totalRevenue, completedRentals,
                    activeRentals, rentalsByPs),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCards(
      dynamic totalRevenue, int completedRentals, int activeRentals) {
    return Column(
      children: [
        // Total Revenue
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue.shade600, Colors.blue.shade800],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.trending_up, color: Colors.white, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Total Pendapatan',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white70,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                _formatCurrency(totalRevenue),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Stats Row
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                'Rental Selesai',
                _formatNumber(completedRentals),
                Colors.green,
                Icons.check_circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                'Rental Aktif',
                _formatNumber(activeRentals),
                Colors.orange,
                Icons.hourglass_top,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPlaystationList(
    List<dynamic> rentalsByPs,
    BuildContext context,
  ) {
    return rentalsByPs
        .asMap()
        .entries
        .map<Widget>((entry) {
          final idx = entry.key;
          final item = entry.value as Map<String, dynamic>;
          final playstation = item['playstation'] as Map<String, dynamic>?;
          
          // Convert totalRevenue to num if it's a string
          final totalRevenueRaw = item['total_revenue'];
          final totalRevenue = totalRevenueRaw is String 
              ? num.tryParse(totalRevenueRaw) ?? 0
              : (totalRevenueRaw as num?) ?? 0;
          
          final rentalCount = item['rental_count'] ?? 0;

          final nomorTv = playstation?['nomor_tv'] ?? 'Unknown';
          final jenisPs = playstation?['jenis_ps'] ?? 'Unknown';
          final status = playstation?['status'] ?? 'unknown';

          final isAvailable = status == 'tersedia';
          final statusColor = isAvailable ? Colors.green : Colors.orange;

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                // PS Info
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.gamepad,
                          color: statusColor,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$nomorTv ($jenisPs)',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          Text(
                            isAvailable ? 'Tersedia' : 'Sedang Dimainkan',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: statusColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '$rentalCount rental',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.blue,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Revenue
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'Pendapatan: ',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      _formatCurrency(totalRevenue),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.green.shade700,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          );
        })
        .toList();
  }

  Widget _buildSummaryTable(
    BuildContext context,
    dynamic totalRevenue,
    int completedRentals,
    int activeRentals,
    List<dynamic> rentalsByPs,
  ) {
    // Convert totalRevenue to num if it's a string
    num totalRevenueNum = 0;
    if (totalRevenue is num) {
      totalRevenueNum = totalRevenue;
    } else if (totalRevenue is String) {
      totalRevenueNum = num.tryParse(totalRevenue) ?? 0;
    }
    
    final avgRevenuePerRental = completedRentals > 0
        ? totalRevenueNum / completedRentals
        : 0;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ringkasan Laporan',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _summaryRow('Total Pendapatan', _formatCurrency(totalRevenue),
                Colors.blue),
            _divider(),
            _summaryRow('Rental Selesai', _formatNumber(completedRentals),
                Colors.green),
            _divider(),
            _summaryRow('Rental Aktif', _formatNumber(activeRentals),
                Colors.orange),
            _divider(),
            _summaryRow(
              'Rata-rata per Rental',
              _formatCurrency(avgRevenuePerRental),
              Colors.purple,
            ),
            _divider(),
            _summaryRow(
              'Playstation Terdaftar',
              _formatNumber(rentalsByPs.length),
              Colors.teal,
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[700],
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Divider(color: Colors.grey[300], height: 1),
    );
  }
}
