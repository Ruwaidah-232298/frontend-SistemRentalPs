import 'package:flutter/material.dart';
import 'package:ps_rental/models/playstation.dart';
import 'package:ps_rental/services/api_service.dart';

class RentalProvider with ChangeNotifier {
  List<Rental> _rentals = [];
  List<Rental> _activeRentals = [];
  Rental? _selectedRental;
  Rental? _currentRental;

  Map<String, dynamic>? _revenueReport;

  bool _isLoading = false;
  String? _error;

  // Getters
  List<Rental> get rentals => _rentals;
  List<Rental> get activeRentals => _activeRentals;
  Rental? get selectedRental => _selectedRental;
  Rental? get currentRental => _currentRental;
  Map<String, dynamic>? get revenueReport => _revenueReport;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Get summary stats
  int get totalRentals => _rentals.length;
  int get activeRentalCount => _activeRentals.length;
  double get totalRevenue =>
      _revenueReport?['total_revenue']?.toDouble() ?? 0.0;
  int get completedRentals =>
      _revenueReport?['total_completed_rentals']?.toInt() ?? 0;

  // ========== FETCH METHODS ==========

  Future<void> fetchAllRentals() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _rentals = await ApiService.getRentals();
      _activeRentals = _rentals.where((r) => r.isActive).toList();
      _error = null;
    } catch (e) {
      _error = e.toString();
      _rentals = [];
      _activeRentals = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchActiveRentals() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _activeRentals = await ApiService.getActiveRentals();
      _error = null;
    } catch (e) {
      _error = e.toString();
      _activeRentals = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchRentalDetail(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _selectedRental = await ApiService.getRental(id);
      if (_selectedRental?.isActive ?? false) {
        _currentRental = _selectedRental;
      }
      _error = null;
    } catch (e) {
      _error = e.toString();
      _selectedRental = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchRentalHistory(int playstationId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Can be used for detail history view
      await ApiService.getRentalHistory(playstationId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchRevenueReport() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _revenueReport = await ApiService.getRevenueReport();
      _error = null;
    } catch (e) {
      _error = e.toString();
      _revenueReport = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ========== CRUD METHODS ==========

  Future<Rental?> createRental({
    required int playstationId,
    required String namaPenyewa,
    required int durasiJam,
    String? catatan,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newRental = await ApiService.createRental(
        playstationId: playstationId,
        namaPenyewa: namaPenyewa,
        durasiJam: durasiJam,
        catatan: catatan,
      );
      _rentals.add(newRental);
      _activeRentals.add(newRental);
      _currentRental = newRental;
      _error = null;
      return newRental;
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Rental?> updateRental(
    int id, {
    int? durasiJam,
    String? catatan,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedRental = await ApiService.updateRental(
        id,
        durasiJam: durasiJam,
        catatan: catatan,
      );

      // Update in lists
      final index = _rentals.indexWhere((r) => r.id == id);
      if (index != -1) {
        _rentals[index] = updatedRental;
      }

      final activeIndex = _activeRentals.indexWhere((r) => r.id == id);
      if (activeIndex != -1) {
        _activeRentals[activeIndex] = updatedRental;
      }

      if (_selectedRental?.id == id) {
        _selectedRental = updatedRental;
      }

      if (_currentRental?.id == id) {
        _currentRental = updatedRental;
      }

      _error = null;
      return updatedRental;
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteRental(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await ApiService.deleteRental(id);
      _rentals.removeWhere((r) => r.id == id);
      _activeRentals.removeWhere((r) => r.id == id);
      if (_selectedRental?.id == id) {
        _selectedRental = null;
      }
      if (_currentRental?.id == id) {
        _currentRental = null;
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

  Future<Rental?> completeRental(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final completedRental = await ApiService.completeRental(id);

      // Remove from active rentals
      _activeRentals.removeWhere((r) => r.id == id);

      // Update in all rentals list
      final index = _rentals.indexWhere((r) => r.id == id);
      if (index != -1) {
        _rentals[index] = completedRental;
      } else {
        _rentals.add(completedRental);
      }

      if (_selectedRental?.id == id) {
        _selectedRental = completedRental;
      }

      if (_currentRental?.id == id) {
        _currentRental = null;
      }

      _error = null;
      return completedRental;
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ========== HELPER METHODS ==========

  void selectRental(Rental rental) {
    _selectedRental = rental;
    notifyListeners();
  }

  void clearSelection() {
    _selectedRental = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Calculate total for new rental
  double calculateTotal(int durasiJam, double hargaPerJam) {
    return durasiJam * hargaPerJam;
  }

  // Format currency
  String formatCurrency(double amount) {
    return 'Rp${amount.toStringAsFixed(0)}';
  }

  // Refresh all data
  Future<void> refresh() async {
    await Future.wait([
      fetchAllRentals(),
      fetchRevenueReport(),
    ]);
  }
}
