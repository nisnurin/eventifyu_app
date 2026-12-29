import 'dart:io';
import 'dart:typed_data';

import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../core/utils/formatters.dart';
import '../models/event_model.dart';
import '../models/registration.dart';

/// Organizer attendance report: CSV (spreadsheet) and PDF (printable).
/// Both formats are built from ONE row builder so they can never disagree.
class ReportExportService {
  static const _header = [
    'No',
    'Name',
    'Student ID',
    'Faculty',
    'Status',
    'Checked-in at',
  ];

  List<List<String>> _rows(List<Registration> regs) {
    final sorted = [...regs]..sort((a, b) => a.userName.compareTo(b.userName));
    return [
      for (var i = 0; i < sorted.length; i++)
        [
          '${i + 1}',
          sorted[i].userName,
          sorted[i].studentId,
          sorted[i].faculty,
          sorted[i].status.label,
          sorted[i].attendedAt == null
              ? '-'
              : AppFormat.time(sorted[i].attendedAt!),
        ],
    ];
  }

  Future<void> shareCsv(EventModel event, List<Registration> regs) async {
    final csv = const ListToCsvConverter().convert([_header, ..._rows(regs)]);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/${_safeName(event.title)}.csv');
    await file.writeAsString(csv);
    await Share.shareXFiles([XFile(file.path)],
        subject: '${event.title} attendance');
  }

  Future<void> sharePdf(EventModel event, List<Registration> regs) async {
    final bytes = await _buildPdf(event, regs);
    await Printing.sharePdf(
        bytes: bytes, filename: '${_safeName(event.title)}.pdf');
  }

  Future<Uint8List> _buildPdf(EventModel event, List<Registration> regs) {
    final attended =
        regs.where((r) => r.status == RegistrationStatus.attended).length;
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (_) => [
          pw.Text('Attendance Report',
              style: const pw.TextStyle(
                  fontSize: 22, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 6),
          pw.Text(event.title, style: const pw.TextStyle(fontSize: 14)),
          pw.Text(
              '${AppFormat.date(event.startTime)}  |  ${AppFormat.timeRange(event.startTime, event.endTime)}  |  ${event.venueName}',
              style: const pw.TextStyle(fontSize: 10)),
          pw.SizedBox(height: 10),
          pw.Text(
              'Registered: ${regs.length}   Attended: $attended   Capacity: ${event.capacity}',
              style: const pw.TextStyle(fontSize: 11)),
          pw.SizedBox(height: 14),
          pw.TableHelper.fromTextArray(
            headers: _header,
            data: _rows(regs),
            headerStyle: const pw.TextStyle(
                fontWeight: pw.FontWeight.bold, fontSize: 10),
            cellStyle: const pw.TextStyle(fontSize: 10),
            headerDecoration:
                const pw.BoxDecoration(color: PdfColor.fromInt(0xFFF1EBFF)),
          ),
        ],
      ),
    );
    return doc.save();
  }

  String _safeName(String s) => s.replaceAll(RegExp(r'[^\w -]'), '').trim();
}
