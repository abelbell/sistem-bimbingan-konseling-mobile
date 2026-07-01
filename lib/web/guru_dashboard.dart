import 'dart:async';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../services/api_service.dart';
import '../../models/pengaduan.dart';
import '../../models/jadwal.dart';
import '../../models/siswa.dart';
import '../../models/chat_message.dart';
import '../../models/konseling.dart';
import 'package:provider/provider.dart';
import '../../services/user_provider.dart';
import 'detail_pengaduan_web.dart';

class GuruDashboard extends StatefulWidget {
  const GuruDashboard({super.key});

  @override
  State<GuruDashboard> createState() => _GuruDashboardState();
}

class _GuruDashboardState extends State<GuruDashboard> {
  final ApiService api = ApiService();
  final TextEditingController _searchController = TextEditingController();
  
  List<Pengaduan> pengaduanList = [];
  List<Konseling> jadwalList = [];
  List<Siswa> siswaList = [];
  List<Konseling> riwayatKonseling = [];
  List<ChatMessage> chatLogs = [];
  Siswa? _selectedChatSiswa;
  final TextEditingController _chatInputController = TextEditingController();
  Timer? _chatTimer;
  bool isChatLoading = false;
  
  bool isLoading = true;
  String _searchQuery = "";
  int _selectedIndex = 0;
  String guruStatus = "Online";

  String _selectedCategoryFilter = "Semua";
  String _selectedStatusFilter = "Semua";

  @override
  void initState() {
    super.initState();
    fetchData();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _chatTimer?.cancel();
    super.dispose();
  }

