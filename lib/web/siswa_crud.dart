import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/siswa.dart';

class SiswaCrud extends StatefulWidget {
  const SiswaCrud({super.key});

  @override
  State<SiswaCrud> createState() => _SiswaCrudState();
}

class _SiswaCrudState extends State<SiswaCrud> {
  final ApiService api = ApiService();
  List<Siswa> listSiswa = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => isLoading = true);
    final data = await api.getAllSiswa();
    setState(() {
      listSiswa = data;
      isLoading = false;
    });
  }

  void _showForm([Siswa? siswa]) {
    final nisController = TextEditingController(text: siswa?.nis);
    final namaController = TextEditingController(text: siswa?.nama);
    final kelasController = TextEditingController(text: siswa?.kelas);
    final kontakController = TextEditingController(text: siswa?.kontak);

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
            TextField(controller: kontakController, decoration: const InputDecoration(labelText: 'Kontak')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              if (siswa == null) {
                final newSiswa = Siswa(
                  idSiswa: listSiswa.length + 1,
                  nis: nisController.text,
                  nama: namaController.text,
                  kelas: kelasController.text,
                  kontak: kontakController.text,
                  alamat: '-',
                  idUser: 0,
                );
                setState(() => listSiswa.add(newSiswa));
              } else {
                setState(() {
                  siswa.nis = nisController.text;
                  siswa.nama = namaController.text;
                  siswa.kelas = kelasController.text;
                  siswa.kontak = kontakController.text;
                });
              }
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Data Siswa')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: listSiswa.length,
              itemBuilder: (context, index) {
                final s = listSiswa[index];
                return ListTile(
                  title: Text(s.nama),
                  subtitle: Text('${s.nis} - ${s.kelas}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showForm(s)),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => setState(() => listSiswa.removeAt(index)),
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
