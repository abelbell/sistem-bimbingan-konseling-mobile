import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/theme_provider.dart';
import '../services/api_service.dart';
import '../models/guru_bk.dart';
import '../models/user.dart';
import 'chat_screen.dart';

class PilihGuruScreen extends StatefulWidget {
  final User user;

  const PilihGuruScreen({Key? key, required this.user}) : super(key: key);

  @override
  State<PilihGuruScreen> createState() => _PilihGuruScreenState();
}

class _PilihGuruScreenState extends State<PilihGuruScreen> {
  final ApiService api = ApiService();
  List<GuruBK> guruList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchGuru();
  }

  void _fetchGuru() async {
    try {
      final list = await api.getAllGuru();
      setState(() {
        guruList = list;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF0F5FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A237E)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Pilih Konselor',
          style: TextStyle(color: Color(0xFF1A237E), fontWeight: FontWeight.bold),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10),
                      ],
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline, color: Color(0xFF3F51B5)),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Silakan pilih Guru BK yang ingin Anda hubungi untuk berkonsultasi.',
                            style: TextStyle(fontSize: 13, color: Colors.grey),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.0),
                  child: Text(
                    'Daftar Konselor Tersedia',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A237E)),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: guruList.isEmpty 
                    ? const Center(child: Text('Tidak ada guru tersedia'))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        itemCount: guruList.length,
                        itemBuilder: (context, index) {
                          final guru = guruList[index];
                          return _buildGuruCard(guru, isDark);
                        },
                      ),
                ),
              ],
            ),
    );
  }

  Widget _buildGuruCard(GuruBK guru, bool isDark) {
    bool isOnline = (guru.status?.toLowerCase() == 'online');
    
    // Logika pemilihan gambar berdasarkan nama
    ImageProvider profileImage;
    if (guru.nama.contains('Siti Aminah')) {
      profileImage = const AssetImage('assets/images/gurubk1.jpeg');
    } else if (guru.nama.contains('Andi Wijaya')) {
      profileImage = const AssetImage('assets/images/gurubk2.jpeg');
    } else {
      profileImage = const NetworkImage('https://i.pravatar.cc/150?img=32');
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          radius: 30,
          backgroundColor: const Color(0xFFE8F0F9),
          backgroundImage: profileImage,
        ),
        title: Text(
          guru.nama,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1A237E)),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('NIP: ${guru.nip}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: isOnline ? Colors.green : Colors.grey, 
                    shape: BoxShape.circle
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  isOnline ? 'Online' : 'Offline', 
                  style: TextStyle(
                    color: isOnline ? Colors.green : Colors.grey, 
                    fontSize: 11, 
                    fontWeight: FontWeight.bold
                  )
                ),
              ],
            ),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF3F51B5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.chat_bubble_outline, color: Colors.white, size: 20),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChatScreen(
                user: widget.user,
                receiverId: guru.idUser,
                receiverName: guru.nama,
                receiverPhoto: guru.foto, // Teruskan foto ke layar chat
              ),
            ),
          );
        },
      ),
    );
  }
}
