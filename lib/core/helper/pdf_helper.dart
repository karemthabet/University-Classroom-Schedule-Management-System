import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/utils/constants/app_constants.dart';

class PdfHelper {
  static pw.Font? _cachedArabicFont;

  static Future<pw.Font> _loadArabicFont() async {
    if (_cachedArabicFont != null) {
      return _cachedArabicFont!;
    }

    try {
      // Try loading Cairo font from Google Fonts package
      final fontData = await rootBundle.load('packages/google_fonts/fonts/Cairo-Regular.ttf');
      _cachedArabicFont = pw.Font.ttf(fontData);
      return _cachedArabicFont!;
    } catch (e) {
      debugPrint('Error loading Cairo font from google_fonts package: $e');
    }

    try {
      // Fallback: Try loading from assets if added
      final fontData = await rootBundle.load('assets/fonts/Cairo-Regular.ttf');
      _cachedArabicFont = pw.Font.ttf(fontData);
      return _cachedArabicFont!;
    } catch (e) {
      debugPrint('Error loading Cairo font from assets: $e');
    }

    // Use Helvetica as final fallback (supports basic Arabic)
    return pw.Font.helvetica();
  }

  static Future<void> generateAndOpenPdf({
    required GlobalKey tableKey,
    required String fileName,
    String? tableCaption,
  }) async {
    try {
      // Load Arabic font
      final arabicFont = await _loadArabicFont();

      // 1. Capture the widget as an image
      final boundary = tableKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;

      // Ensure the boundary is fully painted
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final pngBytes = byteData.buffer.asUint8List();
      final imageProvider = pw.MemoryImage(pngBytes);

      final logoBytes = await rootBundle.load('assets/images/logo.png');
      final logoImage = pw.MemoryImage(logoBytes.buffer.asUint8List());
      final collegeName = GetStoragePrefs.read(AppConstants.facultyName) as String? ?? 'اسم الكلية';

      // 2. Create PDF
      final pdf = pw.Document();
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4.landscape,
          margin: const pw.EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [
                    pw.Container(
                      width: 72,
                      height: 72,
                      decoration: const pw.BoxDecoration(shape: pw.BoxShape.rectangle),
                      child: pw.Image(logoImage, fit: pw.BoxFit.contain),
                    ),
                    pw.SizedBox(width: 14),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'جامعة 6 أكتوبر',
                          style: pw.TextStyle(
                            font: arabicFont,
                            fontSize: 20,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.black,
                          ),
                          textDirection: pw.TextDirection.rtl,
                        ),
                        pw.SizedBox(height: 6),
                        pw.Text(
                          collegeName,
                          style: pw.TextStyle(
                            font: arabicFont,
                            fontSize: 16,
                            fontWeight: pw.FontWeight.normal,
                            color: PdfColors.grey700,
                          ),
                          textDirection: pw.TextDirection.rtl,
                        ),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 20),
                if (tableCaption != null && tableCaption.isNotEmpty) ...[
                  pw.Text(
                    tableCaption,
                    style: pw.TextStyle(
                      font: arabicFont,
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.black,
                    ),
                    textDirection: pw.TextDirection.rtl,
                  ),
                  pw.SizedBox(height: 12),
                ],
                pw.Divider(color: PdfColors.grey600, thickness: 1.5),
                pw.SizedBox(height: 12),
                pw.Expanded(
                  child: pw.Center(
                    child: pw.Image(imageProvider, fit: pw.BoxFit.contain),
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Divider(color: PdfColors.grey600, thickness: 1.5),
                pw.SizedBox(height: 20),
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  mainAxisAlignment: pw.MainAxisAlignment.end,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'توقيع عميد الكلية',
                          style: pw.TextStyle(
                            font: arabicFont,
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.black,
                          ),
                          textDirection: pw.TextDirection.rtl,
                        ),
                        pw.SizedBox(height: 40),
                        pw.Container(
                          width: 200,
                          height: 2,
                          color: PdfColors.black,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      );

      // 3. Save and Open
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: fileName,
      );
    } catch (e) {
      debugPrint('Error generating PDF: $e');
    }
  }
}
