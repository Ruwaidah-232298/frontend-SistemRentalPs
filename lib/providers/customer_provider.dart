import 'package:flutter/material.dart';
import 'package:ps_rental/models/customer.dart';
import 'package:ps_rental/models/playstation.dart';
import 'package:ps_rental/services/api_service.dart';

class CustomerProvider with ChangeNotifier {
  List<Customer> _customers = [];
  Customer? _selectedCustomer;
  List<Rental> _customerRentalHistory = [];

  bool _isLoading = false;
  String? _error;

  // Getters
  List<Customer> get customers => _customers;
  Customer? get selectedCustomer => _selectedCustomer;
  List<Rental> get customerRentalHistory => _customerRentalHistory;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Get summary stats
  int get totalCustomers => _customers.length;

  // ========== FETCH METHODS ==========

  Future<void> fetchAllCustomers({
    int perPage = 15,
    String? search,
    String? membership,
  }) async {
    print('\n' + '='*80);
    print('👥 [CustomerProvider] ===== FETCH ALL CUSTOMERS =====');
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('👥 [CustomerProvider] Memanggil ApiService.getCustomers()...');
      final apiData = await ApiService.getCustomers(
        perPage: perPage,
        search: search,
        membership: membership,
      );
      
      print('👥 [CustomerProvider] ===== DATA API DITERIMA =====');
      print('👥 [CustomerProvider] API mengembalikan ${apiData.length} customers');
      
      for (int i = 0; i < apiData.length; i++) {
        final c = apiData[i];
        print('👥 [CustomerProvider] Item $i: name="${c.name}", phone="${c.phone}", membership="${c.membershipLevel}"');
      }
      
      _customers = apiData;
      print('✅ [CustomerProvider] Total customers: ${_customers.length}');
      _error = null;
    } catch (e) {
      print('❌ [CustomerProvider] Error saat fetch: $e');
      _error = e.toString();
      _customers = [];
    } finally {
      _isLoading = false;
      print('='*80 + '\n');
      notifyListeners();
    }
  }

  Future<void> fetchCustomerDetail(int customerId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _selectedCustomer = await ApiService.getCustomer(customerId);
      
      // Fetch rental history sekaligus
      await fetchCustomerRentalHistory(customerId);
      
      _error = null;
    } catch (e) {
      print('❌ [CustomerProvider] Error: $e');
      _error = e.toString();
      _selectedCustomer = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchCustomerRentalHistory(int customerId) async {
    try {
      _customerRentalHistory = await ApiService.getCustomerRentalHistory(customerId);
      notifyListeners();
    } catch (e) {
      print('❌ [CustomerProvider] Error fetching rental history: $e');
      _customerRentalHistory = [];
    }
  }

  // ========== CRUD METHODS ==========

  Future<Customer?> createCustomer({
    required String name,
    String? phone,
    String? email,
    String? address,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newCustomer = await ApiService.createCustomer(
        name: name,
        phone: phone,
        email: email,
        address: address,
      );
      _customers.add(newCustomer);
      _error = null;
      await fetchAllCustomers(); // Refresh data
      return newCustomer;
    } catch (e) {
      print('❌ [CustomerProvider] Error: $e');
      _error = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Customer?> updateCustomer(
    int id, {
    String? name,
    String? phone,
    String? email,
    String? address,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedCustomer = await ApiService.updateCustomer(
        id,
        name: name,
        phone: phone,
        email: email,
        address: address,
      );

      // Update in list
      final index = _customers.indexWhere((c) => c.id == id);
      if (index != -1) {
        _customers[index] = updatedCustomer;
      }

      if (_selectedCustomer?.id == id) {
        _selectedCustomer = updatedCustomer;
      }

      _error = null;
      return updatedCustomer;
    } catch (e) {
      print('❌ [CustomerProvider] Error: $e');
      _error = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteCustomer(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await ApiService.deleteCustomer(id);
      _customers.removeWhere((c) => c.id == id);
      if (_selectedCustomer?.id == id) {
        _selectedCustomer = null;
      }
      _error = null;
      return true;
    } catch (e) {
      print('❌ [CustomerProvider] Error: $e');
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Customer?> searchCustomerByPhone(String phone) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final customer = await ApiService.searchCustomerByPhone(phone);
      _selectedCustomer = customer;
      _error = null;
      return customer;
    } catch (e) {
      print('❌ [CustomerProvider] Error: $e');
      _error = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ========== HELPER METHODS ==========

  void selectCustomer(Customer customer) {
    _selectedCustomer = customer;
    notifyListeners();
  }

  void clearSelection() {
    _selectedCustomer = null;
    _customerRentalHistory = [];
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Refresh data
  Future<void> refresh() async {
    await fetchAllCustomers();
  }
}
