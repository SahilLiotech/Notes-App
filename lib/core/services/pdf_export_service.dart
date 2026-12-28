import 'dart:io';

import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:notes_app/core/error/app_exception.dart';
import 'package:notes_app/core/utils/date_formatter.dart';
import 'package:notes_app/core/utils/note_content_parser.dart';

class PdfExportService {
  const PdfExportService();

  Future<String> exportAndOpen({required String title, required String rawContent, required DateTime updatedAt, String? category}) async {
    try {
      final doc = pw.Document();
      final plainText = NoteContentParser.toPlainText(rawContent);
      final resolvedTitle = title.trim().isEmpty ? 'Untitled Note' : title.trim();

      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          build:
              (context) => [
                pw.Text(resolvedTitle, style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 6),
                pw.Text(
                  [DateFormatter.formatFull(updatedAt), if (category != null && category.isNotEmpty) category].join(' · '),
                  style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
                ),
                pw.SizedBox(height: 16),
                pw.Divider(color: PdfColors.grey300),
                pw.SizedBox(height: 16),
                pw.Text(plainText.isEmpty ? 'No content' : plainText, style: const pw.TextStyle(fontSize: 12, lineSpacing: 5)),
              ],
        ),
      );

      final dir = await getTemporaryDirectory();
      final safeName = resolvedTitle.replaceAll(RegExp(r'[^\w\s-]'), '').trim().replaceAll(RegExp(r'\s+'), '_');
      final fileName = '${safeName.isEmpty ? 'note' : safeName}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(await doc.save());

      await OpenFile.open(file.path);
      return file.path;
    } catch (e) {
      throw ExportException('Unable to export PDF.', cause: e);
    }
  }
}
