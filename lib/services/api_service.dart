import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/user.dart';
import '../models/siswa.dart';
import '../models/guru_bk.dart';
import '../models/pengaduan.dart';
import '../models/konseling.dart';
import '../models/chat_message.dart';
import '../models/mood_entry.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // GUNAKAN IP LAPTOP ANDA DI SINI UNTUK MOBILE
  static const String _ipAddress = "192.168.100.17";

  final String baseUrl = kIsWeb
      ? "http://127.0.0.1:8000/api"
      : "http://$_ipAddress:8000/api";

  String? _token;
  void setToken(String? token) => _token = token;

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  final List<Pengaduan> mockPengaduan = [];
  final List<Map<String, dynamic>> mockRiwayatKonseling = [];

  // =========================================================
  // AUTH
  // =========================================================

  Future<User?> login(String username, String password) async {
    try {
      final url = Uri.parse('$baseUrl/login');

      debugPrint('LOGIN URL: $url');

      final response = await http.post(
        url,
        headers: {
          'Accept': 'application/json',
        },
        body: {
          'username': username,
          'password': password,
        },
      );

      debugPrint('LOGIN STATUS: ${response.statusCode}');
      debugPrint('LOGIN BODY: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);

        final token = data['access_token']?.toString();

        if (token == null || token.isEmpty) {
          debugPrint('LOGIN GAGAL: access_token tidak ditemukan.');
          return null;
        }

        _token = token;

        return User.fromJson(data);
      }

      debugPrint('LOGIN GAGAL STATUS: ${response.statusCode}');
      debugPrint('LOGIN GAGAL BODY: ${response.body}');
      return null;
    } catch (e) {
      debugPrint('LOGIN ERROR FLUTTER WEB: $e');
      return null;
    }
  }

  Future<bool> registerSiswa(Siswa siswa, String password) async {
    try {
      final url = Uri.parse('$baseUrl/registerSiswa');
      debugPrint('REGISTER URL: $url');
      
      final response = await http.post(
        url,
        headers: _headers,
        body: jsonEncode({
          ...siswa.toJson(),
          'username': siswa.nis,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 10));

      debugPrint('REGISTER STATUS: ${response.statusCode}');
      debugPrint('REGISTER BODY: ${response.body}');

      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      debugPrint('REGISTER ERROR: $e');
      return false;
    }
  }

  // =========================================================
  // PENGADUAN
  // =========================================================

  Future<List<Pengaduan>> getAllPengaduan() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/pengaduan'), headers: _headers);
      
      // LOG UNTUK PENGECEKAN (Lihat di terminal Android Studio)
      debugPrint("Koneksi ke: $baseUrl/pengaduan");
      debugPrint("Status Code: ${response.statusCode}");
      debugPrint("Isi Data dari Server: ${response.body}");

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        List data;
        if (decoded is Map && decoded.containsKey('data')) {
          data = decoded['data'];
        } else if (decoded is List) {
          data = decoded;
        } else {
          return [];
        }
        return data.map((e) => Pengaduan.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      debugPrint("Error Fatal API: $e");
      return [];
    }
  }

  Future<List<Pengaduan>> getPengaduanSiswa(int idUser) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/pengaduan/siswa/$idUser'), headers: _headers);
      debugPrint("getPengaduanSiswa Status: ${response.statusCode}");
      debugPrint("getPengaduanSiswa Body: ${response.body}");

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        List data;
        if (decoded is Map && decoded.containsKey('data')) {
          data = decoded['data'];
        } else if (decoded is List) {
          data = decoded;
        } else {
          return [];
        }
        return data.map((e) => Pengaduan.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      debugPrint("getPengaduanSiswa Error: $e");
      return [];
    }
  }

  Future<bool> createPengaduan(Pengaduan pengaduan) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/pengaduan'),
        headers: _headers,
        body: jsonEncode(pengaduan.toJson()),
      );
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> createPengaduanMultipart(Pengaduan pengaduan, File? imageFile) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/pengaduan'));
      
      request.headers.addAll(_headers);
      
      // Tambahkan field teks
      pengaduan.toJson().forEach((key, value) {
        if (value != null) {
          request.fields[key] = value.toString();
        }
      });
      
      // Tambahkan file jika ada
      if (imageFile != null) {
        request.files.add(await http.MultipartFile.fromPath(
          'foto_bukti',
          imageFile.path,
        ));
      }
      
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      
      debugPrint("Upload Response: ${response.statusCode} - ${response.body}");
      
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      debugPrint("Error Upload: $e");
      return false;
    }
  }

  Future<bool> updatePengaduan(Pengaduan pengaduan) async {
    try {
      if (pengaduan.idPengaduan == null) return false;
      final response = await http.put(
        Uri.parse('$baseUrl/pengaduan/${pengaduan.idPengaduan}'),
        headers: _headers,
        body: jsonEncode(pengaduan.toJson()),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // =========================================================
  // KONSELING & JADWAL
  // =========================================================

  Future<List<Konseling>> getKonselingSiswa(int idSiswa) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/konseling/siswa/$idSiswa'), headers: _headers);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        List data;
        if (decoded is Map && decoded.containsKey('data')) {
          data = decoded['data'];
        } else if (decoded is List) {
          data = decoded;
        } else {
          return [];
        }
        return data.map((e) => Konseling.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<bool> ajukanKonseling({
    required int siswaId,
    required int guruId,
    required String jadwalKonseling,
    required String tempatAtauLink,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/konseling'),
        headers: _headers,
        body: jsonEncode({
          'siswa_id': siswaId,
          'guru_id': guruId,
          'jadwal_konseling': jadwalKonseling,
          'tempat_atau_link': tempatAtauLink,
          'status': 'pending',
        }),
      );
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<List<Konseling>> getAllJadwal() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/konseling'), headers: _headers);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        List data;
        if (decoded is Map && decoded.containsKey('data')) {
          data = decoded['data'];
        } else if (decoded is List) {
          data = decoded;
        } else {
          return [];
        }
        return data.map((e) => Konseling.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      debugPrint("Error Fetch Jadwal: $e");
      return [];
    }
  }

  Future<List<Konseling>> getAllKonseling() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/konseling'), headers: _headers);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        List data;
        if (decoded is Map && decoded.containsKey('data')) {
          data = decoded['data'];
        } else if (decoded is List) {
          data = decoded;
        } else {
          return [];
        }
        return data.map((e) => Konseling.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<bool> updateJadwalStatus(int idKonseling, String status) async {
    try {
      final url = Uri.parse('$baseUrl/konseling/$idKonseling');
      debugPrint("Update Status URL: $url");
      final response = await http.put(
        url,
        headers: _headers,
        body: jsonEncode({'status': status}),
      );
      debugPrint("Update Status Response: ${response.statusCode} - ${response.body}");
      return response.statusCode == 200;
    } catch (e) {
      debugPrint("Error Update Status: $e");
      return false;
    }
  }

  Future<bool> updateKonseling(Konseling k) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/konseling/${k.idKonseling}'),
        headers: _headers,
        body: jsonEncode(k.toJson()),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteSiswa(int idSiswa) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/siswa/$idSiswa'), headers: _headers);
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteKonseling(int idKonseling) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/konseling/$idKonseling'), headers: _headers);
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateGuruStatus(int idUser, String status) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/user/status/$idUser'),
        headers: _headers,
        body: jsonEncode({'status': status}),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateSiswa(Siswa siswa) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/siswa/${siswa.idSiswa}'),
        headers: _headers,
        body: jsonEncode(siswa.toJson()),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> createSiswa(Siswa siswa) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/siswa'),
        headers: _headers,
        body: jsonEncode(siswa.toJson()),
      );
      
      debugPrint("Create Siswa Status: ${response.statusCode}");
      debugPrint("Create Siswa Response: ${response.body}");

      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      debugPrint("Error createSiswa: $e");
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getNotifications() async {
    // Mock notifications for now, or connect to API if available
    return [
      {'title': 'Pengaduan Baru', 'body': 'Bela Novita mengajukan pengaduan baru.', 'time': '5 menit yang lalu'},
      {'title': 'Jadwal Konseling', 'body': 'Ada jadwal konseling jam 10:00 hari ini.', 'time': '1 jam yang lalu'},
    ];
  }

  // =========================================================
  // SISWA & GURU
  // =========================================================

  Future<List<Siswa>> getAllSiswa() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/siswa'), headers: _headers);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        List data;
        if (decoded is Map && decoded.containsKey('data')) {
          data = decoded['data'];
        } else if (decoded is List) {
          data = decoded;
        } else {
          return [];
        }
        return data.map((e) => Siswa.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<List<GuruBK>> getAllGuru() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/guru'), headers: _headers);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        List data;
        if (decoded is Map && decoded.containsKey('data')) {
          data = decoded['data'];
        } else if (decoded is List) {
          data = decoded;
        } else {
          return [];
        }
        return data.map((e) => GuruBK.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // =========================================================
  // CHAT
  // =========================================================

  Future<bool> sendMessage(ChatMessage chat) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/chat'),
        headers: _headers,
        body: jsonEncode(chat.toJson()),
      );
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<List<ChatMessage>> getChatMessages(int userId, int otherId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/chat/$userId/$otherId'), headers: _headers);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        List data;
        if (decoded is Map && decoded.containsKey('data')) {
          data = decoded['data'];
        } else if (decoded is List) {
          data = decoded;
        } else {
          return [];
        }
        return data.map((e) => ChatMessage.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      debugPrint("Error GetChat: $e");
      return [];
    }
  }

  // =========================================================
  // MOOD JOURNAL
  // =========================================================

  Future<bool> saveMood(MoodEntry entry) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/mood-journal'),
        headers: _headers,
        body: jsonEncode(entry.toJson()),
      );
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<List<dynamic>> getMoodHistory(int idSiswa) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/mood-journal/$idSiswa'), headers: _headers);
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}
