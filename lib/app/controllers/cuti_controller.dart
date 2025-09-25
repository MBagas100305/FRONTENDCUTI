// lib/app/controllers/cuti_controller.dart
import 'dart:convert';
import 'package:get/get.dart';
import '../models/saldo_model.dart';
import '../services/api_services.dart';
import '../services/auth_service.dart';

class CutiController extends GetxController {
  var isLoading = true.obs;

  // Saldo cuti karyawan
  var saldoList = <Saldo>[].obs;

  // Stepper progress
  var currentStep = 1.obs;

  // Data cuti
  var selectedLeaveType = ''.obs; // Jenis cuti
  var selectedDate = Rxn<DateTime>(); // Tanggal cuti
  var dayName = ''.obs; // Nama hari
  var workTimeInfo = ''.obs; // Jam kerja
  var halfDayStart = ''.obs;
  var halfDayEnd = ''.obs;
  var totalCuti = 0.0.obs;

  // Alasan cuti
  var alasanCuti = ''.obs;

  final ApiService apiService = ApiService();
  final AuthService authService = Get.find();

  @override
  void onInit() {
    super.onInit();
    final userEmpId = authService.user?.empId;
    if (userEmpId != null) {
      fetchSaldo(userEmpId); // otomatis dari user login
    }
  }

  void fetchSaldo(int empId) async {
    try {
      isLoading(true);
      var data = await apiService.fetchSaldo(empId);
      saldoList.assignAll(data);
    } catch (e) {
      print("Failed to fetch saldo: $e");
    } finally {
      isLoading(false);
    }
  }

  void selectLeaveType(String type) {
    selectedLeaveType.value = type;
    currentStep.value = 2;
  }

  void selectDate(DateTime date) {
    selectedDate.value = date;
    dayName.value = date.weekday.toString(); // atau format 'EEEE' jika pakai intl
    halfDayStart.value = '';
    halfDayEnd.value = '';
    workTimeInfo.value = '08:00-16:30';
  }

  void setHalfDay({required String start, required String end}) {
    halfDayStart.value = start;
    halfDayEnd.value = end;
    calculateTotalCuti();
    updateWorkTime();
  }

  void calculateTotalCuti() {
    if (halfDayStart.value == 'Setengah Hari Awal' &&
        halfDayEnd.value == 'Setengah Hari Akhir') {
      totalCuti.value = 1.0;
    } else if (halfDayStart.value.isNotEmpty &&
        halfDayStart.value == halfDayEnd.value) {
      totalCuti.value = 0.5;
    } else {
      totalCuti.value = 0.0;
    }
  }

  void updateWorkTime() {
    String start = '';
    String end = '';

    if (halfDayStart.value == 'Setengah Hari Awal') start = '08:00';
    if (halfDayStart.value == 'Setengah Hari Akhir') start = '13:00';

    if (halfDayEnd.value == 'Setengah Hari Awal') end = '12:00';
    if (halfDayEnd.value == 'Setengah Hari Akhir') end = '16:30';

    if (start.isNotEmpty && end.isNotEmpty) {
      workTimeInfo.value = '$start-$end';
    } else if (halfDayStart.value.isNotEmpty && halfDayEnd.value.isNotEmpty) {
      workTimeInfo.value = 'Setengah Hari';
    } else {
      workTimeInfo.value = '08:00-16:30';
    }
  }

  void clearCutiData() {
    selectedDate.value = null;
    dayName.value = '';
    workTimeInfo.value = '';
    halfDayStart.value = '';
    halfDayEnd.value = '';
    totalCuti.value = 0.0;
    alasanCuti.value = '';
    currentStep.value = 1;
    selectedLeaveType.value = '';
  }

  /// =============================
  /// Submit pengajuan cuti otomatis pakai user.empId
  /// =============================
  Future<bool> submitPengajuan({required int idJenisCuti}) async {
    final empId = authService.user?.empId;

    if (empId == null) {
      Get.snackbar('Error', 'User belum login',
          snackPosition: SnackPosition.BOTTOM);
      return false;
    }

    if (selectedDate.value == null ||
        selectedLeaveType.value.isEmpty ||
        alasanCuti.value.isEmpty) {
      Get.snackbar('Error', 'Lengkapi semua data cuti terlebih dahulu',
          snackPosition: SnackPosition.BOTTOM);
      return false;
    }

    final payload = {
      "emp_id": empId,
      "id_jenis_cuti": idJenisCuti,
      "tanggal_mulai": selectedDate.value!.toIso8601String(),
      "tanggal_selesai": selectedDate.value!.toIso8601String(),
      "alasan": alasanCuti.value,
    };

    try {
      final result = await apiService.submitPengajuan(payload);
      if (result != null) {
        Get.snackbar('Sukses', 'Pengajuan cuti berhasil',
            snackPosition: SnackPosition.BOTTOM);
        clearCutiData();
        return true;
      } else {
        Get.snackbar('Error', 'Gagal submit cuti',
            snackPosition: SnackPosition.BOTTOM);
        return false;
      }
    } catch (e) {
      Get.snackbar('Error', 'Tidak bisa terhubung ke server',
          snackPosition: SnackPosition.BOTTOM);
      return false;
    }
  }
}
