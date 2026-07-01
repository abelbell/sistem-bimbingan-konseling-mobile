import 'package:flutter/material.dart';
import '../../models/pengaduan.dart';
import '../../models/siswa.dart';
import '../../services/api_service.dart';

class DetailPengaduanWeb extends StatefulWidget {
  final Pengaduan pengaduan;
  final Siswa? siswa;

  const DetailPengaduanWeb({super.key, required this.pengaduan, this.siswa});

  @override
  State<DetailPengaduanWeb> createState() => _DetailPengaduanWebState();
}

class _DetailPengaduanWebState extends State<DetailPengaduanWeb> {
  final ApiService api = ApiService();
  final TextEditingController _catatanController = TextEditingController();
  bool _isSaving = false;
  late String _currentStatus;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.pengaduan.status;
    _catatanController.text = widget.pengaduan.catatanGuru ?? '';
  }

  Future<void> _updateStatus(String status) async {
    setState(() => _isSaving = true);
    
    final updatedPengaduan = widget.pengaduan;
    updatedPengaduan.status = status;
    
    final success = await api.updatePengaduan(updatedPengaduan);
    
    if (mounted) {
      setState(() => _isSaving = false);
      if (success) {
        setState(() => _currentStatus = status);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Status berhasil diubah menjadi $status')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal memperbarui status')),
        );
      }
    }
  }

  Future<void> _saveCatatan() async {
    if (_catatanController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Catatan tidak boleh kosong')),
      );
      return;
    }

    setState(() => _isSaving = true);
    
    final updatedPengaduan = widget.pengaduan;
    updatedPengaduan.catatanGuru = _catatanController.text.trim();
    
    final success = await api.updatePengaduan(updatedPengaduan);
    
    if (mounted) {
      setState(() => _isSaving = false);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Catatan berhasil disimpan')),
        );
        // Opsional: Langsung kembali setelah simpan agar data di dashboard ter-refresh
        // Navigator.pop(context, true); 
      } else {
         ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menyimpan catatan')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Row(
        children: [
          _buildSidebar(context),
          Expanded(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildBreadcrumbs(),
                        const SizedBox(height: 24),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 2,
                              child: Column(
                                children: [
                                  _buildStudentInfoCard(),
                                  const SizedBox(height: 24),
                                  _buildDetailMasalahCard(),
                                  const SizedBox(height: 24),
                                  _buildLampiranCard(),
                                ],
                              ),
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              child: Column(
                                children: [
                                  _buildTindakanCepatCard(),
                                  const SizedBox(height: 24),
                                  _buildRiwayatAktivitasCard(),
                                  const SizedBox(height: 24),
                                  _buildCatatanInternalCard(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar(BuildContext context) {
    return Container(
      width: 260,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(24.0),
            child: Text('Bimbingan Konseling', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ),
          _sidebarItem(Icons.dashboard_outlined, 'Dashboard', false, onTap: () => Navigator.pop(context, true)),
          _sidebarItem(Icons.assignment_outlined, 'Pengaduan', true, onTap: () => Navigator.pop(context, true)),
          _sidebarItem(Icons.calendar_today_outlined, 'Jadwal', false, onTap: () {}),
          _sidebarItem(Icons.history, 'Riwayat', false, onTap: () {}),
          _sidebarItem(Icons.people_outline, 'Data Siswa', false, onTap: () {}),
          const Spacer(),
          _sidebarItem(Icons.logout, 'Logout', false, onTap: () => Navigator.pushReplacementNamed(context, '/login')),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _sidebarItem(IconData icon, String label, bool isSelected, {required VoidCallback onTap}) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: isSelected ? const Color(0xFF6366F1) : Colors.grey),
      title: Text(label, style: TextStyle(color: isSelected ? const Color(0xFF6366F1) : Colors.grey, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      selected: isSelected,
      selectedTileColor: const Color(0xFFEEF2FF),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      decoration: const BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0)))),
      child: Row(
        children: [
          const Text('SMA Negeri 1 Petungkriono', style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
          const Spacer(),
          const Icon(Icons.notifications_none_outlined, color: Color(0xFF64748B)),
          const SizedBox(width: 24),
          CircleAvatar(radius: 20, backgroundColor: Colors.grey[300], child: const Icon(Icons.person, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildBreadcrumbs() {
    return Row(
      children: [
        const Text('Pengaduan', style: TextStyle(color: Color(0xFF64748B))),
        const Icon(Icons.chevron_right, size: 16, color: Color(0xFF64748B)),
        Text('Detail Pengaduan #PD-${widget.pengaduan.idPengaduan ?? "NEW"}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
      ],
    );
  }

  Widget _buildStudentInfoCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          CircleAvatar(radius: 30, backgroundColor: Colors.blue[100], child: const Icon(Icons.person, size: 40, color: Colors.blue)),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.siswa?.nama ?? widget.pengaduan.namaSiswa ?? 'Siswa', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.school_outlined, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text('Kelas ${widget.siswa?.kelas ?? "-"}', style: const TextStyle(color: Color(0xFF64748B))),
                    const SizedBox(width: 16),
                    Icon(Icons.badge_outlined, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text('NIS ${widget.siswa?.nis ?? "-"}', style: const TextStyle(color: Color(0xFF64748B))),
                  ],
                ),
              ],
            ),
          ),
          _buildStatusBadge(_currentStatus),
        ],
      ),
    );
  }

  Widget _buildDetailMasalahCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.description_outlined, color: Color(0xFF6366F1), size: 20),
              SizedBox(width: 12),
              Text('Detail Masalah', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 20),
          Text(widget.pengaduan.subjek, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 12),
          Text(
            widget.pengaduan.isiPengaduan,
            style: const TextStyle(color: Color(0xFF475569), height: 1.6),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              _buildInfoItem('Insiden Terjadi', widget.pengaduan.tanggal?.toString().substring(0, 10) ?? '-'),
              const SizedBox(width: 48),
              _buildInfoItem('Lokasi', widget.pengaduan.lokasi ?? 'Tidak disebutkan'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
        const SizedBox(height: 4),
        Row(
          children: [
            const Icon(Icons.calendar_today, size: 14, color: Color(0xFF6366F1)),
            const SizedBox(width: 8),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          ],
        ),
      ],
    );
  }

  Widget _buildLampiranCard() {
    String? imageUrl = widget.pengaduan.fotoBukti;
    // Jika fotoBukti hanya nama file, tambahkan base URL storage Laravel
    if (imageUrl != null && imageUrl.isNotEmpty && !imageUrl.startsWith('http')) {
      imageUrl = "${api.baseUrl.replaceAll('/api', '')}/storage/$imageUrl";
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Lampiran Pendukung', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          if (imageUrl != null && imageUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                imageUrl,
                width: 300,
                height: 200,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 300,
                    height: 200,
                    color: Colors.grey[200],
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.broken_image, color: Colors.grey, size: 40),
                        SizedBox(height: 8),
                        Text('Gambar tidak dapat dimuat', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  );
                },
              ),
            )
          else
            const Text('Tidak ada lampiran foto.', style: TextStyle(color: Colors.grey, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      width: 120,
      height: 80,
      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8)),
      child: const Icon(Icons.image, color: Colors.grey),
    );
  }

  Widget _buildTindakanCepatCard() {
    bool isProcessed = _currentStatus.toLowerCase() == 'selesai';
    bool isRejected = _currentStatus.toLowerCase() == 'ditolak';
    bool isFollowUp = _currentStatus.toLowerCase() == 'tindak lanjut';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Tindakan Cepat', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          if (_isSaving) 
            const Center(child: CircularProgressIndicator())
          else ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: (isProcessed || isRejected) ? null : () => _updateStatus('selesai'),
                icon: const Icon(Icons.verified_user_outlined),
                label: const Text('Verifikasi Selesai'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isProcessed ? Colors.green : const Color(0xFF6366F1), 
                  foregroundColor: Colors.white
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: (isProcessed || isRejected) ? null : () => _updateStatus('tindak lanjut'),
                icon: const Icon(Icons.pending_actions_rounded),
                label: const Text('Tindak Lanjut'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isFollowUp ? Colors.blue : Colors.orange, 
                  foregroundColor: Colors.white
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: (isProcessed || isRejected) ? null : () => _updateStatus('ditolak'),
                icon: const Icon(Icons.close),
                label: const Text('Tolak Pengaduan'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: isRejected ? Colors.grey : Colors.red,
                  side: BorderSide(color: isRejected ? Colors.grey : Colors.red)
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRiwayatAktivitasCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Riwayat Aktivitas', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildActivityItem('Pengaduan Masuk', widget.pengaduan.tanggal?.toString().substring(0, 16) ?? '-', true),
          _buildActivityItem('Dilihat oleh Guru BK', 'Baru saja', true),
          if (_currentStatus.toLowerCase() == 'tindak lanjut')
            _buildActivityItem('Status: Tindak Lanjut', 'Baru saja', true),
          if (_currentStatus.toLowerCase() == 'selesai')
            _buildActivityItem('Status: Selesai', 'Baru saja', true),
        ],
      ),
    );
  }

  Widget _buildActivityItem(String title, String time, bool isDone) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(Icons.check_circle, size: 16, color: isDone ? Colors.green : Colors.grey),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                Text(time, style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCatatanInternalCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Catatan Tindak Lanjut', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('Pesan ini akan tampil di HP Siswa', style: TextStyle(fontSize: 10, color: Colors.blue)),
                  ],
                ),
              ),
              if (!_isSaving)
                TextButton.icon(
                  onPressed: _saveCatatan,
                  icon: const Icon(Icons.send, size: 14),
                  label: const Text('Simpan & Kirim', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _catatanController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Tulis pesan balasan/instruksi untuk siswa...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color = Colors.orange;
    Color bgColor = Colors.orange[50]!;
    
    if (status.toLowerCase() == 'selesai') {
      color = Colors.green;
      bgColor = Colors.green[50]!;
    } else if (status.toLowerCase() == 'ditolak') {
      color = Colors.red;
      bgColor = Colors.red[50]!;
    } else if (status.toLowerCase() == 'tindak lanjut') {
      color = Colors.blue;
      bgColor = Colors.blue[50]!;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(20)),
      child: Text(status.toUpperCase(), style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11)),
    );
  }
}
