class Pengaduan {
  int? idPengaduan;
  int idSiswa;
  int? idGuru; // Tambahkan ini
  String? namaSiswa;
  String subjek;
  String jenisPengaduan;
  String isiPengaduan;
  String? fotoBukti;
  DateTime? tanggal;
  String status;
  String anonim;
  String urgensi;
  String? lokasi;
  String? catatanGuru;

  Pengaduan({
    this.idPengaduan,
    required this.idSiswa,
    this.idGuru, // Tambahkan ini
    this.namaSiswa,
    required this.subjek,
    required this.jenisPengaduan,
    required this.isiPengaduan,
    this.fotoBukti,
    this.tanggal,
    required this.status,
    required this.anonim,
    required this.urgensi,
    this.lokasi,
    this.catatanGuru,
  });

  factory Pengaduan.fromJson(Map<String, dynamic> json) {
    // Ambil nama dari objek 'user' jika ada (format Laravel)
    String? namaDariUser;
    if (json['user'] != null && json['user'] is Map) {
      namaDariUser = json['user']['name']?.toString() ?? json['user']['nama']?.toString();
    }

    return Pengaduan(
      idPengaduan: int.tryParse(json['id']?.toString() ?? '') ?? 
                   int.tryParse(json['id_pengaduan']?.toString() ?? '') ?? 0,
      idSiswa: int.tryParse(json['user_id']?.toString() ?? '') ??
               int.tryParse(json['id_siswa']?.toString() ?? '') ?? 0,
      idGuru: int.tryParse(json['guru_id']?.toString() ?? ''), // Tambahkan ini
      namaSiswa: namaDariUser,
      subjek: json['subjek']?.toString() ?? '',
      jenisPengaduan: json['jenis_pengaduan']?.toString() ?? '',
      isiPengaduan: json['isi_pengaduan']?.toString() ?? '',
      fotoBukti: json['foto_bukti']?.toString(),
      tanggal: _parseDate(json['created_at'] ?? json['tanggal']),
      status: json['status']?.toString() ?? 'proses',
      anonim: json['anonim']?.toString() ?? 'terbuka',
      urgensi: json['urgensi']?.toString() ?? 'rendah',
      lokasi: json['lokasi']?.toString(),
      catatanGuru: json['catatan_guru']?.toString(),
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  Map<String, dynamic> toJson() {
    return {
      if (idPengaduan != null) 'id_pengaduan': idPengaduan,
      'siswa_id': idSiswa,
      'guru_id': idGuru, // Tambahkan ini agar terkirim ke Laravel
      'subjek': subjek,
      'jenis_pengaduan': jenisPengaduan,
      'isi_pengaduan': isiPengaduan,
      'foto_bukti': fotoBukti,
      'status': status,
      'anonim': anonim,
      'urgensi': urgensi,
      'lokasi': lokasi,
      'catatan_guru': catatanGuru,
    };
  }
}
