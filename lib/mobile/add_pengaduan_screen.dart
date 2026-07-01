import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';

import '../services/theme_provider.dart';
import '../services/api_service.dart';
import '../services/user_provider.dart';
import '../models/pengaduan.dart';
import '../models/guru_bk.dart';
import '../widgets/input_widget.dart';
import '../widgets/button_widget.dart';

import 'profile_screen.dart';
import 'riwayat_konseling_screen.dart';

class AddPengaduanScreen extends StatefulWidget {
  final int idSiswa;

  const AddPengaduanScreen({
    super.key,
    required this.idSiswa,
  });

  @override
  State<AddPengaduanScreen> createState() => _AddPengaduanScreenState();
}

class _AddPengaduanScreenState extends State<AddPengaduanScreen> {
  final subjekController = TextEditingController();
  final isiController = TextEditingController();

  final ApiService api = ApiService();
  final ImagePicker _picker = ImagePicker();

  List<GuruBK> listGuru = [];
  GuruBK? selectedGuru;
  String? selectedJenis;
  bool _isLoading = false;
  bool _isLoadingGuru = true;
  File? _selectedImage;
  bool isAnonim = false;

  final List<String> jenisList = [
    'Akademik',
    'Pribadi',
    'Sosial',
    'Kedisiplinan',
    'Bullying',
    'Fasilitas',
    'Kesehatan',
    'Lainnya',
  ];

  @override
  void initState() {
    super.initState();
    _loadGuru();
  }

  void _loadGuru() async {
    try {
      final data = await api.getAllGuru();
      setState(() {
        listGuru = data;
        _isLoadingGuru = false;
      });
    } catch (e) {
      setState(() => _isLoadingGuru = false);
    }
  }

  @override
  void dispose() {
    subjekController.dispose();
    isiController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  Future<void> _submit() async {
    if (subjekController.text.trim().isEmpty ||
        isiController.text.trim().isEmpty ||
        selectedJenis == null ||
        selectedGuru == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap lengkapi semua field termasuk Guru BK!')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      String urgensi = 'rendah';
      final teks = '${subjekController.text} ${isiController.text}'.toLowerCase();

      if (teks.contains('bunuh diri') ||
          teks.contains('ancaman') ||
          teks.contains('senjata') ||
          teks.contains('darurat')) {
        urgensi = 'tinggi';
      } else if (teks.contains('bullying') ||
          teks.contains('pelecehan') ||
          teks.contains('dipukul') ||
          teks.contains('depresi')) {
        urgensi = 'sedang';
      }

      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final idUser = userProvider.user?.idUser ?? widget.idSiswa;

      // Buat pengaduan
      final pengaduan = Pengaduan(
        idSiswa: idUser,
        idGuru: selectedGuru!.idGuru, // ID Guru yang dipilih
        subjek: subjekController.text.trim(),
        jenisPengaduan: selectedJenis!,
        isiPengaduan: isiController.text.trim(),
        fotoBukti: '',
        tanggal: DateTime.now(),
        status: 'proses',
        anonim: isAnonim ? 'anonim' : 'terbuka',
        urgensi: urgensi,
      );

      final success = await api.createPengaduanMultipart(pengaduan, _selectedImage);

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pengaduan berhasil dikirim!')),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengirim pengaduan. Coba lagi.')),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi kesalahan: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF0F5FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: isDark ? Colors.white : Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Kirim Pengaduan',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFE8F0F9),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  'Suara Anda penting bagi kami. Sampaikan pengaduan secara aman kepada guru pilihan Anda.',
                  style: TextStyle(color: Color(0xFF5C7DAA), fontSize: 14),
                ),
              ),
            ),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: isDark ? Colors.black12 : const Color(0xFFF5F5F5),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                ),
              ),
              padding: const EdgeInsets.all(30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pilih Guru BK (Tujuan)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  _isLoadingGuru 
                    ? const Center(child: CircularProgressIndicator())
                    : DropdownButtonFormField<GuruBK>(
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        ),
                        dropdownColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                        hint: const Text('Pilih Guru Pembimbing'),
                        value: selectedGuru,
                        items: listGuru.map((g) {
                          return DropdownMenuItem(
                            value: g,
                            child: Text(g.nama),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedGuru = value;
                          });
                        },
                      ),
                  const SizedBox(height: 24),
                  const Text(
                    'Kategori Pengaduan',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    ),
                    dropdownColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                    hint: const Text('Pilih kategori'),
                    value: selectedJenis,
                    items: jenisList.map((value) {
                      return DropdownMenuItem(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedJenis = value;
                      });
                    },
                  ),
                  const SizedBox(height: 24),
                  InputWidget(
                    controller: subjekController,
                    label: 'Subjek / Judul',
                    hintText: 'Apa yang ingin Anda laporkan?',
                    icon: Icons.edit_note,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Isi Pengaduan',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: isiController,
                    maxLines: 5,
                    style: TextStyle(color: isDark ? Colors.white : Colors.black),
                    decoration: InputDecoration(
                      hintText: 'Ceritakan detail pengaduan Anda di sini...',
                      hintStyle: const TextStyle(color: Colors.grey),
                      filled: true,
                      fillColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isAnonim ? const Color(0xFF3F51B5) : Colors.transparent,
                        width: 1,
                      ),
                    ),
                    child: SwitchListTile(
                      title: const Text(
                        'Kirim sebagai Anonim',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      subtitle: const Text(
                        'Identitas Anda akan disembunyikan.',
                        style: TextStyle(fontSize: 12),
                      ),
                      secondary: Icon(
                        isAnonim ? Icons.visibility_off : Icons.visibility,
                        color: isAnonim ? const Color(0xFF3F51B5) : Colors.grey,
                      ),
                      value: isAnonim,
                      activeThumbColor: const Color(0xFF3F51B5),
                      onChanged: (value) {
                        setState(() {
                          isAnonim = value;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Lampirkan Bukti / Foto (Opsional)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: _pickImage,
                    child: Container(
                      width: double.infinity,
                      height: 150,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark ? Colors.white10 : Colors.grey.shade300,
                        ),
                      ),
                      child: _selectedImage != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.file(
                                _selectedImage!,
                                fit: BoxFit.cover,
                              ),
                            )
                          : const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_a_photo_outlined,
                                  color: Color(0xFF3F51B5),
                                  size: 30,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Klik untuk unggah berkas',
                                  style: TextStyle(color: Colors.grey, fontSize: 13),
                                ),
                              ],
                            ),
                    ),
                  ),
                  if (_selectedImage != null)
                    TextButton.icon(
                      onPressed: () => setState(() => _selectedImage = null),
                      icon: const Icon(Icons.delete, color: Colors.red),
                      label: const Text('Hapus Foto', style: TextStyle(color: Colors.red)),
                    ),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : ButtonWidget(
                      label: 'Kirim Pengaduan',
                      onPressed: _submit,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF3F51B5),
        unselectedItemColor: Colors.grey,
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        onTap: (index) {
          if (index == 0) {
            Navigator.popUntil(context, (route) => route.isFirst);
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const RiwayatKonselingScreen(initialTabIndex: 1)),
            );
          } else if (index == 3) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Beranda'),
          BottomNavigationBarItem(icon: Icon(Icons.campaign), label: 'Pengaduan'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Riwayat'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }
}
