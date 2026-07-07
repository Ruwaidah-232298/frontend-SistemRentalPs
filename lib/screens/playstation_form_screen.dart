import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:ps_rental/models/playstation.dart';
import 'package:ps_rental/providers/playstation_provider.dart';

class PlaystationFormScreen extends StatefulWidget {
  final Playstation? playstation; // null = create, not null = edit

  const PlaystationFormScreen({
    Key? key,
    this.playstation,
  }) : super(key: key);

  @override
  State<PlaystationFormScreen> createState() => _PlaystationFormScreenState();
}

class _PlaystationFormScreenState extends State<PlaystationFormScreen> {
  late TextEditingController _nomorTvController;
  late TextEditingController _hargaPerJamController;
  String _jenisPsSelected = 'PS5';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nomorTvController =
        TextEditingController(text: widget.playstation?.nomor_tv ?? '');
    _hargaPerJamController = TextEditingController(
      text: widget.playstation?.harga_per_jam.toString() ?? '',
    );
    if (widget.playstation != null) {
      _jenisPsSelected = widget.playstation!.jenis_ps;
    }
  }

  @override
  void dispose() {
    _nomorTvController.dispose();
    _hargaPerJamController.dispose();
    super.dispose();
  }

  String _formatCurrency(num value) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    ).format(value);
  }

  void _save() async {
    if (_nomorTvController.text.isEmpty || _hargaPerJamController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua field harus diisi')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final provider = context.read<PlaystationProvider>();
      final harga = double.tryParse(_hargaPerJamController.text) ?? 0;

      if (widget.playstation == null) {
        // Create
        await provider.createPlaystation(
          nomorTv: _nomorTvController.text,
          jenisPs: _jenisPsSelected,
          hargaPerJam: harga,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('PS berhasil ditambahkan'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        }
      } else {
        // Update
        await provider.updatePlaystation(
          widget.playstation!.id,
          nomorTv: _nomorTvController.text,
          jenisPs: _jenisPsSelected,
          hargaPerJam: harga,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('PS berhasil diperbarui'),
              backgroundColor: Colors.green,
            ),
          );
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
    final isEdit = widget.playstation != null;
    final hargaPreview = double.tryParse(_hargaPerJamController.text) ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Playstation' : 'Tambah Playstation'),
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
              // Header Card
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
                          child: Icon(
                            isEdit ? Icons.edit : Icons.add,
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
                                isEdit
                                    ? 'Ubah Data Playstation'
                                    : 'Tambah Playstation Baru',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                isEdit
                                    ? 'Perbarui informasi playstation'
                                    : 'Tambahkan perangkat baru ke sistem',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Colors.white70,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Form Section
              Text(
                'Detail Playstation',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),

              // Nomor TV
              TextField(
                controller: _nomorTvController,
                enabled: !_isLoading,
                decoration: InputDecoration(
                  labelText: 'Nomor TV',
                  hintText: 'Contoh: TV 01',
                  prefixIcon: const Icon(Icons.tv),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.grey.withOpacity(0.05),
                ),
              ),
              const SizedBox(height: 20),

              // Jenis PS
              Text(
                'Jenis Playstation',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                children: ['PS3', 'PS4', 'PS5'].map((String value) {
                  final isSelected = _jenisPsSelected == value;
                  return FilterChip(
                    label: Text(value),
                    selected: isSelected,
                    onSelected: _isLoading
                        ? null
                        : (selected) {
                            if (selected) {
                              setState(() => _jenisPsSelected = value);
                            }
                          },
                    backgroundColor: Colors.white,
                    selectedColor: Colors.blue.shade100,
                    side: BorderSide(
                      color: isSelected
                          ? Colors.blue.shade500
                          : Colors.grey.shade300,
                      width: isSelected ? 2 : 1,
                    ),
                    labelStyle: TextStyle(
                      color: isSelected
                          ? Colors.blue.shade700
                          : Colors.grey.shade700,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Harga Per Jam
              TextField(
                controller: _hargaPerJamController,
                enabled: !_isLoading,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: (value) {
                  setState(() {}); // Trigger rebuild untuk preview harga
                },
                decoration: InputDecoration(
                  labelText: 'Harga Per Jam (Rp)',
                  hintText: 'Contoh: 50000',
                  prefixIcon: const Icon(Icons.attach_money),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.grey.withOpacity(0.05),
                  suffixText: hargaPreview > 0 ? _formatCurrency(hargaPreview) : '',
                ),
              ),
              const SizedBox(height: 24),

              // Preview Card
              if (hargaPreview > 0)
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
                        'Preview Harga',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '1 jam:',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          Text(
                            _formatCurrency(hargaPreview),
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '2 jam:',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          Text(
                            _formatCurrency(hargaPreview * 2),
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '3 jam:',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          Text(
                            _formatCurrency(hargaPreview * 3),
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade700,
                            ),
                          ),
                        ],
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
                      onPressed: _isLoading ? null : _save,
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
                          : Text(
                              isEdit ? 'Update' : 'Tambah',
                              style: const TextStyle(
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
}
