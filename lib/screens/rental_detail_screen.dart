import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:ps_rental/models/playstation.dart';
import 'package:ps_rental/providers/rental_provider.dart';
import 'package:ps_rental/providers/playstation_provider.dart';

class RentalDetailScreen extends StatefulWidget {
  final Rental rental;

  const RentalDetailScreen({
    Key? key,
    required this.rental,
  }) : super(key: key);

  @override
  State<RentalDetailScreen> createState() => _RentalDetailScreenState();
}

class _RentalDetailScreenState extends State<RentalDetailScreen> {
  late TextEditingController _durasiJamController;
  bool _isLoading = false;
  bool _isEditing = false;
  Rental? _rental;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _durasiJamController =
        TextEditingController(text: widget.rental.durasi_jam.toString());
    
    // Load detail rental dari API
    _loadRentalDetail();
  }

  Future<void> _loadRentalDetail() async {
    try {
      final rentalProvider = context.read<RentalProvider>();
      await rentalProvider.fetchRentalDetail(widget.rental.id);
      
      if (mounted && rentalProvider.selectedRental != null) {
        setState(() {
          _rental = rentalProvider.selectedRental;
          _durasiJamController.text = _rental!.durasi_jam.toString();
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadError = e.toString();
        });
      }
    }
  }

  @override
  void dispose() {
    _durasiJamController.dispose();
    super.dispose();
  }

  String _formatCurrency(num value) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    ).format(value);
  }

  void _updateDurasi() async {
    final newDurasi = int.tryParse(_durasiJamController.text);

    if (newDurasi == null || newDurasi < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Durasi minimal 1 jam')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final rentalProvider = context.read<RentalProvider>();

      final updatedRental = await rentalProvider.updateRental(
        widget.rental.id,
        durasiJam: newDurasi,
      );

      if (mounted) {
        // Update local _rental dengan data terbaru
        if (updatedRental != null) {
          setState(() {
            _rental = updatedRental;
            _isEditing = false;
          });
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Durasi berhasil diperbarui'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _completeRental() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Selesaikan Rental'),
        content: const Text(
          'Apakah Anda yakin ingin menyelesaikan rental ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ya, Selesaikan'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);

    try {
      final rentalProvider = context.read<RentalProvider>();
      final playstationProvider = context.read<PlaystationProvider>();

      await rentalProvider.completeRental(widget.rental.id);

      if (mounted) {
        // Refresh playstation data
        await playstationProvider.fetchAllPlaystations();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Rental berhasil diselesaikan'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<RentalProvider>(
      builder: (context, rentalProvider, _) {
        // Use updated rental dari provider, fallback ke passed rental
        final rental = _rental ?? rentalProvider.selectedRental ?? widget.rental;
        final totalBayar = rental.total_bayar;

        // Show loading state jika data sedang di-load
        if (_rental == null && _loadError == null) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Detail Rental'),
              backgroundColor: Colors.blue[700],
            ),
            body: const Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // Show error state
        if (_loadError != null) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Detail Rental'),
              backgroundColor: Colors.blue[700],
            ),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 48),
                  const SizedBox(height: 16),
                  Text('Error: $_loadError'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadRentalDetail,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Detail Rental'),
            centerTitle: true,
            backgroundColor: Colors.blue.shade700,
            elevation: 0,
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: rental.isActive
                          ? Colors.green.withOpacity(0.15)
                          : Colors.grey.withOpacity(0.15),
                      border: Border.all(
                        color: rental.isActive
                            ? Colors.green.withOpacity(0.3)
                            : Colors.grey.withOpacity(0.3),
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          rental.isActive ? Icons.play_circle : Icons.check_circle,
                          color:
                              rental.isActive ? Colors.green : Colors.grey,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          rental.isActive ? 'Sedang Berlangsung' : 'Selesai',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color:
                                rental.isActive ? Colors.green : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Rental Info Section
                  Text(
                    'Informasi Rental',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInfoRow('👤 Penyewa:', rental.nama_penyewa),
                        const Divider(height: 16),
                        _buildInfoRow(
                          '🎮 Playstation:',
                          'TV ${rental.playstation_id}',
                        ),
                        const Divider(height: 16),
                        _buildInfoRow(
                          '⏱️ Waktu Mulai:',
                          rental.waktu_mulai?.toString().split('.').first ?? '-',
                        ),
                        if (rental.waktu_selesai != null) ...[
                          const Divider(height: 16),
                          _buildInfoRow(
                            '✓ Waktu Selesai:',
                            rental.waktu_selesai
                                .toString()
                                .split('.')
                                .first,
                          ),
                        ],
                        if (rental.catatan != null &&
                            rental.catatan!.isNotEmpty) ...[
                          const Divider(height: 16),
                          _buildInfoRow(
                            '📝 Catatan:',
                            rental.catatan ?? '-',
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Duration & Calculation
                  Text(
                    'Durasi & Perhitungan',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      border: Border.all(
                        color: Colors.green.withOpacity(0.3),
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        if (_isEditing)
                          TextField(
                            controller: _durasiJamController,
                            enabled: !_isLoading,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Durasi (jam)',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                          )
                        else
                          _buildCalculationRow('Durasi:', '${rental.durasi_jam} jam'),
                        const SizedBox(height: 12),
                        const Divider(),
                        const SizedBox(height: 12),
                        _buildCalculationRow(
                          'Total Bayar:',
                          _formatCurrency(totalBayar),
                          isTotal: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Action Buttons
                  if (rental.isActive)
                    Column(
                      children: [
                        if (!_isEditing)
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _isLoading
                                  ? null
                                  : () => setState(() => _isEditing = true),
                              icon: const Icon(Icons.edit),
                              label: const Text('Ubah Durasi'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          )
                        else
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: _isLoading
                                      ? null
                                      : () => setState(() => _isEditing = false),
                                  style: OutlinedButton.styleFrom(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 12),
                                  ),
                                  child: const Text('Batal'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : _updateDurasi,
                                  style: ElevatedButton.styleFrom(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: _isLoading
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Text('Simpan'),
                                ),
                              ),
                            ],
                          ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _isLoading ? null : _completeRental,
                            icon: const Icon(Icons.check),
                            label: const Text('Selesaikan & Bayar'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          border: Border.all(
                            color: Colors.green.withOpacity(0.3),
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.check_circle,
                              color: Colors.green,
                              size: 48,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Rental Sudah Selesai',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Total pembayaran: ${_formatCurrency(totalBayar)}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(
    String label,
    String value, {
    TextStyle? valueStyle,
  }) {
    return Row(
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
          style: valueStyle ??
              Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
          textAlign: TextAlign.end,
        ),
      ],
    );
  }

  Widget _buildCalculationRow(String label, String value,
      {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[700],
                fontWeight: isTotal ? FontWeight.w600 : FontWeight.normal,
              ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: isTotal ? Colors.green.shade700 : Colors.black,
                fontSize: isTotal ? 16 : 14,
              ),
        ),
      ],
    );
  }
}
