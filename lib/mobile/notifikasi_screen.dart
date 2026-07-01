import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/theme_provider.dart';

class NotifikasiScreen extends StatefulWidget {
  const NotifikasiScreen({Key? key}) : super(key: key);

  @override
  _NotifikasiScreenState createState() => _NotifikasiScreenState();
}

class _NotifikasiScreenState extends State<NotifikasiScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool pushNotify = true;
  bool emailNotify = false;
  bool counselingReminders = true;
  bool reportUpdates = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Theme.of(context).iconTheme.color),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Pemberitahuan',
          style: TextStyle(
            color: Theme.of(context).textTheme.bodyLarge?.color,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF3F51B5),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFF3F51B5),
          tabs: const [
            Tab(text: 'Daftar Notifikasi'),
            Tab(text: 'Pengaturan'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildNotificationList(),
          _buildSettingsList(themeProvider),
        ],
      ),
    );
  }

  Widget _buildNotificationList() {
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        _notificationItem(
          'Jadwal Disetujui',
          'Permintaan konseling Anda dengan Ibu Siti Aminah telah disetujui untuk besok jam 09:00.',
          'Baru saja',
          Icons.event_available,
          Colors.green,
          isDark,
        ),
        _notificationItem(
          'Tanggapan Baru',
          'Guru BK memberikan tanggapan pada laporan "Kendala Akses Perpustakaan".',
          '2 jam yang lalu',
          Icons.comment_outlined,
          Colors.blue,
          isDark,
        ),
        _notificationItem(
          'Status Diperbarui',
          'Laporan Anda mengenai "Fasilitas Kelas" kini berstatus Selesai.',
          'Kemarin',
          Icons.check_circle_outline,
          Colors.purple,
          isDark,
        ),
      ],
    );
  }

  Widget _notificationItem(String title, String desc, String time, IconData icon, Color color, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 10)],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withAlpha(26), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    Text(time, style: const TextStyle(color: Colors.grey, fontSize: 10)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(desc, style: const TextStyle(color: Colors.grey, fontSize: 12, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsList(ThemeProvider themeProvider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Kelola bagaimana Anda menerima pemberitahuan tentang jadwal konseling dan pembaruan akademik.',
            style: TextStyle(color: Colors.grey, fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 32),
          _buildNotifyTile(
            Icons.notifications_active_outlined,
            'Push Notifications',
            'Terima peringatan langsung di perangkat Anda.',
            pushNotify,
            (val) => setState(() => pushNotify = val),
          ),
          _buildNotifyTile(
            Icons.email_outlined,
            'Email Notifications',
            'Update berkala melalui alamat email sekolah.',
            emailNotify,
            (val) => setState(() => emailNotify = val),
          ),
          _buildNotifyTile(
            Icons.calendar_today_outlined,
            'Counseling Reminders',
            'Ingatkan saya 30 menit sebelum sesi dimulai.',
            counselingReminders,
            (val) => setState(() => counselingReminders = val),
          ),
          _buildNotifyTile(
            Icons.description_outlined,
            'Report Updates',
            'Notifikasi saat laporan bimbingan tersedia.',
            reportUpdates,
            (val) => setState(() => reportUpdates = val),
          ),
          const SizedBox(height: 32),
          // TOMBOL MODA TENANG (DARK MODE)
          InkWell(
            onTap: () {
              themeProvider.toggleTheme(!themeProvider.isDarkMode);
            },
            borderRadius: BorderRadius.circular(24),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: themeProvider.isDarkMode 
                    ? const Color(0xFF1E1E1E) 
                    : const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(24),
                border: themeProvider.isDarkMode 
                    ? Border.all(color: const Color(0xFF3F51B5), width: 2)
                    : null,
              ),
              child: Column(
                children: [
                  Icon(
                    themeProvider.isDarkMode ? Icons.wb_sunny_outlined : Icons.nights_stay_outlined,
                    color: const Color(0xFF3F51B5),
                    size: 30,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    themeProvider.isDarkMode ? 'Matikan Mode Malam' : 'Moda Tenang (Malam)',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    themeProvider.isDarkMode 
                        ? 'Klik untuk kembali ke tampilan terang.'
                        : 'Pemberitahuan akan disenyapkan dan tampilan berubah menjadi gelap untuk kenyamanan mata Anda.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey, fontSize: 13, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 40),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3F51B5),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Simpan Perubahan', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotifyTile(IconData icon, String title, String subtitle, bool value, Function(bool) onChanged) {
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFE8F0F9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark ? Colors.black26 : Colors.white, 
              shape: BoxShape.circle
            ),
            child: Icon(icon, color: const Color(0xFF3F51B5), size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 11)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF3F51B5),
          ),
        ],
      ),
    );
  }
}
