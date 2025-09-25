// lib/app/pages/cuti_summary_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/cuti_controller.dart';
import '../services/auth_service.dart';
import '../models/saldo_model.dart';

class CutiSummaryPage extends StatelessWidget {
  final CutiController controller = Get.find();
  final AuthService authService = Get.find();

  CutiSummaryPage({super.key});

  // ===== Helpers =====
  String _formatDate(DateTime? d) {
    if (d == null) return '-';
    return DateFormat('dd MMM yyyy').format(d);
  }

  String _formatTotal(double v) {
    return v == v.roundToDouble() ? '${v.toInt()} Hari' : '$v Hari';
  }

  Card _buildCard({required Widget child}) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: child,
      ),
    );
  }

  // ===== Widgets =====
  Widget _buildStepper() {
    return Obx(() {
      final step = controller.currentStep.value;

      Widget buildCircle(int number, bool active, bool done) {
        return CircleAvatar(
          radius: 16,
          backgroundColor: done || active ? Colors.blue : Colors.grey,
          child: done
              ? const Icon(Icons.check, color: Colors.white, size: 18)
              : Text("$number", style: const TextStyle(color: Colors.white)),
        );
      }

      return Center(
        child: SizedBox(
          width: 220,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              buildCircle(1, step == 1, step > 1),
              Expanded(
                  child: Divider(
                      color: step > 1 ? Colors.blue : Colors.grey, thickness: 2)),
              buildCircle(2, step == 2, step > 2),
              Expanded(
                  child: Divider(
                      color: step > 2 ? Colors.blue : Colors.grey, thickness: 2)),
              buildCircle(3, step == 3, step > 2),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildApproverList(String number, String name, String id) {
    return Row(
      children: [
        Text(number, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(width: 8),
        const CircleAvatar(
          radius: 20,
          backgroundColor: Colors.grey,
          child: Icon(Icons.person, color: Colors.white),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            '$id - $name',
            style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _buildTanggalCard() {
    return _buildCard(
      child: Obx(() {
        final dt = controller.selectedDate.value;
        final dayName = controller.dayName.value;
        final workTime = controller.workTimeInfo.value;
        final formatted = dt != null ? _formatDate(dt) : '-';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Tanggal', style: TextStyle(fontWeight: FontWeight.bold)),
                Text('Hari', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '$formatted ${dt != null ? '(${dayName})' : ''}\n$workTime',
                    style: const TextStyle(height: 1.5),
                  ),
                ),
                const SizedBox(width: 8),
                Text(_formatTotal(controller.totalCuti.value)),
              ],
            ),
          ],
        );
      }),
    );
  }

  Widget _buildStatusCard() {
    return _buildCard(
      child: Obx(() {
        final jenisKey = controller.selectedLeaveType.value;
        String cutiType = '-';
        int sisa = 0;
        final alasan =
            controller.alasanCuti.value.isNotEmpty ? controller.alasanCuti.value : '-';

        if (jenisKey.isNotEmpty) {
          final match = controller.saldoList.firstWhere(
            (s) => s.jenisKey == jenisKey,
            orElse: () => Saldo(
              idSaldo: 0,
              empId: 0,
              idJenisCuti: 0,
              tahun: 0,
              sisaHari: 0,
            ),
          );
          cutiType = match.jenisCuti;
          sisa = match.sisaHari;
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Jenis Cuti', style: TextStyle(fontWeight: FontWeight.bold)),
                Text('Sisa Saldo', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(cutiType, style: const TextStyle(height: 1.5))),
                const SizedBox(width: 8),
                Text('$sisa Hari'),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Alasan Cuti', style: TextStyle(fontWeight: FontWeight.bold)),
            const Divider(height: 20),
            Text(alasan, style: const TextStyle(height: 1.5)),
          ],
        );
      }),
    );
  }

  // ===== Build =====
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajukan Cuti'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStepper(),
            const SizedBox(height: 32),

            // Ringkasan
            const Text('Pilih Ringkasan',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Obx(() {
              final jenis = controller.selectedLeaveType.value.isNotEmpty
                  ? controller.selectedLeaveType.value
                  : 'Jenis Cuti';
              final total = controller.totalCuti.value;
              return Text(
                '$jenis - ${_formatTotal(total)}',
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              );
            }),
            const SizedBox(height: 16),

            _buildTanggalCard(),
            const SizedBox(height: 32),

            const Text('Status',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildStatusCard(),
            const SizedBox(height: 32),

            const Text('Penyetuju',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildApproverList('1.', 'AGUNG HITA NUGRAHA', '100000248'),
            const SizedBox(height: 16),
            _buildApproverList('2.', 'ISA RIFAI', '100000191'),
            const SizedBox(height: 24),

            // Submit
            Center(
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    // ambil empId dari authService
                    final userEmpId = authService.user?.empId;
                    if (userEmpId == null) {
                      Get.snackbar('Error', 'User belum login',
                          snackPosition: SnackPosition.BOTTOM);
                      return;
                    }

                    final ok = await controller.submitPengajuan(
                      idJenisCuti: 1, // sesuaikan pilihan cuti
                    );
                    if (ok) {
                      controller.clearCutiData();
                      Get.snackbar('Sukses', 'Pengajuan cuti dikirim',
                          snackPosition: SnackPosition.BOTTOM);
                      Get.back();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Ajukan Cuti',
                      style: TextStyle(fontSize: 16, color: Colors.white)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
