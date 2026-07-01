import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/konseling.dart';

class JadwalCrud extends StatefulWidget {
  const JadwalCrud({super.key});

  @override
  State<JadwalCrud> createState() => _JadwalCrudState();
}

class _JadwalCrudState extends State<JadwalCrud> {
  final ApiService api = ApiService();
  List<Konseling> listJadwal = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => isLoading = true);
    final data = await api.getAllJadwal();
    setState(() {
      listJadwal = data;
      isLoading = false;
    });
  }

  Future<void> _updateStatus(Konseling j, String status) async {
    final success = await api.updateJadwalStatus(j.idKonseling ?? 0, status);
    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Status diperbarui menjadi $status')),
        );
        _loadData();
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal memperbarui status')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Jadwal Konseling'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : listJadwal.isEmpty
              ? const Center(child: Text('Tidak ada jadwal konseling.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: listJadwal.length,
                  itemBuilder: (context, index) {
                    final j = listJadwal[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 3,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        title: Text(
                          j.namaSiswa ?? 'Siswa ID: ${j.idSiswa}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text('Waktu: ${j.jadwalKonseling?.toString().substring(0, 16) ?? '-'}'),
                            Text('Tempat/Link: ${j.tempatAtauLink ?? '-'}'),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: _getStatusColor(j.status).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                j.status.toUpperCase(),
                                style: TextStyle(
                                  color: _getStatusColor(j.status),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _statusBtn(j, 'disetujui', Colors.green),
                            const SizedBox(width: 8),
                            _statusBtn(j, 'dibatalkan', Colors.red),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.grey),
                              onPressed: () async {
                                final success = await api.deleteKonseling(j.idKonseling ?? 0);
                                if (success) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Jadwal berhasil dihapus')),
                                    );
                                    _loadData();
                                  }
                                } else {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Gagal menghapus jadwal')),
                                    );
                                  }
                                }
                              },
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
      case 'disetujui':
        return Colors.green;
      case 'dibatalkan':
        return Colors.red;
      case 'selesai':
        return Colors.blue;
      default:
        return Colors.orange;
    }
  }

  Widget _statusBtn(Konseling j, String status, Color color) {
    bool isSelected = j.status == status;
    return ElevatedButton(
      onPressed: () => _updateStatus(j, status),
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? color : Colors.grey[200],
        foregroundColor: isSelected ? Colors.white : Colors.black87,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        minimumSize: const Size(80, 30),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      child: Text(status.toUpperCase(), style: const TextStyle(fontSize: 10)),
    );
  }
}
