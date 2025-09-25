class Saldo {
  final int idSaldo;
  final int empId;
  final int idJenisCuti; // 1 = tahunan, 2 = besar, dst
  final int tahun;
  final int sisaHari;
  final String? keterangan; // Tambahan untuk deskripsi cuti

  Saldo({
    required this.idSaldo,
    required this.empId,
    required this.idJenisCuti,
    required this.tahun,
    required this.sisaHari,
    this.keterangan,
  });

  factory Saldo.fromJson(Map<String, dynamic> json) {
    return Saldo(
      idSaldo: json['id_saldo'] ?? 0,
      empId: json['emp_id'] ?? 0,
      idJenisCuti: json['id_jenis_cuti'] ?? 0,
      tahun: json['tahun'] ?? 0,
      sisaHari: (json['sisa_hari'] is int)
          ? json['sisa_hari']
          : int.tryParse('${json['sisa_hari']}') ?? 0,
      keterangan: json['keterangan'] ?? _defaultKeterangan(json['id_jenis_cuti']),
    );
  }

  // Getter untuk menampilkan nama cuti (bisa dipakai di UI)
  String get jenisCuti {
    switch (idJenisCuti) {
      case 1:
        return 'Cuti Tahunan';
      case 2:
        return 'Cuti Besar';
      default:
        return 'Lainnya';
    }
  }

  // Key / slug yang UI sebelumnya pakai: 'annual' / 'long'
  String get jenisKey {
    switch (idJenisCuti) {
      case 1:
        return 'Cuti Tahunan';
      case 2:
        return 'Cuti Besar';
      default:
        return 'Lainnya';
    }
  }

  // Default keterangan jika backend tidak menyediakan
  static String _defaultKeterangan(dynamic idJenisCuti) {
    switch (idJenisCuti) {
      case 1:
        return 'Cuti Tahunan';
      case 2:
        return 'Cuti Besar';
      default:
        return 'Lainnya';
    }
  }
}
