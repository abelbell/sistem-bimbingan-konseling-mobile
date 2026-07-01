import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/guru_bk.dart';

class GuruCrud extends StatefulWidget {
  const GuruCrud({super.key});

  @override
  State<GuruCrud> createState() => _GuruCrudState();
}

class _GuruCrudState extends State<GuruCrud> {
  final ApiService api = ApiService();
  List<GuruBK> listGuru = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => isLoading = true);
    final data = await api.getAllGuru();
    setState(() {
      listGuru = data;
      isLoading = false;
    });
  }

  void _showForm([GuruBK? guru]) {
    final nipController = TextEditingController(text: guru?.nip);
    final namaController = TextEditingController(text: guru?.nama);
    final kontakController = TextEditingController(text: guru?.kontak);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(guru == null ? 'Tambah Guru BK' : 'Edit Guru BK'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nipController, decoration: const InputDecoration(labelText: 'NIP')),
            TextField(controller: namaController, decoration: const InputDecoration(labelText: 'Nama Guru')),
            TextField(controller: kontakController, decoration: const InputDecoration(labelText: 'Kontak')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              if (guru == null) {
                final newGuru = GuruBK(
                  idGuru: listGuru.length + 1,
                  nip: nipController.text,
                  nama: namaController.text,
                  kontak: kontakController.text,
                  idUser: 0,
                );
                setState(() => listGuru.add(newGuru));
              } else {
                setState(() {
                  guru.nip = nipController.text;
                  guru.nama = namaController.text;
                  guru.kontak = kontakController.text;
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
      appBar: AppBar(title: const Text('Kelola Data Guru BK')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: listGuru.length,
              itemBuilder: (context, index) {
                final g = listGuru[index];
                return ListTile(
                  title: Text(g.nama),
                  subtitle: Text('NIP: ${g.nip}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showForm(g)),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => setState(() => listGuru.removeAt(index)),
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
