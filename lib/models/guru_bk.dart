class GuruBK {
  int idGuru;
  String nip;
  String nama;
  String kontak;
  int idUser;
  String? username;
  String? status;
  String? foto; // Tambahkan ini untuk foto guru

  GuruBK({
    required this.idGuru,
    required this.nip,
    required this.nama,
    required this.kontak,
    required this.idUser,
    this.username,
    this.status,
    this.foto,
  });

  factory GuruBK.fromJson(Map<String, dynamic> json) {
    return GuruBK(
      idGuru: int.tryParse(json['idGuru']?.toString() ?? '') ??
          int.tryParse(json['id_guru']?.toString() ?? '') ??
          int.tryParse(json['id']?.toString() ?? '') ??
          0,
      nip: json['nip']?.toString() ?? '-',
      nama: json['nama']?.toString() ??
          json['name']?.toString() ??
          '',
      kontak: json['kontak']?.toString() ??
          json['no_telp']?.toString() ??
          '-',
      idUser: int.tryParse(json['idUser']?.toString() ?? '') ??
          int.tryParse(json['id_user']?.toString() ?? '') ??
          int.tryParse(json['id']?.toString() ?? '') ??
          0,
      username: json['username']?.toString() ??
          json['email']?.toString(),
      status: json['status']?.toString(),
      foto: json['foto']?.toString(), // Ambil data foto dari JSON
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_guru': idGuru,
      'nip': nip,
      'nama': nama,
      'kontak': kontak,
      'id_user': idUser,
      'username': username,
      'status': status,
      'foto': foto,
    };
  }
}
