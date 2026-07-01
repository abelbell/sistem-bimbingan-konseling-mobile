class User {
  final int idUser;
  final String username;
  final String password;
  final String role;
  final String? nama;
  final String? nip;
  final String? kontak;
  final String? accessToken;

  User({
    required this.idUser,
    required this.username,
    required this.password,
    required this.role,
    this.nama,
    this.nip,
    this.kontak,
    this.accessToken,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> userData =
    json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json['user'] is Map<String, dynamic>
        ? json['user'] as Map<String, dynamic>
        : json;

    final token = json['access_token'] ??
        json['token'] ??
        userData['access_token'] ??
        userData['token'];

    return User(
      idUser: int.tryParse(
        userData['id_user']?.toString() ??
            userData['idUser']?.toString() ??
            userData['id']?.toString() ??
            '',
      ) ??
          0,
      username: userData['username']?.toString() ??
          userData['email']?.toString() ??
          '',
      password: '',
      role: userData['role']?.toString() ?? '',
      nama: userData['nama']?.toString() ?? userData['name']?.toString(),
      nip: userData['nip']?.toString(),
      kontak: userData['kontak']?.toString() ??
          userData['no_telp']?.toString(),
      accessToken: token?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_user': idUser,
      'username': username,
      'role': role,
      'nama': nama,
      'nip': nip,
      'kontak': kontak,
      'access_token': accessToken,
    };
  }
}