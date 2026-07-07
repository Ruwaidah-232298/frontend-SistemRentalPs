import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:ps_rental/models/user.dart';
import 'package:ps_rental/models/playstation.dart';
import 'package:ps_rental/models/customer.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';
  static String? _token;

  static void setToken(String token) {
    _token = token;
  }

  static void clearToken() {
    _token = null;
  }

  static Map<String, String> _headers({bool requireAuth = false}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (requireAuth && _token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  // Auth Endpoints
  static Future<AuthResponse> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: _headers(),
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 201) {
        final jsonData = jsonDecode(response.body);
        
        // Register endpoint returns user data without access_token
        // Create a minimal AuthData with just the user
        final userData = jsonData['data'] as Map<String, dynamic>;
        final user = User.fromJson(userData);
        
        final authData = AuthData(
          user: user,
          accessToken: null,
          tokenType: null,
          expiresIn: null,
        );
        
        return AuthResponse(
          message: jsonData['message'] as String? ?? 'Registrasi berhasil',
          data: authData,
        );
      } else {
        throw Exception('Gagal melakukan registrasi');
      }
    } catch (e) {
      throw Exception('Kesalahan: $e');
    }
  }

  static Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      print('📤 [LOGIN] Mengirim request ke /auth/login');
      print('📤 [LOGIN] Email: $email');
      
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: _headers(),
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      print('📥 [LOGIN] Status: ${response.statusCode}');
      print('📥 [LOGIN] Response: ${response.body}');

      if (response.statusCode == 200) {
        return AuthResponse.fromJson(jsonDecode(response.body));
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Login gagal');
      }
    } catch (e) {
      print('❌ [LOGIN] Error: $e');
      throw Exception('Error login: $e');
    }
  }

  static Future<void> logout() async {
    try {
      await http.post(
        Uri.parse('$baseUrl/auth/logout'),
        headers: _headers(requireAuth: true),
      );
      clearToken();
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // ========== PLAYSTATION RENTAL SYSTEM ==========

  // Customer (Pelanggan) Endpoints
  static Future<List<Customer>> getCustomers({
    int perPage = 15,
    int page = 1,
    String? search,
    String? membership,
  }) async {
    try {
      String url = '$baseUrl/customers?per_page=$perPage&page=$page';
      if (search != null) url += '&search=$search';
      if (membership != null) url += '&membership=$membership';

      final response = await http.get(
        Uri.parse(url),
        headers: _headers(requireAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final customers = (data['data'] as List)
            .map((e) => Customer.fromJson(e))
            .toList();
        return customers;
      } else {
        throw Exception('Gagal memuat daftar pelanggan');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<Customer> getCustomer(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/customers/$id'),
        headers: _headers(requireAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Customer.fromJson(data['data']);
      } else {
        throw Exception('Gagal memuat detail pelanggan');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<Customer> createCustomer({
    required String name,
    String? phone,
    String? email,
    String? address,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/customers'),
        headers: _headers(requireAuth: true),
        body: jsonEncode({
          'name': name,
          'phone': phone,
          'email': email,
          'address': address,
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return Customer.fromJson(data['data']);
      } else {
        throw Exception('Gagal membuat pelanggan');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<Customer> updateCustomer(
    int id, {
    String? name,
    String? phone,
    String? email,
    String? address,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (name != null) body['name'] = name;
      if (phone != null) body['phone'] = phone;
      if (email != null) body['email'] = email;
      if (address != null) body['address'] = address;

      final response = await http.put(
        Uri.parse('$baseUrl/customers/$id'),
        headers: _headers(requireAuth: true),
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Customer.fromJson(data['data']);
      } else {
        throw Exception('Gagal memperbarui pelanggan');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<void> deleteCustomer(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/customers/$id'),
        headers: _headers(requireAuth: true),
      );

      if (response.statusCode != 200) {
        throw Exception('Gagal menghapus pelanggan');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<Customer> searchCustomerByPhone(String phone) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/customers/search/by-phone/$phone'),
        headers: _headers(requireAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Customer.fromJson(data['data']);
      } else if (response.statusCode == 404) {
        throw Exception('Pelanggan tidak ditemukan');
      } else {
        throw Exception('Gagal mencari pelanggan');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<List<Rental>> getCustomerRentalHistory(int customerId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/customers/$customerId/rental-history'),
        headers: _headers(requireAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final rentals = (data['data'] as List)
            .map((e) => Rental.fromJson(e))
            .toList();
        return rentals;
      } else {
        throw Exception('Gagal memuat history rental');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Playstation Endpoints
  static Future<List<Playstation>> getPlaystations() async {
    try {
      print('\n' + '='*80);
      print('🎮 [ApiService] ===== PLAYSTATION FETCH STARTED =====');
      print('🎮 [ApiService] Token set: ${_token != null ? "YES (length: ${_token!.length})" : "NO"}');
      print('🎮 [ApiService] Fetching from: $baseUrl/playstations');
      
      final response = await http.get(
        Uri.parse('$baseUrl/playstations'),
        headers: _headers(requireAuth: true),
      ).timeout(const Duration(seconds: 10));

      print('🎮 [ApiService] ===== RESPONSE RECEIVED =====');
      print('🎮 [ApiService] Response status: ${response.statusCode}');
      print('🎮 [ApiService] Response headers: ${response.headers}');
      print('🎮 [ApiService] Response body length: ${response.body.length} bytes');
      
      if (response.body.isEmpty) {
        print('🎮 [ApiService] ⚠️ WARNING: Response body is EMPTY!');
        throw Exception('Empty response body');
      }
      
      print('🎮 [ApiService] Full response body (first 500 chars):\n${response.body.substring(0, response.body.length > 500 ? 500 : response.body.length)}...');

      if (response.statusCode == 200) {
        print('🎮 [ApiService] ===== JSON PARSING =====');
        final data = jsonDecode(response.body);
        print('🎮 [ApiService] Decoded JSON top-level keys: ${data.keys.toList()}');
        print('🎮 [ApiService] "success" field: ${data['success']}');
        print('🎮 [ApiService] "message" field: ${data['message']}');
        
        if (!data.containsKey('data')) {
          print('🎮 [ApiService] ❌ ERROR: "data" key not found in response!');
          throw Exception('No data key in response');
        }
        
        final rawData = data['data'] as List;
        print('🎮 [ApiService] ===== RAW DATA ANALYSIS =====');
        print('🎮 [ApiService] Raw data array length: ${rawData.length}');
        
        if (rawData.isEmpty) {
          print('🎮 [ApiService] ⚠️ WARNING: Data array is EMPTY!');
          return [];
        }
        
        print('🎮 [ApiService] First item type: ${rawData[0].runtimeType}');
        print('🎮 [ApiService] First item keys: ${(rawData[0] as Map).keys.toList()}');
        print('🎮 [ApiService] First item harga_per_jam: ${(rawData[0] as Map)['harga_per_jam']} (type: ${(rawData[0] as Map)['harga_per_jam'].runtimeType})');
        
        print('🎮 [ApiService] ===== PARSING ITEMS =====');
        final playstations = <Playstation>[];
        for (int i = 0; i < rawData.length; i++) {
          try {
            final itemJson = rawData[i] as Map<String, dynamic>;
            print('🎮 [ApiService] Item $i: ${itemJson['nomor_tv']} - jenis_ps="${itemJson['jenis_ps']}" - Parsing...');
            
            final ps = Playstation.fromJson(itemJson);
            print('✅ [ApiService] Item $i SUCCESS: ID=${ps.id}, ${ps.nomor_tv}, jenis_ps="${ps.jenis_ps}", Price=${ps.harga_per_jam}, Status=${ps.status}');
            playstations.add(ps);
          } catch (e) {
            print('❌ [ApiService] Item $i FAILED TO PARSE');
            print('    Raw item: ${rawData[i]}');
            print('    Error: $e');
            print('    Error type: ${e.runtimeType}');
          }
        }
        
        print('🎮 [ApiService] ===== FINAL RESULTS =====');
        print('✅ [ApiService] Total items in API response: ${rawData.length}');
        print('✅ [ApiService] Successfully parsed: ${playstations.length}');
        print('✅ [ApiService] Failed to parse: ${rawData.length - playstations.length}');
        
        for (var p in playstations) {
          print('  ✓ ID ${p.id}: ${p.nomor_tv} (${p.jenis_ps}) - Rp${p.harga_per_jam} - ${p.status}');
        }
        print('='*80 + '\n');
        
        return playstations;
      } else if (response.statusCode == 401) {
        print('❌ [ApiService] ERROR: Unauthorized (401) - Token invalid or expired');
        throw Exception('Token invalid atau expired');
      } else {
        print('❌ [ApiService] ERROR: HTTP ${response.statusCode}');
        print('    Response: ${response.body}');
        throw Exception('Failed: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ [ApiService] EXCEPTION: $e');
      print('❌ [ApiService] Exception type: ${e.runtimeType}');
      print('='*80 + '\n');
      throw Exception('Error: $e');
    }
  }

  static Future<List<Playstation>> getAvailablePlaystations() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/playstations/status/tersedia'),
        headers: _headers(requireAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final playstations = (data['data'] as List)
            .map((e) => Playstation.fromJson(e))
            .toList();
        return playstations;
      } else {
        throw Exception('Failed to load available playstations');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<List<Playstation>> getInUsePlaystations() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/playstations/status/sedang-dimainkan'),
        headers: _headers(requireAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final playstations = (data['data'] as List)
            .map((e) => Playstation.fromJson(e))
            .toList();
        return playstations;
      } else {
        throw Exception('Failed to load in-use playstations');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<Playstation> getPlaystation(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/playstations/$id'),
        headers: _headers(requireAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Playstation.fromJson(data['data']);
      } else {
        throw Exception('Failed to load playstation');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<Playstation> createPlaystation({
    required String nomorTv,
    required String jenisPs,
    required double hargaPerJam,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/playstations'),
        headers: _headers(requireAuth: true),
        body: jsonEncode({
          'nomor_tv': nomorTv,
          'jenis_ps': jenisPs,
          'harga_per_jam': hargaPerJam,
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return Playstation.fromJson(data['data']);
      } else {
        throw Exception('Failed to create playstation');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<Playstation> updatePlaystation(
    int id, {
    String? nomorTv,
    String? jenisPs,
    double? hargaPerJam,
    String? status,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (nomorTv != null) body['nomor_tv'] = nomorTv;
      if (jenisPs != null) body['jenis_ps'] = jenisPs;
      if (hargaPerJam != null) body['harga_per_jam'] = hargaPerJam;
      if (status != null) body['status'] = status;

      final response = await http.put(
        Uri.parse('$baseUrl/playstations/$id'),
        headers: _headers(requireAuth: true),
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Playstation.fromJson(data['data']);
      } else {
        throw Exception('Failed to update playstation');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<void> deletePlaystation(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/playstations/$id'),
        headers: _headers(requireAuth: true),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete playstation');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Rental Endpoints
  static Future<List<Rental>> getRentals() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/rentals'),
        headers: _headers(requireAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final rentals = (data['data'] as List)
            .map((e) => Rental.fromJson(e))
            .toList();
        return rentals;
      } else {
        throw Exception('Failed to load rentals');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<List<Rental>> getActiveRentals() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/rentals/status/aktif'),
        headers: _headers(requireAuth: true),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final rentals = (data['data'] as List)
            .map((e) => Rental.fromJson(e))
            .toList();
        return rentals;
      } else {
        throw Exception('Failed: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<Rental> getRental(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/rentals/$id'),
        headers: _headers(requireAuth: true),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Rental.fromJson(data['data']);
      } else {
        throw Exception('Failed: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<Rental?> getCurrentRental(int playstationId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/rentals/playstation/$playstationId/current'),
        headers: _headers(requireAuth: true),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Rental.fromJson(data['data']);
      } else if (response.statusCode == 404) {
        return null; // Tidak ada rental aktif
      } else {
        throw Exception('Failed: ${response.statusCode}');
      }
    } catch (e) {
      return null; // Silent fail
    }
  }

  static Future<Rental> createRental({
    required int playstationId,
    required String namaPenyewa,
    required int durasiJam,
    String? catatan,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/rentals'),
        headers: _headers(requireAuth: true),
        body: jsonEncode({
          'playstation_id': playstationId,
          'nama_penyewa': namaPenyewa,
          'durasi_jam': durasiJam,
          'catatan': catatan,
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return Rental.fromJson(data['data']);
      } else {
        throw Exception('Failed to create rental');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<Rental> updateRental(
    int id, {
    int? durasiJam,
    String? catatan,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (durasiJam != null) body['durasi_jam'] = durasiJam;
      if (catatan != null) body['catatan'] = catatan;

      final response = await http.put(
        Uri.parse('$baseUrl/rentals/$id'),
        headers: _headers(requireAuth: true),
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Rental.fromJson(data['data']);
      } else {
        throw Exception('Failed to update rental');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<void> deleteRental(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/rentals/$id'),
        headers: _headers(requireAuth: true),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete rental');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<Rental> completeRental(int id) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/rentals/$id/selesaikan'),
        headers: _headers(requireAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Rental.fromJson(data['data']);
      } else {
        throw Exception('Failed to complete rental');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<List<Rental>> getRentalHistory(int playstationId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/rentals/playstation/$playstationId/history'),
        headers: _headers(requireAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final rentals = (data['data'] as List)
            .map((e) => Rental.fromJson(e))
            .toList();
        return rentals;
      } else {
        throw Exception('Failed to load rental history');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<Map<String, dynamic>> getRevenueReport() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/rentals/laporan/pendapatan'),
        headers: _headers(requireAuth: true),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'] as Map<String, dynamic>;
      } else {
        throw Exception('Failed to load revenue report');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Health Check
  static Future<bool> healthCheck() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/health'));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
