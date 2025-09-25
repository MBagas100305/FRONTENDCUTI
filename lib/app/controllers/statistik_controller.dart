// lib/app/controllers/statistik_controller.dart
import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart'; 
import '../services/auth_service.dart';
import 'package:csv/csv.dart';
import 'dart:typed_data';
import 'package:file_saver/file_saver.dart';

class DivisionLeave {
  final int idDivisi;
  final String namaDivisi;
  final int approved;
  final int pending;
  final int rejected;

  DivisionLeave({
    required this.idDivisi,
    required this.namaDivisi,
    required this.approved,
    required this.pending,
    required this.rejected,
  });

  int get total => approved + pending + rejected;
}

class StatistikController extends GetxController {
  var divisionLeaveData = <DivisionLeave>[].obs;
  var topEmployees = <String, int>{}.obs;
  var dailyStats = <String, int>{}.obs;
  var isLoading = false.obs;

Future<void> exportCsvExcel() async {
  final List<List<String>> rows = [
    ["Divisi", "Approved", "Pending", "Rejected", "Total"]
  ];

  for (var item in divisionLeaveData) {
    rows.add([
      item.namaDivisi,
      item.approved.toString(),
      item.pending.toString(),
      item.rejected.toString(),
      item.total.toString()
    ]);
  }

  // Convert list ke CSV
  String csvData = const ListToCsvConverter().convert(rows);

  // Convert CSV ke Uint8List
  final bytes = Uint8List.fromList(csvData.codeUnits);

  // Gunakan FileSaver
  await FileSaver.instance.saveFile(
    "statistik_cuti", // nama file tanpa ekstensi
    bytes,
    "csv",            // ekstensi file
    mimeType: MimeType.CSV,
  );
}
  /// Fetch data dari endpoint /api/pengajuan
  Future<void> fetchDivisionLeave() async {
    isLoading.value = true;
    try {
      final token = Get.find<AuthService>().token;
      final response = await http.get(
        Uri.parse('http://localhost:5000/api/pengajuan'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        // Hitung per divisi
        final Map<int, DivisionLeave> temp = {};
        for (var item in data) {
          final emp = item['employee'] ?? {};
          final status = (item['status'] ?? '').toString().toLowerCase();
          final int idDivisi = emp['id_divisi'] ?? -1;
          final String namaDivisi =
              (emp['divisi'] != null && emp['divisi']['nama_divisi'] != null)
                  ? emp['divisi']['nama_divisi']
                  : 'Unknown';

          if (!temp.containsKey(idDivisi)) {
            temp[idDivisi] = DivisionLeave(
              idDivisi: idDivisi,
              namaDivisi: namaDivisi,
              approved: 0,
              pending: 0,
              rejected: 0,
            );
          }

          final current = temp[idDivisi]!;

          switch (status) {
            case 'approved':
            case 'disetujui':
              temp[idDivisi] = DivisionLeave(
                idDivisi: idDivisi,
                namaDivisi: namaDivisi,
                approved: current.approved + 1,
                pending: current.pending,
                rejected: current.rejected,
              );
              break;
            case 'pending':
            case 'menunggu':
              temp[idDivisi] = DivisionLeave(
                idDivisi: idDivisi,
                namaDivisi: namaDivisi,
                approved: current.approved,
                pending: current.pending + 1,
                rejected: current.rejected,
              );
              break;
            case 'rejected':
            case 'ditolak':
              temp[idDivisi] = DivisionLeave(
                idDivisi: idDivisi,
                namaDivisi: namaDivisi,
                approved: current.approved,
                pending: current.pending,
                rejected: current.rejected + 1,
              );
              break;
          }
        }

        divisionLeaveData
          ..clear()
          ..addAll(temp.values.toList()
            ..sort((a, b) => b.total.compareTo(a.total)));

        // Hitung top employees
        calculateTopEmployees(data);

        // Hitung tren harian
        calculateDailyStats(data);
      } else {
        print('❌ Failed to fetch pengajuan, status: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching pengajuan: $e');
    } finally {
      isLoading.value = false;
    }
  }

    void calculateTopEmployees(List<dynamic> data) {
    final Map<String, int> temp = {};
    for (var item in data) {
      final emp = item['employee'] ?? {};
      final String nama = emp['nama'] ?? 'Unknown';
      temp[nama] = (temp[nama] ?? 0) + 1;
    }

    // Urutkan berdasarkan jumlah pengajuan (descending)
    final sorted = temp.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Simpan ke observable dengan urutan yang benar
    topEmployees
      ..clear()
      ..addEntries(sorted);
  }

  void calculateDailyStats(List<dynamic> data) {
    final Map<String, int> temp = {};
    for (var item in data) {
      final raw = item['tanggal_pengajuan']?.toString() ?? '';
      if (raw.isNotEmpty) {
        try {
          final date = DateTime.parse(raw);
          final tanggal = DateFormat('yyyy-MM-dd').format(date); // ✅ normalisasi
          temp[tanggal] = (temp[tanggal] ?? 0) + 1;
        } catch (e) {
          print("❌ Gagal parse tanggal: $raw");
        }
      }
    }
    print("✅ dailyStats: $temp"); // debug log
    dailyStats.value = temp;
  }

  /// Getter total seluruh divisi
  int get totalApproved =>
      divisionLeaveData.fold(0, (sum, item) => sum + item.approved);

  int get totalPending =>
      divisionLeaveData.fold(0, (sum, item) => sum + item.pending);

  int get totalRejected =>
      divisionLeaveData.fold(0, (sum, item) => sum + item.rejected);

  // =========================
  // ALIAS BIAR KOMPATIBEL
  // =========================
  Map<String, int> get trenHarian => dailyStats;

  Map<String, int> get topPengaju => topEmployees;

  Map<String, int> get statusStats => {
        'approved': totalApproved,
        'pending': totalPending,
        'rejected': totalRejected,
      };

  Future<void> fetchAllStats() => fetchDivisionLeave();
}
