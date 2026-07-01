import 'package:flutter/material.dart';

class TipsEdukasiScreen extends StatelessWidget {
  const TipsEdukasiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> allTips = [
      {
        'title': 'Mengelola Stres Ujian',
        'desc': 'Ujian seringkali membuat kita cemas. Yuk pelajari teknik pernapasan dan manajemen waktu agar tetap tenang.',
        'image': 'https://img.freepik.com/free-vector/stress-concept-illustration_114360-1412.jpg',
        'color': '0xFFFFE0B2',
      },
      {
        'title': 'Stop Bullying!',
        'desc': 'Mari bersama-sama ciptakan lingkungan sekolah yang aman. Kenali jenis bullying dan cara melaporkannya.',
        'image': 'https://img.freepik.com/free-vector/no-bullying-concept-illustration_114360-14815.jpg',
        'color': '0xFFFFCDD2',
      },
      {
        'title': 'Percaya Diri',
        'desc': 'Setiap orang unik. Temukan potensimu dan jangan takut untuk berekspresi secara positif.',
        'image': 'https://img.freepik.com/free-vector/self-confidence-concept-illustration_114360-15367.jpg',
        'color': '0xFFC8E6C9',
      },
      {
        'title': 'Kesehatan Mental',
        'desc': 'Menjaga kesehatan mental sama pentingnya dengan kesehatan fisik. Jangan ragu bercerita jika ada beban pikiran.',
        'image': 'https://img.freepik.com/free-vector/mental-health-concept-illustration_114360-1608.jpg',
        'color': '0xFFE1BEE7',
      },
      {
        'title': 'Manajemen Waktu',
        'desc': 'Atur waktumu antara belajar dan istirahat agar tidak mudah lelah.',
        'image': 'https://img.freepik.com/free-vector/time-management-concept-illustration_114360-1013.jpg',
        'color': '0xFFB3E5FC',
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tips & Edukasi', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: allTips.length,
        itemBuilder: (context, index) {
          final tip = allTips[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 20),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            elevation: 2,
            child: InkWell(
              onTap: () => _showDetail(context, tip),
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Color(int.parse(tip['color']!)).withOpacity(0.3),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Image.network(
                          tip['image']!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.image),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tip['title']!,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            tip['desc']!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showDetail(BuildContext context, Map<String, String> tip) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
        ),
        padding: const EdgeInsets.all(30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 25),
            Row(
              children: [
                Expanded(
                  child: Text(tip['title']!, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                ),
                Image.network(tip['image']!, width: 80, height: 80),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  "${tip['desc']!}\n\nLorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat.\n\nDuis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.\n\nTips tambahan:\n1. Tetap berpikiran positif.\n2. Jaga pola tidur.\n3. Jangan takut meminta bantuan orang lain.",
                  style: const TextStyle(fontSize: 16, height: 1.6, color: Colors.black87),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E293B),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text('Tutup', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
