import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:ps_rental/models/playstation.dart';
import 'package:ps_rental/providers/rental_provider.dart';
import 'package:ps_rental/providers/playstation_provider.dart';

class RentalFormScreen extends StatefulWidget {
  final Playstation playstation;

  const RentalFormScreen({
    Key? key,
    required this.playstation,
  }) : super(key: key);

  @override
  State<RentalFormScreen> createState() => _RentalFormScreenState();
}

class _RentalFormScreenState extends State<RentalFormScreen> {
  late TextEditingController _namaPenyewaController;
  late TextEditingController _durasiJamController;
  late TextEditingController _catatanController;

  int _durasiJam = 1;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _namaPenyewaController = TextEditingController();
    _durasiJamController = TextEditingController(text: '1');
    _catatanController = TextEditingController();
  }

  @override
  void dispose() {
    _namaPenyewaController.dispose();
    _durasiJamController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  String _formatCurrency(num value) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    ).format(value);
  }

  void _createRental() async {
    if (_namaPenyewaController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama penyewa tidak boleh kosong')),
      );
      return;
    }

    if (_durasiJam < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Durasi minimal 1 jam')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final rentalProvider = context.read<RentalProvider>();
      final playstationProvider = context.read<PlaystationProvider>();

      final rental = await rentalProvider.createRental(
        playstationId: widget.playstation.id,
        namaPenyewa: _namaPenyewaController.text,
        durasiJam: _durasiJam,
        catatan: _catatanController.text.isNotEmpty
            ? _catatanController.text
            : null,
      );

      if (mounted) {
        if (rental != null) {
          // Refresh playstation data
          await playstationProvider.fetchAllPlaystations();

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Rental berhasil dibuat untuk ${widget.playstation.nomor_tv}',
              ),
              backgroundColor: Colors.green,
            ),
          );

          // Navigate back to dashboard
          Navigator.pop(context);
        }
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
    final totalBayar = _durasiJam * widget.playstation.harga_per_jam;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mulai Sewa'),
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
              // Playstation Info Card - Gradient Style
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
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.gamepad,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.playstation.nomor_tv,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.playstation.jenis_ps,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: Colors.white70,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        widget.playstation.formattedPrice,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Form Section
              Text(
                'Data Penyewa',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),

              // Nama Penyewa
              TextField(
                controller: _namaPenyewaController,
                enabled: !_isLoading,
                decoration: InputDecoration(
                  labelText: 'Nama Penyewa',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.grey.withOpacity(0.05),
                ),
              ),
              const SizedBox(height: 16),

              // Durasi Jam
              TextField(
                controller: _durasiJamController,
                enabled: !_isLoading,
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  setState(() {
                    _durasiJam = int.tryParse(value) ?? 1;
                  });
                },
                decoration: InputDecoration(
                  labelText: 'Durasi (jam)',
                  prefixIcon: const Icon(Icons.timer),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.grey.withOpacity(0.05),
                ),
              ),
              const SizedBox(height: 16),

              // Catatan
              TextField(
                controller: _catatanController,
                enabled: !_isLoading,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Catatan (opsional)',
                  prefixIcon: const Icon(Icons.note),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.grey.withOpacity(0.05),
                ),
              ),
              const SizedBox(height: 28),

              // Calculation Summary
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ringkasan Perhitungan',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    _buildCalculationRow('Durasi:', '$_durasiJam jam'),
                    const SizedBox(height: 8),
                    _buildCalculationRow(
                      'Harga/jam:',
                      widget.playstation.formattedPrice,
                    ),
                    const Divider(height: 16),
                    _buildCalculationRow(
                      'Total Bayar:',
                      _formatCurrency(totalBayar),
                      isTotal: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isLoading ? null : () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _createRental,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 12),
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
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text(
                              'Mulai Sewa',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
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
                fontWeight: isTotal ? FontWeight.w500 : FontWeight.normal,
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
