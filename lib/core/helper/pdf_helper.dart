import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/utils/constants/app_constants.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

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

  static void _showLoadingDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return PopScope(
          canPop: false,
          child: Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A).withOpacity(0.95),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white10, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      const SizedBox(
                        width: 60,
                        height: 60,
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE11D48)),
                          strokeWidth: 4,
                        ),
                      ),
                      Icon(
                        Icons.picture_as_pdf_rounded,
                        color: Colors.white.withOpacity(0.9),
                        size: 26,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.generatingPdf,
                    style: GoogleFonts.cairo(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.pleaseWaitPreparingSchedule,
                    style: GoogleFonts.cairo(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static Future<void> generateAndOpenPdf({
    required BuildContext context,
    required GlobalKey tableKey,
    required String fileName,
    String? tableCaption,
  }) async {
    _showLoadingDialog(context);

    try {
      // Load Arabic font
      final arabicFont = await _loadArabicFont();

      // 1. Capture the widget as an image
      final boundary = tableKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        if (context.mounted) Navigator.pop(context);
        return;
      }

      // Ensure the boundary is fully painted
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        if (context.mounted) Navigator.pop(context);
        return;
      }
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
                  mainAxisAlignment: pw.MainAxisAlignment.start,
                  children: [
                    pw.Container(
                      width: 72,
                      height: 72,
                      decoration: const pw.BoxDecoration(shape: pw.BoxShape.rectangle),
                      child: pw.Image(logoImage, fit: pw.BoxFit.contain),
                    ),
                    pw.SizedBox(width: 24),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          collegeName,
                          style: pw.TextStyle(
                            font: arabicFont,
                            fontSize: 16,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.black,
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

      // Dismiss dialog before showing standard Print UI
      if (context.mounted) {
        Navigator.pop(context);
      }

      // 3. Save and Open
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: fileName,
      );
    } catch (e) {
      debugPrint('Error generating PDF: $e');
      if (context.mounted) {
        Navigator.pop(context);
      }
    }
  }
}
