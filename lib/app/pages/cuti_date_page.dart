import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/cuti_controller.dart';
import 'package:table_calendar/table_calendar.dart';
import 'cutiSummaryPage.dart';

class CutiDatePage extends StatefulWidget {
  const CutiDatePage({super.key});

  @override
  _CutiDatePageState createState() => _CutiDatePageState();
}

class _CutiDatePageState extends State<CutiDatePage> {
  final CutiController controller = Get.find();

  DateTime? _selectedDay;
  DateTime _focusedDay = DateTime.now();

  final RxString halfDayStart = ''.obs;
  final RxString halfDayEnd = ''.obs;

  @override
  void initState() {
    super.initState();
    controller.currentStep.value = 2;
  }

  Widget _buildStepper() {
    return Obx(() {
      int step = controller.currentStep.value;

      Widget buildCircle(int number, bool active, bool done) {
        return CircleAvatar(
          radius: 16,
          backgroundColor: done
              ? Colors.blue
              : active
                  ? Colors.blue
                  : Colors.grey,
          child: done
              ? const Icon(Icons.check, color: Colors.white, size: 18)
              : Text(
                  "$number",
                  style: const TextStyle(color: Colors.white),
                ),
        );
      }

      return Center(
        child: SizedBox(
          width: 200,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              buildCircle(1, step == 1, step > 1),
              Container(height: 2, width: 50, color: step > 1 ? Colors.blue : Colors.grey),
              buildCircle(2, step == 2, step > 2),
              Container(height: 2, width: 50, color: step > 2 ? Colors.blue : Colors.grey),
              buildCircle(3, step == 3, false),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildHalfDayInput(String label, RxString halfDay) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Obx(() => GestureDetector(
                onTap: () {
                  if (_selectedDay == null) {
                    Get.snackbar(
                      'Pilih Tanggal Terlebih Dahulu',
                      'Silakan pilih tanggal cuti terlebih dahulu dari kalender',
                      snackPosition: SnackPosition.BOTTOM,
                    );
                    return;
                  }

                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text(label),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ListTile(
                            title: const Text('Setengah Hari Awal'),
                            onTap: () {
                              halfDay.value = 'Setengah Hari Awal';
                              Navigator.pop(context);
                            },
                          ),
                          ListTile(
                            title: const Text('Setengah Hari Akhir'),
                            onTap: () {
                              halfDay.value = 'Setengah Hari Akhir';
                              Navigator.pop(context);
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Text(halfDay.value.isNotEmpty ? halfDay.value : 'Pilih'),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
              )),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajukan Cuti'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStepper(),
            const SizedBox(height: 32),
            const Text('Pilih Tanggal Cuti', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: Colors.grey.withOpacity(0.2), spreadRadius: 1, blurRadius: 5, offset: const Offset(0, 3))
                ],
              ),
              child: TableCalendar(
                firstDay: DateTime.utc(2023, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: (selectedDay, focusedDay) {
                  // ❌ Cegah jika weekend
                  if (selectedDay.weekday == DateTime.saturday || selectedDay.weekday == DateTime.sunday) {
                    Get.snackbar(
                      'Tanggal Tidak Valid',
                      'Tidak bisa memilih tanggal di hari Sabtu atau Minggu',
                      snackPosition: SnackPosition.BOTTOM,
                    );
                    return;
                  }

                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                    halfDayStart.value = '';
                    halfDayEnd.value = '';
                  });
                },
                headerStyle: const HeaderStyle(formatButtonVisible: false, titleCentered: true),
                calendarStyle: CalendarStyle(
                  todayDecoration: BoxDecoration(
                    color: Colors.grey[300],
                    shape: BoxShape.circle,
                  ),
                  todayTextStyle: const TextStyle(color: Colors.black),
                  selectedDecoration: const BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                  ),
                  selectedTextStyle: const TextStyle(color: Colors.white),
                ),
                calendarBuilders: CalendarBuilders(
                  defaultBuilder: (context, day, focusedDay) {
                    if (day.weekday == DateTime.saturday || day.weekday == DateTime.sunday) {
                      return Center(
                        child: Text(
                          '${day.day}',
                          style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                        ),
                      );
                    }
                    return null;
                  },
                  outsideBuilder: (context, day, focusedDay) {
                    if (day.weekday == DateTime.saturday || day.weekday == DateTime.sunday) {
                      return Center(
                        child: Text(
                          '${day.day}',
                          style: TextStyle(color: Colors.red.withOpacity(0.5)),
                        ),
                      );
                    }
                    return null;
                  },
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Alasan Cuti
            const Text('Alasan Cuti', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              onChanged: (value) => controller.alasanCuti.value = value,
              decoration: InputDecoration(
                hintText: 'Masukkan alasan cuti',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
            const SizedBox(height: 32),
            _buildHalfDayInput('Cuti Dimulai', halfDayStart),
            const SizedBox(height: 16),
            _buildHalfDayInput('Cuti Berakhir', halfDayEnd),
            const SizedBox(height: 32),

            ElevatedButton(
              onPressed: () {
                if (_selectedDay == null) {
                  Get.snackbar('Error', 'Tanggal harus dipilih', snackPosition: SnackPosition.BOTTOM);
                  return;
                }

                double totalCuti = 1.0; // default full day
                if (halfDayStart.value == 'Setengah Hari Awal' && halfDayEnd.value == 'Setengah Hari Akhir') {
                  totalCuti = 1.0;
                } else if (halfDayStart.value == halfDayEnd.value) {
                  totalCuti = 0.5;
                }

                controller.selectDate(_selectedDay!);
                controller.halfDayStart.value = halfDayStart.value;
                controller.halfDayEnd.value = halfDayEnd.value;
                controller.updateWorkTime();
                controller.totalCuti.value = totalCuti;

                controller.currentStep.value = 3;
                Get.to(() => CutiSummaryPage());
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                backgroundColor: Colors.blue,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Hitung Hari', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
