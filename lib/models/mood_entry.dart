class MoodEntry {
  final int? idMood;
  final int idSiswa;
  final String mood; // 'senang', 'sedih', 'marah', 'gelisah', 'netral'
  final String catatan;
  final DateTime tanggal;

  MoodEntry({
    this.idMood,
    required this.idSiswa,
    required this.mood,
    required this.catatan,
    required this.tanggal,
  });

  factory MoodEntry.fromJson(Map<String, dynamic> json) {
    return MoodEntry(
      idMood: json['id_mood'],
      idSiswa: json['id_siswa'],
      mood: json['mood'],
      catatan: json['catatan'] ?? '',
      tanggal: DateTime.parse(json['tanggal']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id_siswa': idSiswa,
        'mood': mood,
        'catatan': catatan,
        'tanggal': tanggal.toIso8601String(),
      };
}
