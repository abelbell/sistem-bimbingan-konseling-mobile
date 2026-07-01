import 'package:flutter/material.dart';
import '../../models/konseling.dart';

class DetailKonselingScreen extends StatelessWidget {
  final List<Konseling> konselingList;

  const DetailKonselingScreen({Key? key, required this.konselingList}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Detail Konseling',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const CircleAvatar(
              radius: 15,
              backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=11'),
            ),
            onPressed: () {},
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Counselor Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F0F9),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network('https://i.pravatar.cc/150?img=32', fit: BoxFit.cover),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Dra. Siti Aminah',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A237E)),
                      ),
                      Text(
                        'Guru BK Utama',
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Date and Time Chips
            Row(
              children: [
                Expanded(child: _buildInfoChip(Icons.calendar_today_outlined, 'Tanggal', '12 Okt 2023')),
                const SizedBox(width: 16),
                Expanded(child: _buildInfoChip(Icons.access_time, 'Waktu', '10:30 WIB')),
              ],
            ),
            const SizedBox(height: 32),
            // Catatan Konseling
            const Text(
              'Catatan Konseling',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Siswa menyampaikan kekhawatiran mengenai pemilihan jurusan di perguruan tinggi. Terdapat tekanan dari pihak keluarga untuk memilih teknik, namun siswa lebih berminat pada desain komunikasi visual. Sesi berfokus pada eksplorasi minat dan bakat serta cara berkomunikasi dengan orang tua.',
                style: TextStyle(color: Colors.black87, height: 1.5),
              ),
            ),
            const SizedBox(height: 32),
            // Tindak Lanjut
            const Text(
              'Tindak Lanjut',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F0F9),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  _buildTindakLanjutItem('Mengikuti tes minat bakat online pada tanggal 15 Oktober.', true),
                  _buildTindakLanjutItem('Mengumpulkan portofolio karya desain yang telah dibuat.', true),
                  _buildTindakLanjutItem('Sesi pertemuan lanjutan bersama orang tua siswa minggu depan.', false),
                ],
              ),
            ),
            const SizedBox(height: 40),
            // Home Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.grid_view_rounded),
                label: const Text('Kembali ke Beranda', style: TextStyle(fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3F51B5),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: Colors.grey),
              const SizedBox(width: 4),
              Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildTindakLanjutItem(String text, bool isDone) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isDone ? Icons.check_circle : Icons.radio_button_unchecked,
            color: isDone ? const Color(0xFF3F51B5) : Colors.grey,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: isDone ? Colors.black87 : Colors.grey,
                decoration: isDone ? TextDecoration.none : TextDecoration.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
