import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:ps_rental/models/playstation.dart';
import 'package:ps_rental/providers/playstation_provider.dart';
import 'package:ps_rental/providers/rental_provider.dart';
import 'package:ps_rental/services/api_service.dart';
import 'package:ps_rental/screens/rental_form_screen.dart';
import 'package:ps_rental/screens/rental_detail_screen.dart';
import 'package:ps_rental/screens/playstation_form_screen.dart';
import 'package:ps_rental/screens/profile_screen.dart';
import 'package:ps_rental/screens/revenue_report_screen.dart';

class PlaystationDashboard extends StatefulWidget {
  const PlaystationDashboard({Key? key}) : super(key: key);

  @override
  State<PlaystationDashboard> createState() => _PlaystationDashboardState();
}

class _PlaystationDashboardState extends State<PlaystationDashboard> {
  @override
  void initState() {
    super.initState();
    print('🎮 [Dashboard] initState called');
    // Load data setelah frame pertama render dengan aman
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    print('🎮 [Dashboard] _loadData() starting');
    if (!mounted) {
      print('🎮 [Dashboard] Widget not mounted, returning');
      return;
    }

    try {
      final psProvider = context.read<PlaystationProvider>();
      final rentalProvider = context.read<RentalProvider>();

      print('🎮 [Dashboard] Fetching all playstations and rentals...');
      print('🎮 [Dashboard] BEFORE FETCH - _playstations: ${psProvider.playstations.length}');

      // Load keduanya parallel
      await Future.wait([
        psProvider.fetchAllPlaystations(),
        rentalProvider.fetchActiveRentals(),
        rentalProvider.fetchRevenueReport(),
      ]);

      print('🎮 [Dashboard] AFTER FETCH - _playstations: ${psProvider.playstations.length}');
      print('🎮 [Dashboard] Data loaded successfully');
      
      // Print setiap item di playstations
      for (int i = 0; i < psProvider.playstations.length; i++) {
        final ps = psProvider.playstations[i];
        print('    [$i] ${ps.nomor_tv} - ${ps.jenis_ps} - Rp${ps.harga_per_jam}');
      }
    } catch (e) {
      print('❌ [Dashboard] Error loading data: $e');
    }
  }

  String _formatNumber(int number) {
    return NumberFormat('#,##0', 'id_ID').format(number);
  }

  void _showRentalDetail(BuildContext context, int playstationId) async {
    // Show loading dialog
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      // Fetch current active rental untuk PS ini
      final rental = await ApiService.getCurrentRental(playstationId);

      if (mounted) {
        Navigator.pop(context); // Close loading dialog

        if (rental != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RentalDetailScreen(rental: rental),
            ),
          ).then((_) {
            context.read<PlaystationProvider>().fetchAllPlaystations();
          });
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tidak ada rental aktif untuk PS ini'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen PS Rental'),
        backgroundColor: Colors.blue[700],
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const RevenueReportScreen(),
                ),
              );
            },
            icon: const Icon(Icons.bar_chart),
            tooltip: 'Laporan Pendapatan',
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
            icon: const Icon(Icons.person),
            tooltip: 'Profil & Logout',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await context.read<PlaystationProvider>().fetchAllPlaystations();
          await context.read<RentalProvider>().fetchActiveRentals();
          await context.read<RentalProvider>().fetchRevenueReport();
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Summary Cards dengan Design Bagus
            _buildSummarySection(),
            const SizedBox(height: 24),

            // Playstation List Title
            Text(
              'Daftar Playstation',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),

            // Playstation List
            Consumer<PlaystationProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.error != null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 48,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Error: ${provider.error}',
                            style: Theme.of(context).textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (provider.playstations.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Text(
                        'Tidak ada data Playstation',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                  );
                }

                return Column(
                  children: List.generate(provider.playstations.length, (index) {
                    final ps = provider.playstations[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: _buildPlaystationCard(context, ps),
                    );
                  }),
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const PlaystationFormScreen(),
            ),
          ).then((_) {
            // Refresh data setelah kembali
            context.read<PlaystationProvider>().fetchAllPlaystations();
          });
        },
        tooltip: 'Tambah PS Baru',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSummarySection() {
    return Consumer2<PlaystationProvider, RentalProvider>(
      builder: (context, psProvider, rentalProvider, _) {
        final totalPs = psProvider.totalPlaystations;
        final tersedia = psProvider.totalAvailable;
        final sedangDimainkan = psProvider.totalInUse;

        return Column(
          children: [
            // Main Stat Card - Total PS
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
                      Icon(Icons.gamepad, color: Colors.white, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Total Playstation',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: Colors.white70,
                                    fontWeight: FontWeight.w500,
                                  ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    totalPs.toString(),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Status Row
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    context,
                    'Tersedia',
                    _formatNumber(tersedia),
                    Colors.green,
                    Icons.check_circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    context,
                    'Sedang Dimainkan',
                    _formatNumber(sedangDimainkan),
                    Colors.orange,
                    Icons.hourglass_top,
                  ),
                ),
              ],
            ),
          ],
        );
      },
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

  Widget _buildPlaystationCard(BuildContext context, Playstation ps) {
    final isAvailable = ps.isAvailable;
    final statusColor = isAvailable ? Colors.green : Colors.red;
    final statusText = isAvailable ? 'Tersedia' : 'Sedang Dimainkan';

    return GestureDetector(
      onLongPress: () {
        showModalBottomSheet(
          context: context,
          builder: (context) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit, color: Colors.blue),
                title: const Text('Edit'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          PlaystationFormScreen(playstation: ps),
                    ),
                  ).then((_) {
                    context.read<PlaystationProvider>().fetchAllPlaystations();
                  });
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Hapus'),
                onTap: () {
                  Navigator.pop(context);
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Hapus Playstation'),
                      content: Text('Hapus ${ps.nomor_tv}?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Batal'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            context
                                .read<PlaystationProvider>()
                                .deletePlaystation(ps.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '${ps.nomor_tv} berhasil dihapus',
                                ),
                                backgroundColor: Colors.green,
                              ),
                            );
                          },
                          child: const Text('Hapus'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
      onTap: () {
        if (!isAvailable) {
          // Show detail rental jika sedang dimainkan
          _showRentalDetail(context, ps.id);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: statusColor.withOpacity(0.3)),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: TV Number dan Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ps.nomor_tv,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ps.jenis_ps ?? 'Unknown',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.purple.shade700,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isAvailable ? Icons.check_circle : Icons.play_circle,
                        color: statusColor,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        statusText,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Middle: Price
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.local_offer, color: Colors.blue.shade700, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    ps.formattedPrice,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.blue.shade700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Bottom: Action Button
            SizedBox(
              width: double.infinity,
              child: isAvailable
                  ? ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                RentalFormScreen(playstation: ps),
                          ),
                        ).then((_) {
                          context
                              .read<PlaystationProvider>()
                              .fetchAllPlaystations();
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Mulai Rental'),
                    )
                  : ElevatedButton.icon(
                      onPressed: () {
                        _showRentalDetail(context, ps.id);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: const Icon(Icons.info),
                      label: const Text('Lihat Detail'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
