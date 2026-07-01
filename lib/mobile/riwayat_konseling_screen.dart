import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bk_pengaduan/services/theme_provider.dart';
import 'package:bk_pengaduan/services/api_service.dart';
import 'package:bk_pengaduan/services/user_provider.dart';
import 'package:bk_pengaduan/models/pengaduan.dart';
import 'package:bk_pengaduan/models/konseling.dart';
import 'package:bk_pengaduan/mobile/profile_screen.dart';
import 'package:bk_pengaduan/mobile/detail_pengaduan_screen.dart';
import 'package:bk_pengaduan/mobile/add_pengaduan_screen.dart';

class RiwayatKonselingScreen extends StatefulWidget {
  final int initialTabIndex;
  const RiwayatKonselingScreen({super.key, this.initialTabIndex = 0});

  @override
  State<RiwayatKonselingScreen> createState() => _RiwayatKonselingScreenState();
}

class _RiwayatKonselingScreenState extends State<RiwayatKonselingScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ApiService api = ApiService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this, initialIndex: widget.initialTabIndex);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;
    final userId = Provider.of<UserProvider>(context).idUser;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF0F5FF),
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        elevation: 0,
        title: Text(
          'Riwayat Aktivitas',
          style: TextStyle(color: isDark ? Colors.white : Colors.black, fontWeight: FontWeight.bold),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF3F51B5),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFF3F51B5),
          tabs: const [
            Tab(text: 'Pengaduan'),
            Tab(text: 'Konseling'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPengaduanList(isDark, userId),
          _buildKonselingList(isDark, userId),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF3F51B5),
        unselectedItemColor: Colors.grey,
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        onTap: (index) {
          if (index == 0) {
            Navigator.popUntil(context, (route) => route.isFirst);
          } else if (index == 1) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => AddPengaduanScreen(idSiswa: userId)));
          } else if (index == 3) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Beranda'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: 'Konseling'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Riwayat'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }

  Widget _buildPengaduanList(bool isDark, int userId) {
    return RefreshIndicator(
      onRefresh: () async {
        setState(() {});
      },
      child: FutureBuilder<List<Pengaduan>>(
        // MENGGUNAKAN getAllPengaduan agar lebih akurat berdasarkan token login
        future: api.getAllPengaduan(), 
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          
          final list = snapshot.data ?? [];
          if (list.isEmpty) {
            return ListView(
              children: [
                SizedBox(height: MediaQuery.of(context).size.height * 0.3),
                const Center(child: Text('Belum ada riwayat pengaduan.')),
              ],
            );
          }
          
          // Filter hanya pengaduan milik siswa ini (jika API mengembalikan semua)
          final filteredList = list.where((p) => p.idSiswa == userId).toList();
          if (filteredList.isEmpty && list.isNotEmpty) {
             // Jika API sudah memfilter di backend, gunakan list asli
             return _buildListView(list, isDark);
          }
          
          return _buildListView(filteredList.isEmpty ? list : filteredList, isDark);
        },
      ),
    );
  }

  Widget _buildListView(List<Pengaduan> list, bool isDark) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final p = list[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade100),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(p.jenisPengaduan, style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                  _statusBadge(p.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(p.subjek, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 4),
              Text(p.isiPengaduan, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.grey, fontSize: 13)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${p.tanggal?.day ?? 0}/${p.tanggal?.month ?? 0}/${p.tanggal?.year ?? 0}', style: const TextStyle(color: Colors.grey, fontSize: 11)),
                  InkWell(
                    onTap: () async {
                      await Navigator.push(context, MaterialPageRoute(builder: (_) => DetailPengaduanScreen(pengaduan: p)));
                      setState(() {});
                    },
                    child: const Text('Detail >', style: TextStyle(color: Color(0xFF3F51B5), fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildKonselingList(bool isDark, int userId) {
    return FutureBuilder<List<Konseling>>(
      future: api.getKonselingSiswa(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        final list = snapshot.data ?? [];
        if (list.isEmpty) return const Center(child: Text('Belum ada riwayat konseling.'));

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: list.length,
          itemBuilder: (context, index) {
            final k = list[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade100),
              ),
              child: Row(
                children: [
                  const CircleAvatar(backgroundColor: Color(0xFFE8F0F9), child: Icon(Icons.person, color: Color(0xFF3F51B5))),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(k.namaGuru ?? 'Guru BK', style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(k.jadwalKonseling?.toString().substring(0, 16) ?? '-', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ),
                  _statusBadge(k.status),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _statusBadge(String status) {
    Color color = Colors.grey;
    String label = status.toLowerCase();
    
    if (label == 'selesai') {
      color = Colors.green;
    } else if (label == 'ditolak') {
      color = Colors.red;
    } else if (label == 'tindak lanjut' || label == 'klarifikasi') {
      color = Colors.blue;
    } else if (label == 'proses' || label == 'menunggu') {
      color = Colors.orange;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(status.toUpperCase(), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}
