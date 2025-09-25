import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import '../services/auth_service.dart';
import '../models/pengajuan_model.dart';
import '../models/saldo_model.dart';

class ApiService {
  static const baseUrl = 'http://localhost:5000/api';

  // Ambil token dari AuthService
  Future<Map<String, String>> _getHeaders() async {
    final token = Get.find<AuthService>().token;
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ======= GET Pengajuan =========
  Future<List<Pengajuan>> fetchPengajuan() async {
    final response = await http.get(
      Uri.parse('$baseUrl/pengajuan'),
      headers: await _getHeaders(),
    );
    if (response.statusCode == 200) {
      List jsonData = json.decode(response.body);
      return jsonData.map((e) => Pengajuan.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load pengajuan');
    }
  }

  // ======= PUT Approve =========
  Future<void> approvePengajuan(int id) async {
    final response = await http.put(
      Uri.parse('$baseUrl/pengajuan/$id/approve'),
      headers: await _getHeaders(),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to approve');
    }
  }

  // ======= PUT Reject =========
  Future<void> rejectPengajuan(int id) async {
    final response = await http.put(
      Uri.parse('$baseUrl/pengajuan/$id/reject'),
      headers: await _getHeaders(),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to reject');
    }
  }

  // ======= GET Saldo by emp_id =========
  Future<List<Saldo>> fetchSaldo(int empId) async {
  try {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/saldo/$empId'),
      headers: headers,
    );
    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');
    if (response.statusCode == 200) {
      List jsonData = jsonDecode(response.body);
      return jsonData.map((e) => Saldo.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load saldo');
    }
  } catch (e) {
    print('Error fetchSaldo: $e');
    rethrow;
  }
}

  // ======= POST Submit Pengajuan Cuti =========
  Future<Map<String, dynamic>?> submitPengajuan(Map<String, dynamic> payload) async {
    final response = await http.post(
      Uri.parse('$baseUrl/pengajuan'),
      headers: await _getHeaders(),
      body: jsonEncode(payload),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body); // balikin data dari backend
    } else {
      print('Submit Pengajuan Error: ${response.body}');
      return null;
    }
  }
}