  void _startChatPolling() {
    _chatTimer?.cancel();
    _chatTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (_selectedIndex == 6 && _selectedChatSiswa != null) {
        _refreshChat();
      }
    });
  }

  Future<void> _refreshChat() async {
    if (_selectedChatSiswa == null) return;
    try {
      final user = Provider.of<UserProvider>(context, listen: false).user;
      final messages = await api.getChatMessages(
        user?.idUser ?? 0,
        _selectedChatSiswa!.idUser
      );
      if (mounted) {
        setState(() {
          chatLogs = messages;
        });
      }
    } catch (e) {
      debugPrint("Error refreshing chat: $e");
    }
  }

  void fetchData() async {
    setState(() => isLoading = true);
    try {
      final pList = await api.getAllPengaduan();
      final jList = await api.getAllJadwal();
      final sList = await api.getAllSiswa();
      final kList = await api.getAllKonseling();

      setState(() {
        pengaduanList = pList;
        jadwalList = jList;
        siswaList = sList;
        riwayatKonseling = kList;
        isLoading = false;
      });
    } catch (e) {
      debugPrint("Error fetching data: $e");
      setState(() => isLoading = false);
    }
  }

  String getSiswaName(int idSiswa) {
    try {
      final siswa = siswaList.firstWhere((s) => s.idSiswa == idSiswa);
      return siswa.nama;
    } catch (e) {
      return 'Siswa #$idSiswa';
    }
  }

  Future<void> _exportToPDF() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            pw.Header(
              level: 0,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Laporan Pengaduan BK - SMAN 1 Petungkriono', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 18)),
                  pw.Text(DateTime.now().toString().substring(0, 10)),
                ],
              ),
            ),
            pw.SizedBox(height: 20),
            pw.TableHelper.fromTextArray(
              headers: ['No', 'Nama Siswa', 'Subjek', 'Kategori', 'Status', 'Tanggal'],
              data: List.generate(pengaduanList.length, (index) {
                final p = pengaduanList[index];
                return [
                  (index + 1).toString(),
                  p.namaSiswa ?? getSiswaName(p.idSiswa),
                  p.subjek,
                  p.jenisPengaduan,
                  p.status,
                  p.tanggal?.toString().substring(0, 10) ?? '-',
                ];
              }),
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final userName = userProvider.user?.nama ?? userProvider.user?.username ?? 'Guru BK';

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: Row(
        children: [
          _buildSidebar(),
          Expanded(
            child: Column(
              children: [
                _buildHeader(userName),
                Expanded(
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : SingleChildScrollView(
                          padding: const EdgeInsets.all(32),
                          child: _buildMainView(),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(51), blurRadius: 15, offset: const Offset(5, 0)),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
            child: Row(
              children: [
                Image.asset('assets/images/logo_sma.png', width: 45),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'BK PORTAL',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20, letterSpacing: 1.2),
                      ),
                      Text(
                        'SMAN 1 Petungkriono',
                        style: TextStyle(color: Colors.white60, fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white10, thickness: 1, indent: 24, endIndent: 24),
          const SizedBox(height: 12),
          
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _sidebarItem(0, Icons.dashboard_rounded, 'Dashboard Overview'),
                  _sidebarItem(1, Icons.assignment_rounded, 'Manajemen Pengaduan'),
                  _sidebarItem(2, Icons.calendar_month_rounded, 'Jadwal Konseling'),
                  _sidebarItem(3, Icons.history_rounded, 'Riwayat Konseling'),
                  _sidebarItem(4, Icons.people_alt_rounded, 'Database Siswa'),
                  _sidebarItem(5, Icons.note_alt_rounded, 'Catatan BK'),
                  _sidebarItem(6, Icons.chat_bubble_rounded, 'Chat Konseling'),
                  _sidebarItem(7, Icons.analytics_rounded, 'Laporan & Statistik'),
                  _sidebarItem(8, Icons.settings_rounded, 'Pengaturan'),
                ],
              ),
            ),
          ),
          
          const Divider(color: Colors.white10, thickness: 1, indent: 24, endIndent: 24),
          _sidebarItem(99, Icons.logout_rounded, 'Logout Sistem'),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _sidebarItem(int index, IconData icon, String label) {
    bool isSelected = _selectedIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            if (index == 99) {
              Provider.of<UserProvider>(context, listen: false).logout();
              Navigator.pushReplacementNamed(context, '/login');
            } else {
              setState(() => _selectedIndex = index);
              // Refresh data saat berpindah ke tab utama untuk sinkronisasi catatan
              if (index == 0 || index == 1 || index == 5) {
                fetchData();
              }
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF3F51B5).withAlpha(51) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: isSelected ? Border.all(color: const Color(0xFF3F51B5).withAlpha(102)) : null,
            ),
            child: Row(
              children: [
                Icon(icon, color: isSelected ? const Color(0xFF3F51B5) : Colors.white60, size: 22),
                const SizedBox(width: 16),
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.white60,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 14,
                  ),
                ),
                if (isSelected) const Spacer(),
                if (isSelected) Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFF3F51B5), shape: BoxShape.circle)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(String userName) {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Row(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_getPageTitle(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Color(0xFF1E293B))),
              const Text('Selamat datang kembali di panel kontrol.', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
            ],
          ),
          const Spacer(),
          _buildStatusToggle(),
          const SizedBox(width: 24),
          _buildNotificationBell(),
          const SizedBox(width: 32),
          Row(
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(userName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B))),
                  const Text('Guru Pembimbing', style: TextStyle(color: Color(0xFF3F51B5), fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(width: 16),
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF3F51B5), width: 2),
                ),
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: const Color(0xFFEEF2FF),
                  child: Text(userName[0].toUpperCase(), style: const TextStyle(color: Color(0xFF3F51B5), fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getPageTitle() {
    switch (_selectedIndex) {
      case 0: return 'Dashboard Overview';
      case 1: return 'Manajemen Pengaduan';
      case 2: return 'Jadwal Konseling';
      case 3: return 'Riwayat Konseling';
      case 4: return 'Database Siswa';
      case 5: return 'Catatan BK';
      case 6: return 'Konseling Chat';
      case 7: return 'Laporan & Statistik';
      case 8: return 'Pengaturan';
      default: return 'BK Portal';
    }
  }

  Widget _buildNotificationBell() {
    return InkWell(
      onTap: () async {
        final notices = await api.getNotifications();
        if (!mounted) return;
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Notifikasi Terbaru'),
            content: SizedBox(
              width: 300,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: notices.map((n) => ListTile(
                  leading: const Icon(Icons.info_outline, color: Colors.blue),
                  title: Text(n['title']),
                  subtitle: Text(n['body']),
                  trailing: Text(n['time'], style: const TextStyle(fontSize: 10)),
                )).toList(),
              ),
            ),
            actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup'))],
          ),
        );
      },
      child: Stack(
        children: [
          const Icon(Icons.notifications_none_rounded, color: Color(0xFF64748B), size: 28),
          Positioned(
            right: 2,
            top: 2,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
              child: const Text('2', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusToggle() {
    return InkWell(
      onTap: () async {
        final user = Provider.of<UserProvider>(context, listen: false).user;
        String newStatus = guruStatus == "Online" ? "Offline" : "Online";
        bool success = await api.updateGuruStatus(user?.idUser ?? 0, newStatus);
        if (success) {
          setState(() {
            guruStatus = newStatus;
          });
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: guruStatus == "Online" ? Colors.green.withAlpha(20) : Colors.orange.withAlpha(20),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: guruStatus == "Online" ? Colors.green : Colors.orange),
        ),
        child: Row(
          children: [
            Container(width: 8, height: 8, decoration: BoxDecoration(color: guruStatus == "Online" ? Colors.green : Colors.orange, shape: BoxShape.circle)),
            const SizedBox(width: 12),
            Text(
              guruStatus,
              style: TextStyle(color: guruStatus == "Online" ? Colors.green : Colors.orange, fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainView() {
    switch (_selectedIndex) {
      case 0: return _buildDashboardView();
      case 1: return _buildPengaduanView();
      case 2: return _buildJadwalView();
      case 3: return _buildRiwayatView();
      case 4: return _buildDataSiswaView();
      case 5: return _buildCatatanView();
      case 6: return _buildChatView();
      case 7: return _buildLaporanView();
      case 8: return _buildSettingsView();
      default: return _buildUnderConstruction();
    }
  }

  Widget _buildUnderConstruction() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.construction_rounded, size: 80, color: Color(0xFFCBD5E1)),
          const SizedBox(height: 24),
          const Text('Halaman Sedang Dikembangkan', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
          const SizedBox(height: 8),
          const Text('Fitur ini akan segera tersedia untuk membantu tugas Anda.', style: TextStyle(color: Color(0xFF94A3B8))),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () => setState(() => _selectedIndex = 0),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF3F51B5), foregroundColor: Colors.white),
            child: const Text('Kembali ke Dashboard'),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF3F51B5), Color(0xFF7986CB)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(color: const Color(0xFF3F51B5).withAlpha(77), blurRadius: 20, offset: const Offset(0, 10)),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kelola Bimbingan Konseling dengan Mudah',
                      style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Pantau pengaduan siswa, atur jadwal konsultasi, dan berikan solusi terbaik untuk masa depan mereka.',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                    const SizedBox(height: 32),
                    Row(
                      children: [
                        ElevatedButton(
                          onPressed: () => setState(() => _selectedIndex = 1),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF3F51B5),
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Lihat Pengaduan Masuk', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 16),
                        OutlinedButton.icon(
                          onPressed: _exportToPDF,
                          icon: const Icon(Icons.download_rounded, color: Colors.white),
                          label: const Text('Unduh Laporan PDF', style: TextStyle(color: Colors.white)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.white),
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 40),
              Container(
                width: 200,
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(26),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.school_rounded, size: 100, color: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 40),
        
        Row(
          children: [
            _buildStatCard('Total Pengaduan', pengaduanList.length.toString(), Icons.assignment_late_rounded, Colors.orange),
            const SizedBox(width: 24),
            _buildStatCard('Jadwal Hari Ini', jadwalList.length.toString(), Icons.event_available_rounded, Colors.green),
            const SizedBox(width: 24),
            _buildStatCard('Total Siswa', siswaList.length.toString(), Icons.group_rounded, const Color(0xFF3F51B5)),
            const SizedBox(width: 24),
            _buildStatCard('Laporan Selesai', pengaduanList.where((p) => p.status.toLowerCase() == 'selesai').length.toString(), Icons.task_alt_rounded, Colors.purple),
          ],
        ),
        
        const SizedBox(height: 40),
        
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 20, offset: const Offset(0, 4)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(32),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Pengaduan Terbaru', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                    TextButton.icon(
                      onPressed: () => setState(() => _selectedIndex = 1),
                      icon: const Text('Semua Pengaduan'),
                      label: const Icon(Icons.arrow_forward_rounded, size: 16),
                      style: TextButton.styleFrom(foregroundColor: const Color(0xFF3F51B5)),
                    ),
                  ],
                ),
              ),
              _buildPengaduanTable(showAll: false, isEmbedded: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: color.withAlpha(26), borderRadius: BorderRadius.circular(16)),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Color(0xFF64748B), fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPengaduanView() {
    final categories = ["Semua", "Bullying", "Akademik", "Pribadi", "Lainnya"];
    final statuses = ["Semua", "Proses", "Selesai"];

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 20, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Daftar Pengaduan Siswa', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                    _buildSearchBox(),
                  ],
                ),
                const SizedBox(height: 32),
                _buildFilters("Kategori:", categories, _selectedCategoryFilter, (val) => setState(() => _selectedCategoryFilter = val)),
                const SizedBox(height: 16),
                _buildFilters("Status:  ", statuses, _selectedStatusFilter, (val) => setState(() => _selectedStatusFilter = val)),
              ],
            ),
          ),
          _buildPengaduanTable(showAll: true, isEmbedded: true),
        ],
      ),
    );
  }

  Widget _buildSearchBox() {
    return Container(
      width: 350,
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: TextField(
        controller: _searchController,
        decoration: const InputDecoration(
          hintText: 'Cari nama siswa atau subjek...',
          hintStyle: TextStyle(fontSize: 14, color: Color(0xFF94A3B8)),
          prefixIcon: Icon(Icons.search_rounded, size: 20, color: Color(0xFF94A3B8)),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }

  Widget _buildFilters(String label, List<String> items, String current, Function(String) onSelected) {
    return Row(
      children: [
        SizedBox(width: 80, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF64748B)))),
        const SizedBox(width: 12),
        Wrap(
          spacing: 8,
          children: items.map((item) => ChoiceChip(
            label: Text(item, style: TextStyle(color: current == item ? Colors.white : const Color(0xFF475569), fontSize: 12, fontWeight: FontWeight.bold)),
            selected: current == item,
            selectedColor: const Color(0xFF3F51B5),
            backgroundColor: const Color(0xFFF1F5F9),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            showCheckmark: false,
            onSelected: (selected) => onSelected(item),
          )).toList(),
        ),
      ],
    );
  }

  Widget _buildPengaduanTable({bool showAll = false, bool isEmbedded = false}) {
    final filteredList = pengaduanList.where((p) {
      bool matchSearch = p.subjek.toLowerCase().contains(_searchQuery) || (p.namaSiswa?.toLowerCase().contains(_searchQuery) ?? false);
      bool matchCat = _selectedCategoryFilter == "Semua" || p.jenisPengaduan.toLowerCase() == _selectedCategoryFilter.toLowerCase();
      bool matchStat = _selectedStatusFilter == "Semua" || p.status.toLowerCase() == _selectedStatusFilter.toLowerCase();
      return matchSearch && matchCat && matchStat;
    }).toList();

    final list = showAll ? filteredList : filteredList.take(5).toList();

    Widget tableContent = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          decoration: const BoxDecoration(
            color: Color(0xFFF8FAFC),
            border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
          ),
          child: Table(
            columnWidths: const {
              0: FlexColumnWidth(2.5), // SISWA
              1: FlexColumnWidth(3.5), // SUBJEK
              2: FlexColumnWidth(1.5), // STATUS
              3: FlexColumnWidth(1.5), // URGENSI
              4: FlexColumnWidth(2),   // TANGGAL
              5: FixedColumnWidth(100), // AKSI
            },
            children: const [
              TableRow(
                children: [
                  Text('SISWA', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF475569), fontSize: 13)),
                  Text('SUBJEK', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF475569), fontSize: 13)),
                  Text('STATUS', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF475569), fontSize: 13)),
                  Text('URGENSI', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF475569), fontSize: 13)),
                  Text('TANGGAL', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF475569), fontSize: 13)),
                  Text('AKSI', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF475569), fontSize: 13)),
                ],
              ),
            ],
          ),
        ),
        if (list.isEmpty)
          const Padding(
            padding: EdgeInsets.all(48),
            child: Center(child: Text('Belum ada data untuk ditampilkan.', style: TextStyle(color: Colors.grey))),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: list.length,
            separatorBuilder: (context, index) => const Divider(height: 1, color: Color(0xFFF1F5F9)),
            itemBuilder: (context, index) {
              final p = list[index];
              Siswa? foundSiswa;
              try {
                foundSiswa = siswaList.firstWhere((s) => s.idSiswa == p.idSiswa);
              } catch (e) {
                foundSiswa = null;
              }
              
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                child: Table(
                  columnWidths: const {
                    0: FlexColumnWidth(2.5),
                    1: FlexColumnWidth(3.5),
                    2: FlexColumnWidth(1.5),
                    3: FlexColumnWidth(1.5),
                    4: FlexColumnWidth(2),
                    5: FixedColumnWidth(100),
                  },
                  defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                  children: [
                    TableRow(
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 14, 
                              backgroundColor: const Color(0xFFEEF2FF), 
                              child: Text((p.namaSiswa ?? getSiswaName(p.idSiswa))[0].toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF3F51B5)))
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Text(p.namaSiswa ?? getSiswaName(p.idSiswa), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14))),
                          ],
                        ),
                        Text(p.subjek, style: const TextStyle(fontSize: 14)),
                        _buildBadge(p.status, p.status.toLowerCase() == 'selesai' ? Colors.green : Colors.orange),
                        _buildBadge(p.urgensi, p.urgensi.toLowerCase() == 'tinggi' ? Colors.red : (p.urgensi.toLowerCase() == 'sedang' ? Colors.orange : Colors.blue)),
                        Text(p.tanggal?.toString().substring(0, 10) ?? '-', style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
                        ElevatedButton(
                          onPressed: () async {
                            await Navigator.push(context, MaterialPageRoute(builder: (context) => DetailPengaduanWeb(pengaduan: p, siswa: foundSiswa)));
                            fetchData();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEEF2FF),
                            foregroundColor: const Color(0xFF3F51B5),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('Detail', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );

    if (isEmbedded) {
      return tableContent;
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 20, offset: const Offset(0, 4)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: tableContent,
      ),
    );
  }

  Widget _buildBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withAlpha(26), borderRadius: BorderRadius.circular(20)),
      child: Text(label.toUpperCase(), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
    );
  }

  Widget _buildJadwalView() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Jadwal Konseling Terjadwal', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)), const SizedBox(height: 24), _buildJadwalTable()]);
  
  Widget _buildRiwayatView() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Riwayat Sesi Konseling', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)), const SizedBox(height: 24), _buildRiwayatTable()]);

  Widget _buildDataSiswaView() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Database Seluruh Siswa', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)), const SizedBox(height: 24), _buildSiswaTable()]);

  Widget _buildCatatanView() {
    // Gabungkan catatan dari riwayat konseling dan catatan internal dari pengaduan
    final catatanKonseling = riwayatKonseling.where((k) => k.catatanGuru != null && k.catatanGuru!.isNotEmpty).map((k) => {
      'tipe': 'Konseling Tatap Muka',
      'nama': k.namaSiswa ?? getSiswaName(k.idSiswa),
      'tanggal': k.jadwalKonseling?.toString().substring(0, 10) ?? '-',
      'catatan': k.catatanGuru,
      'color': Colors.blue,
      'icon': Icons.people_outline,
    }).toList();

    final catatanPengaduan = pengaduanList.where((p) => p.catatanGuru != null && p.catatanGuru!.trim().isNotEmpty).map((p) => {
      'tipe': 'Catatan Pengaduan',
      'nama': p.namaSiswa ?? getSiswaName(p.idSiswa),
      'tanggal': p.tanggal?.toString().substring(0, 10) ?? '-',
      'catatan': p.catatanGuru,
      'color': Colors.amber,
      'icon': Icons.assignment_outlined,
    }).toList();

    final semuaCatatan = [...catatanKonseling, ...catatanPengaduan];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Catatan & Jurnal BK', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('Kumpulan seluruh catatan bimbingan dan tindak lanjut pengaduan.', style: TextStyle(color: Colors.grey, fontSize: 14)),
        const SizedBox(height: 24),
        if (semuaCatatan.isEmpty)
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 60),
                Icon(Icons.note_alt_outlined, size: 80, color: Colors.grey[300]),
                const SizedBox(height: 16),
                const Text('Belum ada catatan konseling atau pengaduan.', style: TextStyle(color: Colors.grey, fontSize: 16)),
              ],
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 24,
              mainAxisSpacing: 24,
              childAspectRatio: 1.3,
            ),
            itemCount: semuaCatatan.length,
            itemBuilder: (context, index) {
              final c = semuaCatatan[index];
              return Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white, 
                  borderRadius: BorderRadius.circular(16), 
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: (c['color'] as Color).withAlpha(30), borderRadius: BorderRadius.circular(8)),
                          child: Row(
                            children: [
                              Icon(c['icon'] as IconData, size: 12, color: c['color'] as Color),
                              const SizedBox(width: 4),
                              Text(c['tipe'] as String, style: TextStyle(color: c['color'] as Color, fontSize: 10, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        Text(c['tanggal'] as String, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text('Siswa: ${c['nama']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Text(
                        c['catatan'] as String, 
                        style: const TextStyle(color: Color(0xFF64748B), fontSize: 13, height: 1.5), 
                        maxLines: 3, 
                        overflow: TextOverflow.ellipsis
                      )
                    ),
                    const SizedBox(height: 8),
                    Divider(color: Colors.grey[100]),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          _showDetailCatatan(c['nama'] as String, c['catatan'] as String, c['tipe'] as String);
                        }, 
                        child: const Text('Detail')
                      )
                    )
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  void _showDetailCatatan(String nama, String catatan, String tipe) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Catatan $tipe'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Siswa: $nama', style: const TextStyle(fontWeight: FontWeight.bold)),
            const Divider(),
            const SizedBox(height: 8),
            Text(catatan),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup'))],
      ),
    );
  }

  Widget _buildChatView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Konseling Chat Interaktif', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        Container(
          height: 600,
          decoration: BoxDecoration(
            color: Colors.white, 
            borderRadius: BorderRadius.circular(20), 
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 20, offset: const Offset(0, 4))],
          ),
          child: Row(
            children: [
              // DAFTAR SISWA (KIRI)
              Container(
                width: 320,
                decoration: const BoxDecoration(border: Border(right: BorderSide(color: Color(0xFFE2E8F0)))),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Cari percakapan...',
                          prefixIcon: const Icon(Icons.search, size: 20),
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          contentPadding: const EdgeInsets.symmetric(vertical: 0),
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        itemCount: siswaList.length,
                        separatorBuilder: (_, __) => const Divider(height: 1, indent: 70),
                        itemBuilder: (context, index) {
                          final s = siswaList[index];
                          bool isSelected = _selectedChatSiswa?.idSiswa == s.idSiswa;
                          return ListTile(
                            selected: isSelected,
                            selectedTileColor: const Color(0xFFF1F5F9),
                            leading: CircleAvatar(
                              backgroundColor: Color((s.nama.hashCode * 0xFFFFFF).toInt()).withAlpha(255).withValues(alpha: 0.2), 
                              child: Text(s.nama[0].toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold))
                            ),
                            title: Text(s.nama, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            subtitle: const Text('Klik untuk mulai bimbingan', maxLines: 1, style: TextStyle(fontSize: 12)),
                            onTap: () async {
                               setState(() {
                                 _selectedChatSiswa = s;
                                 isChatLoading = true;
                               });
                               // Ambil log chat asli dari API
                               final user = Provider.of<UserProvider>(context, listen: false).user;
                               final messages = await api.getChatMessages(
                                 user?.idUser ?? 0, 
                                 s.idUser
                               );
                               setState(() {
                                 chatLogs = messages;
                                 isChatLoading = false;
                               });
                               _startChatPolling();
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              
              // AREA PESAN (KANAN)
              Expanded(
                child: _selectedChatSiswa == null 
                  ? _buildChatPlaceholder()
                  : isChatLoading 
                    ? const Center(child: CircularProgressIndicator())
                    : _buildChatInterface(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChatPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.chat_bubble_outline_rounded, size: 80, color: Color(0xFFCBD5E1)),
        SizedBox(height: 24),
        Text('Pilih percakapan untuk memulai bimbingan', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 16)),
        SizedBox(height: 8),
        Text('Semua percakapan bersifat rahasia dan profesional.', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12)),
      ],
    );
  }

  Widget _buildChatInterface() {
    return Column(
      children: [
        // Header Chat
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0)))),
          child: Row(
            children: [
              CircleAvatar(child: Text(_selectedChatSiswa!.nama[0])),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_selectedChatSiswa!.nama, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const Text('Online', style: TextStyle(color: Colors.green, fontSize: 12)),
                ],
              ),
            ],
          ),
        ),
        
        // Daftar Pesan
        Expanded(
          child: Container(
            color: const Color(0xFFF8FAFC),
            child: chatLogs.isEmpty 
              ? const Center(child: Text('Belum ada percakapan. Sapa siswa untuk memulai.', style: TextStyle(color: Colors.grey)))
              : ListView.builder(
                  padding: const EdgeInsets.all(24),
                  reverse: true,
                  itemCount: chatLogs.length,
                  itemBuilder: (context, index) {
                    final msg = chatLogs.reversed.toList()[index];
                    final user = Provider.of<UserProvider>(context, listen: false).user;
                    bool isMe = msg.senderId == user?.idUser;
                    return _buildChatBubble(msg.message, isMe, msg.timestamp);
                  },
                ),
          ),
        ),
        
        // Input Chat
        Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Color(0xFFE2E8F0)))),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _chatInputController,
                  decoration: InputDecoration(
                    hintText: 'Tulis pesan bimbingan...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    filled: true,
                    fillColor: const Color(0xFFF1F5F9),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              IconButton(
                icon: const Icon(Icons.send_rounded, color: Color(0xFF3F51B5)),
                onPressed: () async {
                  if (_chatInputController.text.trim().isEmpty) return;
                  
                  final user = Provider.of<UserProvider>(context, listen: false).user;
                  final newMsg = ChatMessage(
                    senderId: user?.idUser ?? 0,
                    receiverId: _selectedChatSiswa!.idUser,
                    message: _chatInputController.text,
                    timestamp: DateTime.now(),
                    senderRole: 'guru',
                    isAnonim: false,
                  );
                  
                  bool success = await api.sendMessage(newMsg);
                  if (success) {
                    setState(() {
                      chatLogs.add(newMsg);
                      _chatInputController.clear();
                    });
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChatBubble(String text, bool isMe, DateTime time) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: const BoxConstraints(maxWidth: 400),
        decoration: BoxDecoration(
          color: isMe ? const Color(0xFF3F51B5) : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMe ? 16 : 0),
            bottomRight: Radius.circular(isMe ? 0 : 16),
          ),
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 5)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text, style: TextStyle(color: isMe ? Colors.white : Colors.black87)),
            const SizedBox(height: 4),
            Text('${time.hour}:${time.minute.toString().padLeft(2, '0')}', style: TextStyle(color: isMe ? Colors.white70 : Colors.grey, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildLaporanView() => Column(
    crossAxisAlignment: CrossAxisAlignment.start, 
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Laporan & Statistik Tahunan', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          ElevatedButton.icon(
            onPressed: _exportToPDF,
            icon: const Icon(Icons.picture_as_pdf_rounded),
            label: const Text('Ekspor Laporan PDF'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700, foregroundColor: Colors.white),
          ),
        ],
      ),
      const SizedBox(height: 24), 
      _buildLaporanContent()
    ]
  );

  Widget _buildSettingsView() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Pengaturan Akun & Sistem', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)), const SizedBox(height: 24), _buildSettingsContent()]);

  Widget _buildJadwalTable() {
    // Filter hanya yang belum selesai (pending atau disetujui) untuk tampilan Jadwal
    final listTampil = jadwalList.where((j) => j.status != 'selesai').toList();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 10)]),
      child: DataTable(
        horizontalMargin: 24,
        headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
        columns: const [DataColumn(label: Text('NAMA SISWA')), DataColumn(label: Text('TANGGAL')), DataColumn(label: Text('WAKTU')), DataColumn(label: Text('STATUS')), DataColumn(label: Text('AKSI'))],
        rows: listTampil.isEmpty
            ? [const DataRow(cells: [DataCell(Text('-')), DataCell(Text('Belum ada jadwal')), DataCell(Text('-')), DataCell(Text('-')), DataCell(Text('-'))])]
            : listTampil.map((j) => DataRow(cells: [
                DataCell(Text(j.namaSiswa ?? getSiswaName(j.idSiswa))), 
                DataCell(Text(j.jadwalKonseling?.toString().substring(0, 10) ?? '-')), 
                DataCell(Text(j.tempatAtauLink ?? '-')), 
                DataCell(_buildBadge(j.status, j.status == 'disetujui' ? Colors.green : (j.status == 'pending' ? Colors.orange : Colors.red))),
                DataCell(Row(children: [
                  IconButton(
                    icon: const Icon(Icons.check_circle_outline, color: Colors.green), 
                    onPressed: () async {
                      if (j.idKonseling == null || j.idKonseling == 0) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error: ID Jadwal tidak ditemukan')));
                        return;
                      }
                      bool success = await api.updateJadwalStatus(j.idKonseling!, 'disetujui');
                      if(success) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Jadwal disetujui')));
                        fetchData();
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menyetujui jadwal')));
                      }
                    }
                  ),
                  IconButton(
                    icon: const Icon(Icons.cancel_outlined, color: Colors.red), 
                    onPressed: () async {
                      if (j.idKonseling == null || j.idKonseling == 0) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error: ID Jadwal tidak ditemukan')));
                        return;
                      }
                      bool success = await api.updateJadwalStatus(j.idKonseling!, 'dibatalkan');
                      if(success) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Jadwal dibatalkan')));
                        fetchData();
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal membatalkan jadwal')));
                      }
                    }
                  ),
                ]))
              ])).toList(),
      ),
    );
  }

  Widget _buildRiwayatTable() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 10)]),
      child: DataTable(
        horizontalMargin: 24,
        headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
        columns: const [DataColumn(label: Text('SISWA')), DataColumn(label: Text('TANGGAL')), DataColumn(label: Text('HASIL KONSELING')), DataColumn(label: Text('AKSI'))],
        rows: riwayatKonseling.isEmpty
            ? [const DataRow(cells: [DataCell(Text('-')), DataCell(Text('Belum ada riwayat')), DataCell(Text('-')), DataCell(Text('-'))])]
            : riwayatKonseling.map((k) => DataRow(cells: [
                DataCell(Text(k.namaSiswa ?? getSiswaName(k.idSiswa))), 
                DataCell(Text(k.jadwalKonseling?.toString().substring(0, 10) ?? '-')), 
                DataCell(SizedBox(
                  width: 200,
                  child: Text(k.catatanGuru ?? 'Belum ada catatan', 
                    style: TextStyle(color: k.catatanGuru == null ? Colors.grey : Colors.black, fontSize: 13, fontStyle: k.catatanGuru == null ? FontStyle.italic : FontStyle.normal),
                    overflow: TextOverflow.ellipsis
                  ),
                )),
                DataCell(Row(
                  children: [
                    IconButton(icon: const Icon(Icons.visibility_outlined, color: Colors.indigo, size: 20), onPressed: (){
                      _showRiwayatDetail(k);
                    }),
                    IconButton(icon: const Icon(Icons.edit_note_rounded, color: Colors.blue, size: 20), onPressed: (){
                      _showAddNoteKonselingDialog(k);
                    }),
                  ],
                ))
              ])).toList(),
      ),
    );
  }

  void _showAddNoteKonselingDialog(Konseling k) {
    final controller = TextEditingController(text: k.catatanGuru);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Catatan Konseling: ${k.namaSiswa ?? getSiswaName(k.idSiswa)}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Berikan hasil atau kesimpulan dari sesi konseling ini.', style: TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: 'Tuliskan catatan di sini...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              // Buat objek konseling baru dengan catatan
              final updatedK = Konseling(
                idKonseling: k.idKonseling,
                idSiswa: k.idSiswa,
                idGuru: k.idGuru,
                status: k.status,
                jadwalKonseling: k.jadwalKonseling,
                tempatAtauLink: k.tempatAtauLink,
                namaSiswa: k.namaSiswa,
                namaGuru: k.namaGuru,
                catatanGuru: controller.text,
              );
              
              bool success = await api.updateKonseling(updatedK);
              if (success) {
                if (mounted) Navigator.pop(context);
                fetchData();
              }
            },
            child: const Text('Simpan'),
          )
        ],
      ),
    );
  }

  void _showEditSiswaDialog(Siswa s) {
    final namaController = TextEditingController(text: s.nama);
    final kelasController = TextEditingController(text: s.kelas);
    final kontakController = TextEditingController(text: s.kontak);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Data Siswa: ${s.nama}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: namaController, decoration: const InputDecoration(labelText: 'Nama')),
            TextField(controller: kelasController, decoration: const InputDecoration(labelText: 'Kelas')),
            TextField(controller: kontakController, decoration: const InputDecoration(labelText: 'Kontak')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              s.nama = namaController.text;
              s.kelas = kelasController.text;
              s.kontak = kontakController.text;
              bool success = await api.updateSiswa(s);
              if (success) {
                if (mounted) Navigator.pop(context);
                fetchData();
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _showRiwayatDetail(Konseling k) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Detail Konseling: ${k.namaSiswa ?? getSiswaName(k.idSiswa)}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tanggal: ${k.jadwalKonseling?.toString().substring(0, 10) ?? "-"}'),
            const SizedBox(height: 8),
            const Text('Catatan Guru:', style: TextStyle(fontWeight: FontWeight.bold)),
            Text(k.catatanGuru ?? 'Tidak ada catatan.'),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup'))],
      ),
    );
  }

  Widget _buildSiswaTable() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 10)]),
      child: DataTable(
        horizontalMargin: 24,
        headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
        columns: const [DataColumn(label: Text('NIS')), DataColumn(label: Text('NAMA SISWA')), DataColumn(label: Text('KELAS')), DataColumn(label: Text('KONTAK')), DataColumn(label: Text('AKSI'))],
        rows: siswaList.isEmpty
            ? [const DataRow(cells: [DataCell(Text('-')), DataCell(Text('Data kosong')), DataCell(Text('-')), DataCell(Text('-')), DataCell(Text('-'))])]
            : siswaList.map((s) => DataRow(cells: [
                DataCell(Text(s.nis)), 
                DataCell(Text(s.nama)), 
                DataCell(Text(s.kelas)), 
                DataCell(Text(s.kontak)),
                DataCell(Row(children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, color: Colors.blue, size: 20), 
                    onPressed: () {
                      _showEditSiswaDialog(s);
                    }
                  ),
                  IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20), onPressed: () async {
                    bool? confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Hapus Siswa'),
                        content: Text('Yakin ingin menghapus ${s.nama}?'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
                          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus', style: TextStyle(color: Colors.red))),
                        ],
                      ),
                    );
                    if(confirm == true) {
                      bool success = await api.deleteSiswa(s.idSiswa);
                      if(success) fetchData();
                    }
                  }),
                ]))
              ])).toList(),
      ),
    );
  }


  Widget _buildLaporanContent() {
    final bullyingCount = pengaduanList.where((p) => p.jenisPengaduan.toLowerCase() == 'bullying').length;
    final akademikCount = pengaduanList.where((p) => p.jenisPengaduan.toLowerCase() == 'akademik').length;
    final pribadiCount = pengaduanList.where((p) => p.jenisPengaduan.toLowerCase() == 'pribadi').length;
    final lainnyaCount = pengaduanList.where((p) => p.jenisPengaduan.toLowerCase() == 'lainnya').length;

    return Column(
      children: [
        Row(
          children: [
            _buildStatCard('Aduan Masuk (Total)', pengaduanList.length.toString(), Icons.trending_up, Colors.red),
            const SizedBox(width: 24),
            _buildStatCard('Selesai Diproses', pengaduanList.where((p) => p.status.toLowerCase() == 'selesai').length.toString(), Icons.done_all, Colors.green),
            const SizedBox(width: 24),
            _buildStatCard('Sesi Konseling', riwayatKonseling.length.toString(), Icons.people_outline, Colors.blue),
          ],
        ),
        const SizedBox(height: 32),
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 15)]),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Distribusi Kategori Pengaduan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              _buildProgressRow('Bullying', bullyingCount, pengaduanList.length, Colors.red),
              const SizedBox(height: 16),
              _buildProgressRow('Akademik', akademikCount, pengaduanList.length, Colors.blue),
              const SizedBox(height: 16),
              _buildProgressRow('Pribadi', pribadiCount, pengaduanList.length, Colors.orange),
              const SizedBox(height: 16),
              _buildProgressRow('Lainnya', lainnyaCount, pengaduanList.length, Colors.grey),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProgressRow(String label, int count, int total, Color color) {
    double percent = total == 0 ? 0 : count / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text('$count Aduan (${(percent * 100).toStringAsFixed(1)}%)', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: percent,
            backgroundColor: color.withAlpha(30),
            color: color,
            minHeight: 10,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsContent() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 15)]),
      child: Column(
        children: [
          _buildSettingsTile(Icons.person_outline, 'Informasi Profil', 'Kelola nama, NIP, dan jabatan', () {
            _showSettingsDialog('Edit Profil', 'Anda dapat mengubah informasi profil Anda di sini.');
          }),
          const Divider(),
          _buildSettingsTile(Icons.security_outlined, 'Keamanan', 'Ganti password dan autentikasi', () {
             _showSettingsDialog('Keamanan', 'Fitur ganti password akan segera tersedia.');
          }),
          const Divider(),
          _buildSettingsTile(Icons.notifications_active_outlined, 'Notifikasi', 'Atur peringatan pengaduan baru', () {
             _showSettingsDialog('Notifikasi', 'Pengaturan notifikasi sedang dalam pengembangan.');
          }),
          const Divider(),
          _buildSettingsTile(Icons.help_outline, 'Pusat Bantuan', 'Panduan penggunaan sistem BK Portal', () {
             _showSettingsDialog('Bantuan', 'Silakan hubungi admin IT sekolah jika ada kendala.');
          }),
        ],
      ),
    );
  }

  Widget _buildSettingsTile(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: const Color(0xFF3F51B5)),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: onTap,
    );
  }

  void _showSettingsDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup'))],
      ),
    );
  }
}
