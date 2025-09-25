import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import '../../routes/app_routes.dart';

class User {
  final int empId;
  final String nama;
  final String nip;
  final String role;
  final String? jabatan;
  final String? divisi;

  User({
    required this.empId,
    required this.nama,
    required this.nip,
    required this.role,
    this.jabatan,
    this.divisi,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      empId: json['emp_id'] ?? 0,
      nama: json['nama'] ?? '',
      nip: json['nip'] ?? '',
      role: json['role'] ?? '',
      jabatan: json['jabatan'],
      divisi: json['divisi'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'emp_id': empId,
      'nama': nama,
      'nip': nip,
      'role': role,
      'jabatan': jabatan,
      'divisi': divisi,
    };
  }
}

class AuthService extends GetxService {
  final GetStorage _box = GetStorage();

  final Rxn<User> _user = Rxn<User>();
  final RxBool _isLoggedIn = false.obs;

  User? get user => _user.value;
  bool get isLoggedIn => _isLoggedIn.value;
  bool get isAdmin => _user.value?.role == 'admin';
  bool get isPengaju => _user.value?.role == 'pengaju';

  // ============================
  // Load token & user dari storage
  // ============================
  Future<void> loadAuthData() async {
    final token = _box.read('jwt_token');
    final savedUser = _box.read('user_data');

    _isLoggedIn.value = token != null && token.isNotEmpty;
    if (savedUser != null) {
      _user.value = User.fromJson(Map<String, dynamic>.from(savedUser));
    }
  }

  // ============================
  // Simpan token & user ke storage
  // ============================
  Future<void> saveAuthData(
      String token, Map<String, dynamic> userJson, String role) async {
    final userDataWithRole = Map<String, dynamic>.from(userJson);
    userDataWithRole['role'] = role;

    await _box.write('jwt_token', token);
    await _box.write('user_data', userDataWithRole);
    _user.value = User.fromJson(userDataWithRole);
    _isLoggedIn.value = true;
  }

  // ============================
  // Hapus semua auth data
  // ============================
  Future<void> clearAuthData() async {
    await _box.erase(); // hapus semua storage
    _user.value = null;
    _isLoggedIn.value = false;
  }

  // ============================
  // Logout / Restart app
  // ============================
  Future<void> logout() async {
    await clearAuthData();
    Get.offAllNamed(AppRoutes.LOGIN); // paksa semua route ke login
  }

  // ============================
  // Login API
  // ============================
  Future<String?> login({
    required String nip,
    required String password,
  }) async {
    final url = Uri.parse('http://localhost:5000/api/login');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'nip': nip, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['token'];
        final userJson = data['user'];
        final role = data['role'];

        if (token != null && userJson != null && role != null) {
          await saveAuthData(token, Map<String, dynamic>.from(userJson), role);
          return token;
        }
      }
      return null;
    } catch (e) {
      print('Login error: $e');
      return null;
    }
  }

  String? get token => _box.read('jwt_token');
}
