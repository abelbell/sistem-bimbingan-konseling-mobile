import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../models/siswa.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController nisController = TextEditingController();
  final TextEditingController namaController = TextEditingController();
  final TextEditingController noWAController = TextEditingController();
  final TextEditingController alamatController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final ApiService api = ApiService();

  String? selectedKelas;
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  final List<String> kelasList = ['X', 'XI', 'XII'];

  @override
  void dispose() {
    nisController.dispose();
    namaController.dispose();
    noWAController.dispose();
    alamatController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final nis = nisController.text.trim();
    final nama = namaController.text.trim();
    final kontak = noWAController.text.trim();
    final alamat = alamatController.text.trim();
    final password = passwordController.text.trim();

    if (nis.isEmpty ||
        nama.isEmpty ||
        selectedKelas == null ||
        kontak.isEmpty ||
        alamat.isEmpty ||
        password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua data harus diisi!')),
      );
      return;
    }

    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password minimal 6 karakter!')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final siswa = Siswa(
        idSiswa: 0,
        nis: nis,
        nama: nama,
        kelas: selectedKelas!,
        kontak: kontak,
        alamat: alamat,
        idUser: 0,
      );

      final success = await api.registerSiswa(siswa, password);

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registrasi berhasil. Silakan login.')),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registrasi gagal. Cek koneksi internet atau NIS mungkin sudah terdaftar.')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      
      String errorMsg = 'Terjadi kesalahan: $e';
      if (e.toString().contains('SocketException') || e.toString().contains('Connection timed out') || e.toString().contains('No route to host')) {
        errorMsg = 'Tidak dapat terhubung ke server. Pastikan IP Laptop benar dan berada di jaringan yang sama.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMsg)),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Container(
        height: MediaQuery.of(context).size.height,
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4E7DF1), Color(0xFFA5F3E4)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 40.0),
                child: Column(
                  children: [
                    Text(
                      'Buat Akun Baru',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Lengkapi data diri kamu dengan benar',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: Colors.white70),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(40),
                      topRight: Radius.circular(40),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 20,
                        offset: Offset(0, -5),
                      )
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
                    child: Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              children: [
                                _buildCompactInput(
                                  controller: nisController,
                                  hint: 'Nomor Induk Siswa (NIS)',
                                  icon: Icons.badge_outlined,
                                ),
                                const SizedBox(height: 10),
                                _buildCompactInput(
                                  controller: namaController,
                                  hint: 'Nama Lengkap',
                                  icon: Icons.person_outline,
                                ),
                                const SizedBox(height: 10),
                                _buildCompactDropdown(),
                                const SizedBox(height: 10),
                                _buildCompactInput(
                                  controller: noWAController,
                                  hint: 'No. WhatsApp',
                                  icon: Icons.phone_outlined,
                                  keyboardType: TextInputType.phone,
                                ),
                                const SizedBox(height: 10),
                                _buildCompactInput(
                                  controller: alamatController,
                                  hint: 'Alamat Rumah',
                                  icon: Icons.location_on_outlined,
                                ),
                                const SizedBox(height: 10),
                                _buildCompactInput(
                                  controller: passwordController,
                                  hint: 'Buat Password',
                                  icon: Icons.lock_outline,
                                  isPassword: true,
                                ),
                                const SizedBox(height: 20),
                                SizedBox(
                                  width: double.infinity,
                                  height: 50,
                                  child: _isLoading
                                      ? const Center(child: CircularProgressIndicator())
                                      : ElevatedButton(
                                    onPressed: _register,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF4E7DF1),
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      elevation: 3,
                                    ),
                                    child: const Text(
                                      'Daftar Sekarang',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text(
                                      "Sudah punya akun?",
                                      style: TextStyle(color: Colors.grey, fontSize: 13),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text(
                                        'Login',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF4E7DF1),
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompactInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword && !_isPasswordVisible,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13, color: Colors.grey),
        prefixIcon: Icon(icon, color: const Color(0xFF4E7DF1), size: 20),
        suffixIcon: isPassword
            ? IconButton(
          icon: Icon(
            _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
            color: Colors.grey,
            size: 20,
          ),
          onPressed: () {
            setState(() {
              _isPasswordVisible = !_isPasswordVisible;
            });
          },
        )
            : null,
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
      ),
    );
  }

  Widget _buildCompactDropdown() {
    return DropdownButtonFormField<String>(
      // Menggunakan 'value' untuk sinkronisasi state, 
      // jika Flutter versi terbaru meminta 'initialValue' untuk FormField, 
      // tetap gunakan 'value' untuk Dropdown agar bisa berubah.
      value: selectedKelas,
      decoration: InputDecoration(
        prefixIcon: const Icon(
          Icons.school_outlined,
          color: Color(0xFF4E7DF1),
          size: 20,
        ),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
      ),
      hint: const Text(
        'Pilih Kelas',
        style: TextStyle(fontSize: 14, color: Colors.grey),
      ),
      items: kelasList.map((kelas) {
        return DropdownMenuItem(
          value: kelas,
          child: Text(kelas),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          selectedKelas = value;
        });
      },
    );
  }
}