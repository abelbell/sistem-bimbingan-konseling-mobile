import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/theme_provider.dart';
import 'riwayat_konseling_screen.dart';
import 'profile_screen.dart';
import 'detail_pengaduan_screen.dart';
import 'ajukan_konseling_screen.dart';
import '../../models/user.dart';
import '../../models/pengaduan.dart';
import 'add_pengaduan_screen.dart';
import 'pilih_guru_screen.dart';
import 'mood_journal_screen.dart';
import 'tips_edukasi_screen.dart';
import '../services/api_service.dart';

class DashboardScreen extends StatefulWidget {
  final User user;

  const DashboardScreen({super.key, required this.user});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      body: Stack(
        children: [
          // Aesthetic Blue Header Background
          if (!isDark)
            Container(
              height: 280,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF4E7DF1), Color(0xFFA5F3E4)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
            ),
          SafeArea(
            child: RefreshIndicator(
              onRefresh: () async {
                setState(() {});
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    // Header Row
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/logo_sma.png',
                          width: 40,
                          height: 40,
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SMAN 1 Petungkriyono',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: isDark ? Colors.white : Colors.white
                              ),
                            ),
                            Text(
                              'Portal Siswa',
                              style: TextStyle(
                                  color: isDark ? Colors.grey : Colors.white.withValues(alpha: 0.8),
                                  fontSize: 13
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const ProfileScreen()),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isDark ? Colors.white10 : Colors.white.withValues(alpha: 0.3),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.person_outline, color: isDark ? Colors.white70 : Colors.white),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    // Greeting
                    Text(
                      'Selamat datang, ${widget.user.username}',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Apa yang bisa kami bantu hari ini?',
                      style: TextStyle(
                          color: isDark ? Colors.grey : Colors.white.withValues(alpha: 0.8),
                          fontSize: 14
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Mood Quick Selection Card
                    if (!isDark)
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // Top Question Bar
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: const BoxDecoration(
                                color: Color(0xFFF0FDFA),
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(28),
                                  topRight: Radius.circular(28),
                                ),
                              ),
                              child: const Center(
                                child: Text(
                                  'Bagaimana perasaanmu saat ini?',
                                  style: TextStyle(
                                    color: Color(0xFF134E4A),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              height: 120,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                children: [
                                  _buildQuickMood('Tenang', '😌'),
                                  _buildQuickMood('Senang', '😊'),
                                  _buildQuickMood('Gelisah', '😰'),
                                  _buildQuickMood('Cemas', '😟'),
                                  _buildQuickMood('Marah', '😠'),
                                  _buildQuickMood('Sedih', '😢'),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                    const SizedBox(height: 24),
                    // Action Buttons Row
                    Row(
                      children: [
                        Expanded(
                          child: _buildActionButton(
                            context,
                            'Kirim\nPengaduan',
                            Icons.campaign_outlined,
                            const Color(0xFF6366F1),
                                () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AddPengaduanScreen(idSiswa: widget.user.idUser),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildActionButton(
                            context,
                            'Chat\nKonselor',
                            Icons.chat_bubble_outline,
                            const Color(0xFF0EA5E9),
                                () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => PilihGuruScreen(user: widget.user)),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildActionButton(
                            context,
                            'Ajukan\nKonseling',
                            Icons.calendar_month_outlined,
                            const Color(0xFF14B8A6),
                                () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const AjukanKonselingScreen()),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Tips & Edukasi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        TextButton(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TipsEdukasiScreen())),
                          child: const Text('Lihat Semua', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 170,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _buildEduCard('Mengelola Stres Ujian', 'https://img.freepik.com/free-vector/stress-concept-illustration_114360-1412.jpg', const Color(0xFFFFE0B2), 'Tips mengelola stres.'),
                          _buildEduCard('Stop Bullying!', 'https://img.freepik.com/free-vector/no-bullying-concept-illustration_114360-14815.jpg', const Color(0xFFFFCDD2), 'Ayo cegah perundungan.'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Pengaduan Terbaru', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        TextButton(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RiwayatKonselingScreen(initialTabIndex: 0))),
                          child: const Text('Lihat Semua', style: TextStyle(color: Colors.grey)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildPengaduanCard(isDark),
                    const SizedBox(height: 32),
                    const Text('Jadwal Konseling', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    _buildKonselingCard(isDark),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF1E293B),
        unselectedItemColor: Colors.grey,
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        elevation: 10,
        onTap: (index) {
          if (index == 1) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => PilihGuruScreen(user: widget.user)));
          } else if (index == 2) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const RiwayatKonselingScreen()));
          } else if (index == 3) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
          } else {
            setState(() => _currentIndex = index);
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Beranda'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: 'Konseling'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Riwayat'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }

  Widget _buildQuickMood(String label, String emoji) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MoodJournalScreen(idSiswa: widget.user.idUser))),
      child: Container(
        width: 85,
        margin: const EdgeInsets.only(right: 12, bottom: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _buildEduCard(String title, String imageUrl, Color bgColor, String description) {
    return InkWell(
      onTap: () => _showEduDetail(title, description, imageUrl),
      child: Container(
        width: 260,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1E293B))),
              const Spacer(),
              const Icon(Icons.arrow_forward, color: Color(0xFF1E293B)),
            ],
          ),
        ),
      ),
    );
  }

  void _showEduDetail(String title, String description, String imageUrl) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(30),
        child: Column(
          children: [
            Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Text(description),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, String label, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 110,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildPengaduanCard(bool isDark) {
    final api = ApiService();
    return FutureBuilder<List<Pengaduan>>(
      future: api.getPengaduanSiswa(widget.user.idUser),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        final list = snapshot.data ?? [];
        if (list.isEmpty) return const Text('Tidak ada pengaduan');
        final latest = list.first;
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFE8F0F9),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(latest.jenisPengaduan.toUpperCase(), style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                  _statusBadge(latest.status, isDark),
                ],
              ),
              const SizedBox(height: 8),
              Text(latest.subjek, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailPengaduanScreen(pengaduan: latest))),
                  child: const Text('Lihat Detail'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _statusBadge(String status, bool isDark) {
    Color color = status.toLowerCase() == 'selesai' ? Colors.green : (status.toLowerCase() == 'ditolak' ? Colors.red : Colors.orange);
    if (status.toLowerCase() == 'tindak lanjut') color = Colors.blue;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(status.toUpperCase(), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildKonselingCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(20)),
      child: const Row(
        children: [
          CircleAvatar(backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=32')),
          SizedBox(width: 12),
          Text('Belum ada jadwal terdekat', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}