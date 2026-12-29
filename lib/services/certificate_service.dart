import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../core/errors/app_exception.dart';
import '../core/utils/formatters.dart';
import '../models/registration.dart';

/// Digital certificate (PDF). Only created for students whose attendance was
/// confirmed by a QR scan AND whose certificate the organizer has issued.
class CertificateService {
  Future<Uint8List> build(Registration reg) async {
    if (!reg.certificateReady) {
      throw const AppException(
          'Certificate is not available yet. The organizer has not issued it.');
    }

    const purple = PdfColor.fromInt(0xFF7B4DFF);
    const dark = PdfColor.fromInt(0xFF14122E);
    final doc = pw.Document();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(32),
        build: (_) => pw.Container(
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: purple, width: 4),
          ),
          padding: const pw.EdgeInsets.all(32),
          child: pw.Column(
            mainAxisAlignment: pw.MainAxisAlignment.center,
            children: [
              pw.Text('EVENTIFYU',
                  style: const pw.TextStyle(
                      fontSize: 16,
                      color: purple,
                      fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 12),
              pw.Text('CERTIFICATE OF PARTICIPATION',
                  style: const pw.TextStyle(
                      fontSize: 28,
                      color: dark,
                      fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 28),
              pw.Text('This is to certify that',
                  style: const pw.TextStyle(fontSize: 14)),
              pw.SizedBox(height: 10),
              pw.Text(reg.userName.toUpperCase(),
                  style: const pw.TextStyle(
                      fontSize: 26,
                      color: purple,
                      fontWeight: pw.FontWeight.bold)),
              pw.Text('${reg.studentId}  |  ${reg.faculty}',
                  style: const pw.TextStyle(fontSize: 12)),
              pw.SizedBox(height: 14),
              pw.Text('has successfully attended',
                  style: const pw.TextStyle(fontSize: 14)),
              pw.SizedBox(height: 10),
              pw.Text(reg.eventTitle,
                  textAlign: pw.TextAlign.center,
                  style: const pw.TextStyle(
                      fontSize: 22,
                      color: dark,
                      fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 6),
              pw.Text('${AppFormat.date(reg.eventStart)}  |  ${reg.eventVenue}',
                  style: const pw.TextStyle(fontSize: 12)),
              pw.SizedBox(height: 28),
              pw.Text('Organised by ${reg.organizerName}',
                  style: const pw.TextStyle(fontSize: 12)),
              pw.SizedBox(height: 4),
              pw.Text('Certificate no: ${reg.id.hashCode.abs()}',
                  style: const pw.TextStyle(
                      fontSize: 9, color: PdfColors.grey700)),
            ],
          ),
        ),
      ),
    );
    return doc.save();
  }

  /// Opens the system share sheet (save to Files / Drive / WhatsApp).
  Future<void> download(Registration reg) async {
    final bytes = await build(reg);
    await Printing.sharePdf(bytes: bytes, filename: _fileName(reg));
  }

  String _fileName(Registration reg) =>
      'Certificate ${reg.eventTitle}.pdf'.replaceAll(RegExp(r'[^\w .-]'), '');
}
