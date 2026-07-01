class Jadwal {
  int idJadwal;
  int idSiswa;
  int idGuru;
  DateTime tanggal;
  String jam;
  String status; // 'diajukan','disetujui','selesai','dibatalkan'

  Jadwal({
    required this.idJadwal,
    required this.idSiswa,
    required this.idGuru,
    required this.tanggal,
    required this.jam,
    required this.status,
  });

  factory Jadwal.fromJson(Map<String, dynamic> json) {
    return Jadwal(
      idJadwal: json['id_jadwal'],
      idSiswa: json['id_siswa'],
      idGuru: json['id_guru'],
      tanggal: DateTime.parse(json['tanggal']),
      jam: json['jam'],
      status: json['status'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id_jadwal': idJadwal,
        'id_siswa': idSiswa,
        'id_guru': idGuru,
        'tanggal': tanggal.toIso8601String(),
        'jam': jam,
        'status': status,
      };
}