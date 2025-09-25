class Pengajuan {
  int idPengajuan;
  int empId;
  int idJenisCuti;
  String tanggalMulai;
  String tanggalSelesai;
  String? alasan;
  String? status;
  String tanggalPengajuan; // ✅ tambahin field ini

  Pengajuan({
    required this.idPengajuan,
    required this.empId,
    required this.idJenisCuti,
    required this.tanggalMulai,
    required this.tanggalSelesai,
    this.alasan,
    this.status,
    required this.tanggalPengajuan, // ✅ wajib ada (karena di DB NOT NULL)
  });

  factory Pengajuan.fromJson(Map<String, dynamic> json) => Pengajuan(
        idPengajuan: json['id_pengajuan'],
        empId: json['emp_id'],
        idJenisCuti: json['id_jenis_cuti'],
        tanggalMulai: json['tanggal_mulai'],
        tanggalSelesai: json['tanggal_selesai'],
        alasan: json['alasan'],
        status: json['status'],
        tanggalPengajuan: json['tanggal_pengajuan'], // ✅ ambil dari DB/API
      );

  Map<String, dynamic> toJson() => {
        "id_pengajuan": idPengajuan,
        "emp_id": empId,
        "id_jenis_cuti": idJenisCuti,
        "tanggal_mulai": tanggalMulai,
        "tanggal_selesai": tanggalSelesai,
        "alasan": alasan,
        "status": status, // ✅ jangan lupa
        "tanggal_pengajuan": tanggalPengajuan, // ✅ tambahin juga
      };
}
