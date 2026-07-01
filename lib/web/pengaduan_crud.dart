import 'package:flutter/material.dart';
import '../../widgets/card_widget.dart';
import '../../widgets/button_widget.dart';
import '../../services/api_service.dart';
import '../../models/pengaduan.dart';

class PengaduanCrudScreen extends StatefulWidget {
  const PengaduanCrudScreen({super.key});

  @override
  State<PengaduanCrudScreen> createState() => _PengaduanCrudScreenState();
}

class _PengaduanCrudScreenState extends State<PengaduanCrudScreen> {
  final ApiService api = ApiService();
  List<Pengaduan> pengaduanList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchPengaduan();
  }

  void fetchPengaduan() async {
    setState(() => isLoading = true);
    var list = await api.getAllPengaduan();
    setState(() {
      pengaduanList = list;
      isLoading = false;
    });
  }

  void _showTindakLanjutDialog(Pengaduan p) {
    final catatanController = TextEditingController(text: p.catatanGuru);
    String selectedStatus = p.status;
    final List<String> statusOptions = ['menunggu', 'proses', 'tindak lanjut', 'selesai', 'ditolak'];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tindak Lanjut Pengaduan'),
        content: StatefulBuilder(
          builder: (context, setDialogState) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Subjek: ${p.subjek}', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              const Text('Ubah Status:'),
              DropdownButton<String>(
                value: statusOptions.contains(selectedStatus.toLowerCase()) ? selectedStatus.toLowerCase() : statusOptions[0],
                isExpanded: true,
                items: statusOptions.map((s) => DropdownMenuItem(value: s, child: Text(s.toUpperCase()))).toList(),
                onChanged: (val) {
                  if (val != null) setDialogState(() => selectedStatus = val);
                },
              ),
              const SizedBox(height: 16),
              const Text('Catatan/Tanggapan Guru:'),
              TextField(
                controller: catatanController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Berikan instruksi atau tanggapan untuk siswa...',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              p.status = selectedStatus;
              p.catatanGuru = catatanController.text;
              bool success = await api.updatePengaduan(p);
              if (success && mounted) {
                Navigator.pop(context);
                fetchPengaduan();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Berhasil memperbarui pengaduan')));
              }
            },
            child: const Text('Simpan Perubahan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Pengaduan Siswa'),
        backgroundColor: const Color(0xFF1A237E),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: fetchPengaduan),
        ],
      ),
      body: isLoading 
        ? const Center(child: CircularProgressIndicator())
        : pengaduanList.isEmpty 
          ? const Center(child: Text('Belum ada data pengaduan.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: pengaduanList.length,
              itemBuilder: (context, index) {
                var p = pengaduanList[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: _getStatusColor(p.status).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                p.status.toUpperCase(),
                                style: TextStyle(color: _getStatusColor(p.status), fontWeight: FontWeight.bold, fontSize: 10),
                              ),
                            ),
                            Text(p.tanggal?.toString().substring(0, 10) ?? '-', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(p.subjek, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(p.isiPengaduan, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.black54)),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              p.anonim == 'anonim' ? 'Dari: [ANONIM]' : 'Dari: ${p.namaSiswa ?? "Siswa ID ${p.idSiswa}"}',
                              style: TextStyle(fontWeight: FontWeight.bold, color: p.anonim == 'anonim' ? Colors.red : Colors.blue),
                            ),
                            ElevatedButton.icon(
                              onPressed: () => _showTindakLanjutDialog(p),
                              icon: const Icon(Icons.edit_note),
                              label: const Text('Tindak Lanjut'),
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1A237E), foregroundColor: Colors.white),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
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
}
