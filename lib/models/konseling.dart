class Konseling {
  final int? idKonseling;
  final int idSiswa;
  final int idGuru;
  final String? namaSiswa;
  final String? namaGuru;
  final DateTime? jadwalKonseling;
  final String? tempatAtauLink;
  final String status;
  final String? catatanGuru;

  Konseling({
    this.idKonseling,
    required this.idSiswa,
    required this.idGuru,
    this.namaSiswa,
    this.namaGuru,
    this.jadwalKonseling,
    this.tempatAtauLink,
    required this.status,
    this.catatanGuru,
  });

  factory Konseling.fromJson(Map<String, dynamic> json) {
    final siswa = json['siswa'];
    final guru = json['guru'];

    return Konseling(
      idKonseling: int.tryParse(json['id_konseling']?.toString() ?? '') ??
          int.tryParse(json['idKonseling']?.toString() ?? '') ??
          int.tryParse(json['id']?.toString() ?? ''),
      idSiswa: int.tryParse(json['siswa_id']?.toString() ?? '') ??
          int.tryParse(json['id_siswa']?.toString() ?? '') ??
          0,
      idGuru: int.tryParse(json['guru_id']?.toString() ?? '') ??
          int.tryParse(json['id_guru']?.toString() ?? '') ??
          0,
      namaSiswa: siswa is Map ? siswa['name']?.toString() : null,
      namaGuru: guru is Map ? guru['name']?.toString() : null,
      jadwalKonseling: _parseDate(json['jadwal_konseling']),
      tempatAtauLink: json['tempat_atau_link']?.toString(),
      status: json['status']?.toString() ?? 'pending',
      catatanGuru: json['catatan_guru']?.toString(),
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  Map<String, dynamic> toJson() {
    return {
      if (idKonseling != null) 'id_konseling': idKonseling,
      'siswa_id': idSiswa,
      'guru_id': idGuru,
      'jadwal_konseling': jadwalKonseling?.toIso8601String(),
      'tempat_atau_link': tempatAtauLink,
      'status': status,
      'catatan_guru': catatanGuru,
    };
  }
}