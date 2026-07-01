import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/theme_provider.dart';
import '../models/mood_entry.dart';
import '../services/api_service.dart';

class MoodJournalScreen extends StatefulWidget {
  final int idSiswa;
  const MoodJournalScreen({super.key, required this.idSiswa});

  @override
  State<MoodJournalScreen> createState() => _MoodJournalScreenState();
}

class _MoodJournalScreenState extends State<MoodJournalScreen> {
  String _selectedMood = 'senang';
  final TextEditingController _catatanController = TextEditingController();
  bool _isLoading = false;

  final List<Map<String, dynamic>> _moods = [
    {'label': 'Bahagia', 'value': 'senang', 'icon': '😊', 'color': Colors.amber},
    {'label': 'Sedih', 'value': 'sedih', 'icon': '😢', 'color': Colors.blue},
    {'label': 'Marah', 'value': 'marah', 'icon': '😠', 'color': Colors.red},
    {'label': 'Gelisah', 'value': 'gelisah', 'icon': '😰', 'color': Colors.purple},
    {'label': 'Netral', 'value': 'netral', 'icon': '😐', 'color': Colors.grey},
  ];

  void _saveMood() async {
    setState(() => _isLoading = true);
    final entry = MoodEntry(
      idSiswa: widget.idSiswa,
      mood: _selectedMood,
      catatan: _catatanController.text,
      tanggal: DateTime.now(),
    );

    final api = ApiService();
    final success = await api.saveMood(entry);
    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mood kamu hari ini berhasil dicatat!')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      appBar: AppBar(
        title: const Text('Mood Journal'),
        backgroundColor: const Color(0xFF1E293B),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Bagaimana perasaanmu hari ini?',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _moods.length,
                itemBuilder: (context, index) {
                  final mood = _moods[index];
                  final isSelected = _selectedMood == mood['value'];
                  return GestureDetector(
                    onTap: () => setState(() => _selectedMood = mood['value']),
                    child: Container(
                      width: 80,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? mood['color'].withValues(alpha: 0.2) : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? mood['color'] : Colors.grey.shade300,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(mood['icon'], style: const TextStyle(fontSize: 30)),
                          const SizedBox(height: 4),
                          Text(
                            mood['label'],
                            style: TextStyle(
                               fontSize: 12,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isSelected ? mood['color'] : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Apa yang membuatmu merasa demikian? (Opsional)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _catatanController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Tuliskan ceritamu di sini...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                filled: true,
                fillColor: isDark ? Colors.white10 : Colors.grey.shade50,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveMood,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E293B),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white) 
                    : const Text('Simpan Mood', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
