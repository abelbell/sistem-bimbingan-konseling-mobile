import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/theme_provider.dart';
import '../services/user_provider.dart';
import '../models/pengaduan.dart';
import 'chat_screen.dart';
import 'ajukan_konseling_screen.dart';
import 'pilih_guru_screen.dart';

class DetailPengaduanScreen extends StatelessWidget {
  final Pengaduan pengaduan;
  const DetailPengaduanScreen({super.key, required this.pengaduan});

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;
    final user = Provider.of<UserProvider>(context).user;

    // Menentukan tahap berdasarkan status string
    int currentStep = 0;
    String statusStr = pengaduan.status.toLowerCase();
    
    if (statusStr == 'menunggu' || statusStr == 'proses') currentStep = 1;
    if (statusStr == 'tindak lanjut' || statusStr == 'klarifikasi') currentStep = 2;
    if (statusStr == 'selesai') currentStep = 3;
    if (statusStr == 'ditolak') currentStep = -1;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: isDark ? Colors.white : Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Detail Pengaduan', 
          style: TextStyle(color: isDark ? Colors.white : Colors.black, fontWeight: FontWeight.bold)
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white10 : const Color(0xFFE8F0F9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(pengaduan.jenisPengaduan, style: const TextStyle(color: Color(0xFF3F51B5), fontSize: 12, fontWeight: FontWeight.bold)),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(pengaduan.tanggal?.toString().substring(0, 16) ?? '-', style: const TextStyle(color: Colors.grey, fontSize: 11)),
                    Text('● ${pengaduan.status.toUpperCase()}', 
                      style: TextStyle(
                        color: _getStatusColor(pengaduan.status), 
                        fontSize: 11, 
                        fontWeight: FontWeight.bold
                      )
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              pengaduan.subjek,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(
              pengaduan.isiPengaduan,
              style: TextStyle(color: isDark ? Colors.white70 : Colors.black87, height: 1.6, fontSize: 14),
            ),
            const SizedBox(height: 32),
            
            // Tampilan Catatan Guru dengan desain lebih menarik
            if (pengaduan.catatanGuru != null && pengaduan.catatanGuru!.isNotEmpty) ...[
              const Text('Tanggapan Guru BK', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF3F51B5))),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? Colors.blueAccent.withValues(alpha: 0.1) : const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFBBDEFB)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.info_outline, size: 18, color: Color(0xFF1976D2)),
                        const SizedBox(width: 8),
                        Text('Catatan Tindak Lanjut:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade900, fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      pengaduan.catatanGuru!,
                      style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 14, height: 1.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Tombol aksi lanjutan
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        if (user != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => PilihGuruScreen(user: user)),
                          );
                        }
                      },
                      icon: const Icon(Icons.chat, size: 18),
                      label: const Text('Chat Konselor'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3F51B5),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (statusStr == 'tindak lanjut')
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const AjukanKonselingScreen()),
                        );
                      },
                      icon: const Icon(Icons.calendar_month, size: 18),
                      label: const Text('Pilih Jadwal'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF3F51B5),
                        side: const BorderSide(color: Color(0xFF3F51B5)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
            ],

            if (pengaduan.fotoBukti != null && pengaduan.fotoBukti!.isNotEmpty) ...[
              const Text('Lampiran Bukti', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: double.infinity,
                  height: 180,
                  color: Colors.grey[200],
                  child: const Center(child: Icon(Icons.image, size: 50, color: Colors.grey)),
                ),
              ),
              const SizedBox(height: 32),
            ],

            const Text('Status & Alur Proses', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 20),
            
            // TIMELINE ALUR (Sesuai saran user)
            _buildTimelineItem(
              'Terkirim',
              'Pengaduan Anda telah berhasil masuk ke sistem kami.',
              pengaduan.tanggal?.toString().substring(0, 10) ?? '-',
              true,
              isDark,
            ),
            _buildTimelineItem(
              'Guru BK Membaca',
              'Laporan sedang dipelajari dan divalidasi oleh konselor.',
              currentStep >= 1 ? 'Aktif' : '-',
              currentStep >= 1,
              isDark,
            ),
            _buildTimelineItem(
              'Tindak Lanjut',
              'Guru memberikan tanggapan atau menjadwalkan pertemuan.',
              currentStep >= 2 ? 'Proses' : '-',
              currentStep >= 2,
              isDark,
            ),
            _buildTimelineItem(
              'Selesai',
              'Masalah telah diselesaikan dan diarsipkan.',
              currentStep >= 3 ? 'Selesai' : '-',
              currentStep >= 3,
              isDark,
              isLast: true,
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'selesai': return Colors.green;
      case 'ditolak': return Colors.red;
      case 'tindak lanjut': return Colors.blue;
      case 'proses': return Colors.orange;
      default: return Colors.grey;
    }
  }

  Widget _buildTimelineItem(String title, String desc, String time, bool isActive, bool isDark,
      {bool isLast = false}) {
    return IntrinsicHeight(
      child: Row(
        children: [
          Column(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: isActive ? const Color(0xFF3F51B5) : Colors.grey.shade300,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: isActive ? [BoxShadow(color: const Color(0xFF3F51B5).withValues(alpha: 0.3), blurRadius: 6)] : null,
                ),
                child: isActive ? const Icon(Icons.check, size: 10, color: Colors.white) : null,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: isActive ? const Color(0xFF3F51B5) : Colors.grey.shade300,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: isActive ? (isDark ? Colors.white : Colors.black) : Colors.grey)),
                    Text(time, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(desc, style: TextStyle(color: isDark ? Colors.white60 : Colors.grey.shade700, fontSize: 12, height: 1.4)),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
