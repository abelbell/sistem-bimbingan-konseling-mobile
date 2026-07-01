import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/theme_provider.dart';
import '../services/api_service.dart';
import '../services/user_provider.dart';
import '../models/guru_bk.dart';

class AjukanKonselingScreen extends StatefulWidget {
  const AjukanKonselingScreen({super.key});

  @override
  State<AjukanKonselingScreen> createState() => _AjukanKonselingScreenState();
}

class _AjukanKonselingScreenState extends State<AjukanKonselingScreen> {
  final ApiService api = ApiService();
  List<GuruBK> listGuru = [];
  GuruBK? selectedGuru;
  DateTime? selectedDate;
  String? selectedTime;
  final TextEditingController _tempatController = TextEditingController();
  bool isLoading = true;
  bool isSubmitting = false;

  final List<String> jamList = [
    '08:00 - 09:00',
    '09:00 - 10:00',
    '10:00 - 11:00',
    '11:00 - 12:00',
    '13:00 - 14:00',
    '14:00 - 15:00',
  ];

  @override
  void initState() {
    super.initState();
    _loadGuru();
  }

  void _loadGuru() async {
    final data = await api.getAllGuru();
    setState(() {
      listGuru = data;
      isLoading = false;
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  void _submit() async {
    if (selectedGuru == null || selectedDate == null || selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap lengkapi semua data!')),
      );
      return;
    }

    setState(() => isSubmitting = true);
    
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final idSiswa = userProvider.user?.idUser ?? 0;

    if (idSiswa == 0) {
      setState(() => isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ID Siswa tidak ditemukan. Silakan login ulang!')),
      );
      return;
    }

    // Ambil hanya waktu awal (HH:mm) agar format SQL valid
    final jamSaja = selectedTime!.substring(0, 5);
    final jadwalFix = "${selectedDate!.toIso8601String().substring(0, 10)} $jamSaja:00";

    final success = await api.ajukanKonseling(
      siswaId: idSiswa,
      guruId: selectedGuru!.idGuru,
      jadwalKonseling: jadwalFix,
      tempatAtauLink: _tempatController.text.isEmpty ? 'Ruang BK' : _tempatController.text,
    );

    setState(() => isSubmitting = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Konseling berhasil diajukan!')),
      );
      Navigator.pop(context);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal mengajukan konseling. Cek format tanggal/koneksi!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF0F5FF),
      appBar: AppBar(
        title: const Text('Ajukan Konseling'),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
      ),
      body: isLoading 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Pilih Guru BK', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                DropdownButtonFormField<GuruBK>(
                  value: selectedGuru,
                  items: listGuru.map((g) => DropdownMenuItem(value: g, child: Text(g.nama))).toList(),
                  onChanged: (val) => setState(() => selectedGuru = val),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: isDark ? Colors.white10 : Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 20),
                const Text('Pilih Tanggal', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => _selectDate(context),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white10 : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(selectedDate == null ? 'Pilih Tanggal' : selectedDate.toString().substring(0, 10)),
                        const Icon(Icons.calendar_today),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text('Pilih Jam', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: jamList.map((jam) {
                    final isSelected = selectedTime == jam;
                    return ChoiceChip(
                      label: Text(jam),
                      selected: isSelected,
                      onSelected: (selected) => setState(() => selectedTime = selected ? jam : null),
                      selectedColor: const Color(0xFF1A237E),
                      labelStyle: TextStyle(color: isSelected ? Colors.white : (isDark ? Colors.white : Colors.black)),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                const Text('Tempat / Link (Opsional)', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextField(
                  controller: _tempatController,
                  decoration: InputDecoration(
                    hintText: 'Contoh: Ruang BK atau Link G-Meet',
                    filled: true,
                    fillColor: isDark ? Colors.white10 : Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isSubmitting ? null : _submit,
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1A237E), foregroundColor: Colors.white),
                    child: isSubmitting ? const CircularProgressIndicator(color: Colors.white) : const Text('Ajukan Sekarang'),
                  ),
                ),
              ],
            ),
          ),
    );
  }
}
