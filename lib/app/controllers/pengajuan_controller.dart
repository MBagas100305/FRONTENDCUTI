import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../models/pengajuan_model.dart';
import '../services/api_services.dart';

class PengajuanController extends GetxController {
  var pengajuanList = <Pengajuan>[].obs;
  var isLoading = true.obs;
  final ApiService apiService = ApiService();

  // Data sementara untuk form
  var selectedDate = Rxn<DateTime>();
  var selectedLeaveType = ''.obs;
  var alasanCuti = ''.obs;

  @override
  void onInit() {
    fetchPengajuan();
    super.onInit();
  }

  // ============================
  // Ambil list pengajuan dari backend
  // ============================
  void fetchPengajuan() async {
    try {
      isLoading(true);
      var data = await apiService.fetchPengajuan();
      pengajuanList.assignAll(data);
    } finally {
      isLoading(false);
    }
  }

  // ============================
  // Approve / Reject
  // ============================
  void approve(int id) async {
    await apiService.approvePengajuan(id);
    fetchPengajuan();
  }

  void reject(int id) async {
    await apiService.rejectPengajuan(id);
    fetchPengajuan();
  }

  // ============================
  // Submit cuti sesuai backend
  // ============================
  Future<bool> submitPengajuan({required int empId, required int idJenisCuti}) async {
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
    "tanggal_mulai": DateFormat('yyyy-MM-dd').format(selectedDate.value!),
    "tanggal_selesai": DateFormat('yyyy-MM-dd').format(selectedDate.value!),
    "alasan": alasanCuti.value,
    "status": "pending"
  };

  try {
    final result = await apiService.submitPengajuan(payload);
    if (result != null) {
      Get.snackbar('Sukses', 'Pengajuan cuti berhasil',
          snackPosition: SnackPosition.BOTTOM);
      clearForm();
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

  // ============================
  // Reset form
  // ============================
  void clearForm() {
    selectedDate.value = null;
    selectedLeaveType.value = '';
    alasanCuti.value = '';
  }
}
