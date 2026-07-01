import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/pengaduan.dart';

class PdfService {
  static Future<void> generatePengaduanReport(List<Pengaduan> list, String title) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('LAPORAN PENGADUAN SISWA', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 18)),
                pw.Text(DateTime.now().toString().substring(0, 10)),
              ],
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Text('Sekolah: SMAN 1 Petungkriyono', style: const pw.TextStyle(fontSize: 12)),
          pw.Text('Subjek Laporan: $title', style: const pw.TextStyle(fontSize: 12)),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            headers: ['No', 'Subjek', 'Kategori', 'Urgensi', 'Tanggal', 'Status'],
            data: List<List<dynamic>>.generate(
              list.length,
              (index) {
                final p = list[index];
                final tgl = p.tanggal;
                final tglStr = tgl != null ? "${tgl.day}/${tgl.month}/${tgl.year}" : "-";
                return [
                  index + 1,
                  p.subjek,
                  p.jenisPengaduan,
                  p.urgensi.toUpperCase(),
                  tglStr,
                  p.status.toUpperCase(),
                ];
              },
            ),
          ),
          pw.SizedBox(height: 40),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Column(
              children: [
                pw.Text('Mengetahui,'),
                pw.SizedBox(height: 50),
                pw.Text('____________________', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.Text('Guru Bimbingan Konseling'),
              ],
            ),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }
}
