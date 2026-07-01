import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/siswa.dart';

class UserProvider extends ChangeNotifier {
  User? _user;
  Siswa? _siswa;

  User? get user => _user;
  Siswa? get siswa => _siswa;

  bool get isLoggedIn => _user != null;

  int get idUser => _user?.idUser ?? 0;
  String get role => _user?.role ?? '';

  void setUser(User user) {
    _user = user;
    notifyListeners();
  }

  void setSiswa(Siswa siswa) {
    _siswa = siswa;
    notifyListeners();
  }

  void updateSiswa({
    required String nama,
    required String kelas,
    required String kontak,
    required String alamat,
  }) {
    if (_siswa != null) {
      _siswa!.nama = nama;
      _siswa!.kelas = kelas;
      _siswa!.kontak = kontak;
      _siswa!.alamat = alamat;
      notifyListeners();
    }
  }

  void logout() {
    _user = null;
    _siswa = null;
    notifyListeners();
  }
}