import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/siswa.dart';
import '../../models/pengaduan.dart';
import '../../models/guru_bk.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final ApiService api = ApiService();
  int _selectedIndex = 0;
  bool isLoading = true;

  String namaInstansi = 'SMAN 1 Petungkriono';
  String tahunAjaran = '2023 / 2024';
  String lastBackup = '14 Okt 2023';
  bool isMaintenanceMode = false;

  String adminName = 'Administrator';
  String adminEmail = 'admin@sman1petungkriono.sch.id';

  List<Siswa> siswaList = [];
  List<Siswa> filteredSiswa = [];
  List<Pengaduan> pengaduanList = [];
  List<Pengaduan> filteredPengaduan = [];
  List<GuruBK> guruList = [];
  List<GuruBK> filteredGuru = [];

  List<Map<String, String>> activityLogs = [
    {'user': 'Admin', 'action': 'Menghapus data siswa', 'time': '10:00 AM', 'date': '14 Okt 2023'},
    {'user': 'Guru BK', 'action': 'Menyelesaikan laporan #42', 'time': '09:15 AM', 'date': '14 Okt 2023'},
    {'user': 'Admin', 'action': 'Mengubah Tahun Ajaran', 'time': '08:00 AM', 'date': '13 Okt 2023'},
  ];

  final TextEditingController _searchSiswaController = TextEditingController();
  final TextEditingController _searchPengaduanController = TextEditingController();
  final TextEditingController _searchGuruController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchData();
    _searchSiswaController.addListener(_onSearchSiswaChanged);
    _searchPengaduanController.addListener(_onSearchPengaduanChanged);
    _searchGuruController.addListener(_onSearchGuruChanged);
  }

  void _onSearchSiswaChanged() {
    setState(() {
      filteredSiswa = siswaList.where((s) => s.nama.toLowerCase().contains(_searchSiswaController.text.toLowerCase()) || s.nis.contains(_searchSiswaController.text)).toList();
    });
  }

  void _onSearchPengaduanChanged() {
    setState(() {
      filteredPengaduan = pengaduanList.where((p) => p.subjek.toLowerCase().contains(_searchPengaduanController.text.toLowerCase()) || p.jenisPengaduan.toLowerCase().contains(_searchPengaduanController.text.toLowerCase())).toList();
    });
  }

  void _onSearchGuruChanged() {
    setState(() {
      filteredGuru = guruList.where((g) => g.nama.toLowerCase().contains(_searchGuruController.text.toLowerCase()) || g.nip.contains(_searchGuruController.text)).toList();
    });
  }

  void fetchData() async {
    setState(() => isLoading = true);
    try {
      final sList = await api.getAllSiswa();
      final pList = await api.getAllPengaduan();
      final gList = await api.getAllGuru();
      setState(() {
        siswaList = sList;
        filteredSiswa = sList;
        pengaduanList = pList;
        filteredPengaduan = pList;
        guruList = gList;
        filteredGuru = gList;
        isLoading = false;
      });
    } catch (e) {
      debugPrint("Error fetching admin data: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: Row(
        children: [
          _buildSidebar(),
          Expanded(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : SingleChildScrollView(
                          padding: const EdgeInsets.all(32),
                          child: _buildMainContent(),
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
      width: 260,
      color: const Color(0xFF1E293B),
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Column(
              children: [
                Icon(Icons.admin_panel_settings, color: Colors.white, size: 48),
                SizedBox(height: 12),
                Text('Admin Panel', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                Text('SMAN 1 Petungkriono', style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
          _sidebarItem(0, Icons.dashboard_outlined, 'Dashboard'),
          _sidebarItem(1, Icons.people_outline, 'Kelola Siswa'),
          _sidebarItem(2, Icons.school_outlined, 'Kelola Guru BK'),
          _sidebarItem(3, Icons.assignment_outlined, 'Laporan Masuk'),
          _sidebarItem(5, Icons.chat_outlined, 'Monitoring Chat'),
          _sidebarItem(7, Icons.history_edu, 'Log Aktivitas'),
          _sidebarItem(4, Icons.settings_outlined, 'Pengaturan Sistem'),
          const Spacer(),
          _sidebarItem(6, Icons.logout, 'Keluar', isLogout: true),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _sidebarItem(int index, IconData icon, String label, {bool isLogout = false}) {
    bool isSelected = _selectedIndex == index;
    return ListTile(
      onTap: () {
        if (isLogout) {
          Navigator.pushReplacementNamed(context, '/login');
        } else {
          setState(() => _selectedIndex = index);
        }
      },
      leading: Icon(icon, color: isSelected ? const Color(0xFF3F51B5) : Colors.white60),
      title: Text(label, style: TextStyle(color: isSelected ? Colors.white : Colors.white60, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      selected: isSelected,
      selectedTileColor: Colors.white.withAlpha(13),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      color: Colors.white,
      child: Row(
        children: [
          Text(_getBreadcrumb(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1E293B))),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.grey),
            onPressed: () {
              _showAdminNotifications();
            },
          ),
          const SizedBox(width: 20),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') {
                Navigator.pushReplacementNamed(context, '/login');
              } else if (value == 'profile') {
                _showAdminProfileDialog();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'profile', child: Text('Profil Admin')),
              const PopupMenuItem(value: 'logout', child: Text('Keluar', style: TextStyle(color: Colors.red))),
            ],
            child: const Row(
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Administrator', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    Text('Super Admin', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
                SizedBox(width: 12),
                CircleAvatar(backgroundColor: Color(0xFF3F51B5), child: Text('A', style: TextStyle(color: Colors.white))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAdminNotifications() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Notifikasi Sistem'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(leading: Icon(Icons.info_outline), title: Text('Update Sistem'), subtitle: Text('Versi 2.0 telah tersedia.')),
            ListTile(leading: Icon(Icons.warning_amber), title: Text('Backup Data'), subtitle: Text('Terakhir dilakukan 2 hari lalu.')),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup'))],
      ),
    );
  }

  void _showAdminProfileDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Profil Administrator'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(radius: 40, backgroundColor: const Color(0xFF3F51B5), child: Text(adminName[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 32))),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Nama'),
              subtitle: Text(adminName),
            ),
            ListTile(
              leading: const Icon(Icons.email),
              title: const Text('Email'),
              subtitle: Text(adminEmail),
            ),
            const ListTile(
              leading: Icon(Icons.security),
              title: Text('Role'),
              subtitle: Text('Super Admin'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showEditProfileDialog();
            },
            child: const Text('Edit Profil'),
          ),
        ],
      ),
    );
  }

  void _showEditProfileDialog() {
    final nameController = TextEditingController(text: adminName);
    final emailController = TextEditingController(text: adminEmail);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Profil Admin'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Nama')),
            TextField(controller: emailController, decoration: const InputDecoration(labelText: 'Email')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              setState(() {
                adminName = nameController.text;
                adminEmail = emailController.text;
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil berhasil diperbarui')));
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  String _getBreadcrumb() {
    switch (_selectedIndex) {
      case 0: return 'Dashboard Overview';
      case 1: return 'Manajemen Data Siswa';
      case 2: return 'Manajemen Data Guru BK';
      case 3: return 'Monitoring Laporan';
      case 5: return 'Monitoring Interaksi Chat';
      case 7: return 'Log Aktivitas Sistem';
      case 4: return 'Konfigurasi Sistem';
      default: return 'Admin Dashboard';
    }
  }

  Widget _buildMainContent() {
    switch (_selectedIndex) {
      case 0: return _buildDashboardHome();
      case 1: return _buildKelolaSiswa();
      case 2: return _buildKelolaGuru();
      case 3: return _buildLaporanMasuk();
      case 5: return _buildMonitoringChat();
      case 7: return _buildLogAktivitas();
      case 4: return _buildPengaturanSistem();
      default: return _buildDashboardHome();
    }
  }

  Widget _buildPengaturanSistem() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Konfigurasi Sistem', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          child: Column(
            children: [
              _buildSettingTile('Nama Instansi', namaInstansi, Icons.school, () => _showEditSettingDialog('Nama Instansi', namaInstansi, (val) => setState(() => namaInstansi = val))),
              const Divider(),
              _buildSettingTile('Tahun Ajaran Aktif', tahunAjaran, Icons.calendar_today, () => _showEditSettingDialog('Tahun Ajaran Aktif', tahunAjaran, (val) => setState(() => tahunAjaran = val))),
              const Divider(),
              _buildSettingTile('Backup Database', 'Terakhir: $lastBackup', Icons.storage, () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Memulai backup database...')));
                setState(() => lastBackup = '${DateTime.now().day} ${_getMonthName(DateTime.now().month)} ${DateTime.now().year}');
              }),
              const Divider(),
              _buildSettingTile('Maintenance Mode', isMaintenanceMode ? 'Sistem dalam pemeliharaan' : 'Sistem sedang berjalan normal', Icons.build, () {
                setState(() => isMaintenanceMode = !isMaintenanceMode);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Maintenance Mode: ${isMaintenanceMode ? 'ON' : 'OFF'}')));
              }),
            ],
          ),
        ),
      ],
    );
  }

  void _showEditSettingDialog(String title, String currentValue, Function(String) onSave) {
    final controller = TextEditingController(text: currentValue);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit $title'),
        content: TextField(controller: controller, decoration: InputDecoration(labelText: title)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              onSave(controller.text);
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return months[month - 1];
  }

  Widget _buildSettingTile(String title, String value, IconData icon, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF3F51B5)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(value),
      trailing: ElevatedButton(onPressed: onTap, child: const Text('Edit')),
    );
  }

  Widget _buildDashboardHome() {
    return Column(
      children: [
        Row(
          children: [
            _buildStatCard('Total Siswa', siswaList.length.toString(), Icons.person, const Color(0xFF3F51B5)),
            const SizedBox(width: 24),
            _buildStatCard('Total Guru BK', guruList.length.toString(), Icons.school, Colors.green),
            const SizedBox(width: 24),
            _buildStatCard('Total Laporan', pengaduanList.length.toString(), Icons.assignment, Colors.orange),
            const SizedBox(width: 24),
            _buildStatCard('Sesi Chat', '12', Icons.chat_bubble_outline, Colors.pink),
            const SizedBox(width: 24),
            _buildStatCard('Selesai', pengaduanList.where((p) => p.status == 'selesai').length.toString(), Icons.check_circle, Colors.purple),
          ],
        ),
        const SizedBox(height: 32),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 2, child: _buildChartSection()),
            const SizedBox(width: 24),
            Expanded(child: _buildCategorySummary()),
          ],
        ),
        const SizedBox(height: 32),
        _buildSectionTitle('Aktivitas Terbaru'),
        const SizedBox(height: 16),
        _buildRecentActivityList(),
      ],
    );
  }

  Widget _buildChartSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Statistik Pengaduan (7 Hari Terakhir)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 32),
          SizedBox(
            height: 200,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (index) {
                double height = [40, 70, 50, 90, 60, 80, 45][index].toDouble();
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: 30,
                      height: height * 1.5,
                      decoration: BoxDecoration(color: const Color(0xFF3F51B5).withAlpha(200), borderRadius: BorderRadius.circular(4)),
                    ),
                    const SizedBox(height: 8),
                    Text(['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'][index], style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySummary() {
    Map<String, int> categories = {};
    for (var p in pengaduanList) {
      categories[p.jenisPengaduan] = (categories[p.jenisPengaduan] ?? 0) + 1;
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Kategori Terbanyak', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          ...categories.entries.take(4).map((e) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(e.key),
                    Text('${e.value} Aduan', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(value: e.value / (pengaduanList.isEmpty ? 1 : pengaduanList.length), backgroundColor: Colors.grey[200], color: Colors.orange),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withAlpha(13), blurRadius: 10)]),        child: Row(
          children: [
            Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color.withAlpha(26), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color)),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.grey, fontSize: 14)),
                Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildKelolaSiswa() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Manajemen Data Siswa', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ElevatedButton.icon(
              onPressed: () => _showSiswaForm(), 
              icon: const Icon(Icons.add), 
              label: const Text('Tambah Siswa'), 
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF3F51B5), foregroundColor: Colors.white)
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _searchSiswaController,
          decoration: InputDecoration(
            hintText: 'Cari Nama atau NIS...',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 24),
        _buildDataTable([
          const DataColumn(label: Text('NIS')),
          const DataColumn(label: Text('Nama Siswa')),
          const DataColumn(label: Text('Kelas')),
          const DataColumn(label: Text('Aksi')),
        ], filteredSiswa.map((s) => DataRow(cells: [
          DataCell(Text(s.nis)),
          DataCell(Text(s.nama)),
          DataCell(Text(s.kelas)),
          DataCell(Row(children: [
            IconButton(icon: const Icon(Icons.edit, color: Color(0xFF3F51B5)), onPressed: () => _showSiswaForm(s)), 
            IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _confirmDeleteSiswa(s))
          ])),
        ])).toList()),
      ],
    );
  }

  void _showSiswaForm([Siswa? siswa]) {
    final nisController = TextEditingController(text: siswa?.nis);
    final namaController = TextEditingController(text: siswa?.nama);
    final kelasController = TextEditingController(text: siswa?.kelas);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(siswa == null ? 'Tambah Siswa' : 'Edit Siswa'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nisController, decoration: const InputDecoration(labelText: 'NIS')),
            TextField(controller: namaController, decoration: const InputDecoration(labelText: 'Nama')),
            TextField(controller: kelasController, decoration: const InputDecoration(labelText: 'Kelas')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              if (siswa == null) {
                // Tambah Siswa Baru ke Database
                final newSiswa = Siswa(
                  idSiswa: 0, 
                  nis: nisController.text, 
                  nama: namaController.text, 
                  kelas: kelasController.text, 
                  kontak: '-', 
                  alamat: '-', 
                  idUser: 0
                );
                bool success = await api.createSiswa(newSiswa); // Memanggil API
                if (success) {
                  fetchData(); // Ambil data terbaru dari server
                  if (mounted) Navigator.pop(context);
                } else {
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menambah siswa ke server')));
                }
              } else {
                // Update Siswa Lama
                siswa.nis = nisController.text;
                siswa.nama = namaController.text;
                siswa.kelas = kelasController.text;
                bool success = await api.updateSiswa(siswa); // Memanggil API
                if (success) {
                  fetchData();
                  if (mounted) Navigator.pop(context);
                }
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteSiswa(Siswa s) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Data'),
        content: Text('Apakah Anda yakin ingin menghapus siswa ${s.nama}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          TextButton(onPressed: () {
            setState(() {
              siswaList.remove(s);
              filteredSiswa = List.from(siswaList);
            });
            Navigator.pop(context);
          }, child: const Text('Hapus', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
  }

  Widget _buildKelolaGuru() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Manajemen Data Guru BK', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ElevatedButton.icon(
              onPressed: () => _showGuruForm(), 
              icon: const Icon(Icons.add), 
              label: const Text('Tambah Guru'), 
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white)
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _searchGuruController,
          decoration: InputDecoration(
            hintText: 'Cari Nama atau NIP...',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 24),
        _buildDataTable([
          const DataColumn(label: Text('NIP')),
          const DataColumn(label: Text('Nama Guru')),
          const DataColumn(label: Text('Aksi')),
        ], filteredGuru.map((g) => DataRow(cells: [
          DataCell(Text(g.nip)),
          DataCell(Text(g.nama)),
          DataCell(Row(children: [
            IconButton(icon: const Icon(Icons.edit, color: Color(0xFF3F51B5)), onPressed: () => _showGuruForm(g)), 
            IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _confirmDeleteGuru(g))
          ])),
        ])).toList()),
      ],
    );
  }

  void _confirmDeleteGuru(GuruBK g) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Data Guru'),
        content: Text('Hapus data ${g.nama}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          TextButton(onPressed: () {
            setState(() {
              guruList.remove(g);
              filteredGuru = List.from(guruList);
            });
            Navigator.pop(context);
          }, child: const Text('Hapus', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
  }

  void _showGuruForm([GuruBK? guru]) {
    final nipController = TextEditingController(text: guru?.nip);
    final namaController = TextEditingController(text: guru?.nama);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(guru == null ? 'Tambah Guru BK' : 'Edit Guru BK'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nipController, decoration: const InputDecoration(labelText: 'NIP')),
            TextField(controller: namaController, decoration: const InputDecoration(labelText: 'Nama Guru')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              setState(() {
                if (guru == null) {
                  guruList.add(GuruBK(idGuru: guruList.length + 1, nip: nipController.text, nama: namaController.text, kontak: '-', idUser: 0));
                } else {
                  guru.nip = nipController.text;
                  guru.nama = namaController.text;
                }
                filteredGuru = List.from(guruList);
              });
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Widget _buildLaporanMasuk() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Monitoring Pengaduan Masuk', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ElevatedButton.icon(
              onPressed: () => _simulateExport('Laporan_Pengaduan'),
              icon: const Icon(Icons.download),
              label: const Text('Export PDF'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700, foregroundColor: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _searchPengaduanController,
          decoration: InputDecoration(
            hintText: 'Cari Subjek atau Kategori...',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 24),
        _buildDataTable([
          const DataColumn(label: Text('Tgl Masuk')),
          const DataColumn(label: Text('Subjek')),
          const DataColumn(label: Text('Kategori')),
          const DataColumn(label: Text('Status')),
          const DataColumn(label: Text('Aksi')),
        ], filteredPengaduan.map((p) => DataRow(cells: [
          DataCell(Text(p.tanggal?.toString().substring(0, 10) ?? '-')),
          DataCell(Text(p.subjek)),
          DataCell(Text(p.jenisPengaduan)),
          DataCell(Text(p.status, style: TextStyle(color: p.status == 'selesai' ? Colors.green : Colors.orange, fontWeight: FontWeight.bold))),
          DataCell(TextButton(onPressed: () => _showDetailPengaduan(p), child: const Text('Detail'))),
        ])).toList()),
      ],
    );
  }

  Widget _buildMonitoringChat() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Monitoring Interaksi Chat', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('Pantau keaktifan sesi bimbingan antara siswa dan guru BK.', style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 24),
        _buildDataTable([
          const DataColumn(label: Text('Waktu Sesi')),
          const DataColumn(label: Text('Siswa')),
          const DataColumn(label: Text('Guru BK')),
          const DataColumn(label: Text('Status Identitas')),
          const DataColumn(label: Text('Aksi')),
        ], [
          DataRow(cells: [
            const DataCell(Text('14 Okt 2023, 10:15')),
            const DataCell(Text('Budi Santoso')),
            const DataCell(Text('Ibu Siti Aminah')),
            DataCell(_buildStatusBadge('TERBUKA', const Color(0xFF3F51B5))),
            DataCell(TextButton(onPressed: () => _showChatLog(), child: const Text('Lihat Log'))),
          ]),
          DataRow(cells: [
            const DataCell(Text('14 Okt 2023, 09:40')),
            const DataCell(Text('Siswa #12 (Hidden)')),
            const DataCell(Text('Pak Budi Santoso')),
            DataCell(_buildStatusBadge('ANONIM', Colors.red)),
            DataCell(TextButton(onPressed: () => _showChatLog(), child: const Text('Lihat Log'))),
          ]),
        ]),
      ],
    );
  }

  Widget _buildStatusBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withAlpha(26), borderRadius: BorderRadius.circular(12)),
      child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }

  void _showChatLog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Audit Log Percakapan'),
        content: const SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text('Siswa -> Guru'),
                subtitle: Text('Iya bu, saya ingin berkonsultasi...'),
                trailing: Text('10:15', style: TextStyle(fontSize: 10)),
              ),
              ListTile(
                title: Text('Guru -> Siswa'),
                subtitle: Text('Halo, ada yang bisa Ibu bantu?'),
                trailing: Text('10:17', style: TextStyle(fontSize: 10)),
              ),
            ],
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup'))],
      ),
    );
  }

  void _showDetailPengaduan(Pengaduan p) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Detail Pengaduan'),
        content: SizedBox(
          width: 500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailRow('Subjek', p.subjek),
              _detailRow('Kategori', p.jenisPengaduan),
              _detailRow('Tanggal', p.tanggal?.toString().substring(0, 16) ?? '-'),
              _detailRow('Status', p.status.toUpperCase()),
              const Divider(),
              const Text('Isi Pengaduan:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(p.isiPengaduan),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup')),
          if (p.status != 'selesai')
            ElevatedButton(
              onPressed: () {
                setState(() => p.status = 'selesai');
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Status diubah menjadi Selesai')));
              }, 
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
              child: const Text('Tandai Selesai'),
            ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 100, child: Text('$label:', style: const TextStyle(fontWeight: FontWeight.bold))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildLogAktivitas() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Log Aktivitas Sistem', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        _buildDataTable([
          const DataColumn(label: Text('Tanggal')),
          const DataColumn(label: Text('Pengguna')),
          const DataColumn(label: Text('Aktivitas')),
          const DataColumn(label: Text('Waktu')),
        ], activityLogs.map((log) => DataRow(cells: [
          DataCell(Text(log['date']!)),
          DataCell(Text(log['user']!, style: const TextStyle(fontWeight: FontWeight.bold))),
          DataCell(Text(log['action']!)),
          DataCell(Text(log['time']!)),
        ])).toList()),
      ],
    );
  }

  void _simulateExport(String filename) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Menyiapkan data untuk diekspor...')));
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Berhasil! File $filename.pdf telah diunduh.'),
        backgroundColor: Colors.green,
      ));
    });
  }

  Widget _buildDataTable(List<DataColumn> columns, List<DataRow> rows) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: DataTable(columns: columns, rows: rows),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(children: [Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), const Spacer(), TextButton(onPressed: () {}, child: const Text('Lihat Semua'))]);
  }

  Widget _buildRecentActivityList() {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: pengaduanList.take(5).length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final p = pengaduanList[index];
          return ListTile(
            leading: const CircleAvatar(backgroundColor: Color(0xFFF1F5F9), child: Icon(Icons.notifications_outlined, size: 20, color: Color(0xFF3F51B5))),
            title: Text('Pengaduan Baru: ${p.subjek}'),
            subtitle: Text('Oleh Siswa ID: ${p.idSiswa} - ${p.tanggal?.toString().substring(0, 16) ?? '-'}'),
            trailing: const Icon(Icons.chevron_right),
          );
        },
      ),
    );
  }
}
