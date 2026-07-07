import 'package:flutter/material.dart';
import 'package:ps_rental/models/playstation.dart';
import 'package:ps_rental/services/api_service.dart';

class PlaystationProvider with ChangeNotifier {
  List<Playstation> _playstations = [];
  List<Playstation> _availablePlaystations = [];
  List<Playstation> _inUsePlaystations = [];
  Playstation? _selectedPlaystation;

  bool _isLoading = false;
  String? _error;

  // Getters
  List<Playstation> get playstations => _playstations;
  List<Playstation> get availablePlaystations => _availablePlaystations;
  List<Playstation> get inUsePlaystations => _inUsePlaystations;
  Playstation? get selectedPlaystation => _selectedPlaystation;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Get summary stats
  int get totalPlaystations => _playstations.length;
  int get totalAvailable => _availablePlaystations.length;
  int get totalInUse => _inUsePlaystations.length;

  // ========== FETCH METHODS ==========

  Future<void> fetchAllPlaystations() async {
    print('\n' + '='*80);
    print('🎮 [Provider] ===== MULAI FETCH ALL PLAYSTATIONS =====');
    _isLoading = true;
    _error = null;
    notifyListeners(); // Notify awal untuk show loading spinner

    try {
      print('🎮 [Provider] Memanggil ApiService.getPlaystations()...');
      final apiData = await ApiService.getPlaystations();
      
      print('🎮 [Provider] ===== DATA API DITERIMA =====');
      print('🎮 [Provider] API mengembalikan ${apiData.length} PS');
      
      // Log detail setiap item termasuk jenis_ps
      for (int i = 0; i < apiData.length; i++) {
        final p = apiData[i];
        print('🎮 [Provider] Item $i: nomor_tv="${p.nomor_tv}", jenis_ps="${p.jenis_ps}", harga=${p.harga_per_jam}, status="${p.status}"');
      }
      
      print('🎮 [Provider] ===== MEMFILTER DATA =====');
      _playstations = apiData;
      print('🎮 [Provider] _playstations diset ke: ${_playstations.length} items');
      
      _availablePlaystations =
          _playstations.where((p) => p.isAvailable).toList();
      print('🎮 [Provider] _availablePlaystations: ${_availablePlaystations.length} items');
      for (var p in _availablePlaystations) {
        print('   ✓ Tersedia: ${p.nomor_tv} (${p.jenis_ps})');
      }
      
      _inUsePlaystations =
          _playstations.where((p) => p.isInUse).toList();
      print('🎮 [Provider] _inUsePlaystations: ${_inUsePlaystations.length} items');
      for (var p in _inUsePlaystations) {
        print('   ✓ Sedang Dimainkan: ${p.nomor_tv} (${p.jenis_ps})');
      }
      
      print('🎮 [Provider] ===== RINGKASAN =====');
      print('✅ [Provider] Total: ${_playstations.length}, Tersedia: ${_availablePlaystations.length}, Sedang Dimainkan: ${_inUsePlaystations.length}');
      _error = null;
    } catch (e) {
      print('❌ [Provider] Error saat fetch: $e');
      print('❌ [Provider] Tipe error: ${e.runtimeType}');
      _error = e.toString();
      _playstations = [];
      _availablePlaystations = [];
      _inUsePlaystations = [];
    } finally {
      _isLoading = false;
      print('🎮 [Provider] isLoading = false, memberitahu listeners...');
      print('='*80 + '\n');
      notifyListeners(); // Notify akhir untuk show data atau error
    }
  }

  Future<void> fetchAvailablePlaystations() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _availablePlaystations = await ApiService.getAvailablePlaystations();
      _error = null;
    } catch (e) {
      _error = e.toString();
      _availablePlaystations = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchInUsePlaystations() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _inUsePlaystations = await ApiService.getInUsePlaystations();
      _error = null;
    } catch (e) {
      _error = e.toString();
      _inUsePlaystations = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchPlaystationDetail(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _selectedPlaystation = await ApiService.getPlaystation(id);
      _error = null;
    } catch (e) {
      _error = e.toString();
      _selectedPlaystation = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ========== CRUD METHODS ==========

  Future<Playstation?> createPlaystation({
    required String nomorTv,
    required String jenisPs,
    required double hargaPerJam,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newPlaystation = await ApiService.createPlaystation(
        nomorTv: nomorTv,
        jenisPs: jenisPs,
        hargaPerJam: hargaPerJam,
      );
      _playstations.add(newPlaystation);
      _error = null;
      await fetchAllPlaystations(); // Refresh data
      return newPlaystation;
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Playstation?> updatePlaystation(
    int id, {
    String? nomorTv,
    String? jenisPs,
    double? hargaPerJam,
    String? status,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedPlaystation = await ApiService.updatePlaystation(
        id,
        nomorTv: nomorTv,
        jenisPs: jenisPs,
        hargaPerJam: hargaPerJam,
        status: status,
      );

      // Update in list
      final index = _playstations.indexWhere((p) => p.id == id);
      if (index != -1) {
        _playstations[index] = updatedPlaystation;
      }

      // Refresh categorized lists
      _availablePlaystations =
          _playstations.where((p) => p.isAvailable).toList();
      _inUsePlaystations =
          _playstations.where((p) => p.isInUse).toList();

      if (_selectedPlaystation?.id == id) {
        _selectedPlaystation = updatedPlaystation;
      }

      _error = null;
      return updatedPlaystation;
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deletePlaystation(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await ApiService.deletePlaystation(id);
      _playstations.removeWhere((p) => p.id == id);
      _availablePlaystations.removeWhere((p) => p.id == id);
      _inUsePlaystations.removeWhere((p) => p.id == id);
      if (_selectedPlaystation?.id == id) {
        _selectedPlaystation = null;
      }
      _error = null;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ========== HELPER METHODS ==========

  void selectPlaystation(Playstation playstation) {
    _selectedPlaystation = playstation;
    notifyListeners();
  }

  void clearSelection() {
    _selectedPlaystation = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Refresh data
  Future<void> refresh() async {
    await fetchAllPlaystations();
  }
}
