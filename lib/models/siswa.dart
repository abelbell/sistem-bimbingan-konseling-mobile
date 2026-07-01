class Siswa {
  int idSiswa;
  String nis;
  String nama;
  String kelas;
  String kontak;
  String alamat;
  int idUser;
  String? foto; // Tambahkan ini

  Siswa({
    required this.idSiswa,
    required this.nis,
    required this.nama,
    required this.kelas,
    required this.kontak,
    required this.alamat,
    required this.idUser,
    this.foto,
  });

  factory Siswa.fromJson(Map<String, dynamic> json) {
    return Siswa(
      idSiswa: int.tryParse(json['id_siswa']?.toString() ?? '') ??
          int.tryParse(json['idSiswa']?.toString() ?? '') ??
          0,
      nis: json['nis']?.toString() ?? '',
      nama: json['nama']?.toString() ?? '',
      kelas: json['kelas']?.toString() ?? '',
      kontak: json['kontak']?.toString() ?? '',
      alamat: json['alamat']?.toString() ?? '',
      idUser: int.tryParse(json['id_user']?.toString() ?? '') ??
          int.tryParse(json['idUser']?.toString() ?? '') ??
          0,
      foto: json['foto']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_siswa': idSiswa,
      'nis': nis,
      'nama': nama,
      'kelas': kelas,
      'kontak': kontak,
      'alamat': alamat,
      'id_user': idUser,
      'foto': foto,
    };
  }
}
