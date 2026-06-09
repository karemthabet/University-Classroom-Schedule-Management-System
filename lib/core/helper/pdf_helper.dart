import 'dart:ui' as ui;
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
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

  /// Fetches image bytes from a URL using Dio (works on Web + Mobile + Desktop).
  static Future<Uint8List?> _fetchNetworkImage(String url) async {
    try {
      debugPrint('[PDF] Fetching image from URL: $url');
      final dio = Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Accept': 'image/jpeg,image/png,image/*,*/*'},
      ));

      final response = await dio.get<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );

      debugPrint('[PDF] Image fetch response status: ${response.statusCode}');
      if (response.statusCode == 200 && response.data != null) {
        final bytes = Uint8List.fromList(response.data!);
        debugPrint('[PDF] Image fetched successfully, size: ${bytes.length} bytes');
        return bytes;
      } else {
        debugPrint('[PDF] Failed to fetch image, status: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('[PDF] Error fetching network image from $url: $e');
    }
    return null;
  }

  /// Loads Arabic (Cairo) font from local assets defined in pubspec.yaml.
  static Future<pw.Font> _loadArabicFont() async {
    if (_cachedArabicFont != null) {
      return _cachedArabicFont!;
    }

    try {
      // Primary: load Cairo-Regular from local assets (defined in pubspec.yaml)
      final fontData = await rootBundle.load('assets/fonts/Cairo-Regular.ttf');
      _cachedArabicFont = pw.Font.ttf(fontData);
      debugPrint('[PDF] Cairo font loaded from assets/fonts/Cairo-Regular.ttf');
      return _cachedArabicFont!;
    } catch (e) {
      debugPrint('[PDF] Error loading Cairo font from assets: $e');
    }

    try {
      // Fallback: try google_fonts package path
      final fontData = await rootBundle.load('packages/google_fonts/fonts/Cairo-Regular.ttf');
      _cachedArabicFont = pw.Font.ttf(fontData);
      debugPrint('[PDF] Cairo font loaded from google_fonts package');
      return _cachedArabicFont!;
    } catch (e) {
      debugPrint('[PDF] Error loading Cairo font from google_fonts package: $e');
    }

    // Final fallback
    debugPrint('[PDF] Using Helvetica fallback font');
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
                color: const Color(0xFF0F172A).withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white10, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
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
                        color: Colors.white.withValues(alpha: 0.9),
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
    String? facultyName,
    String? facultyLogoUrl,
  }) async {
    _showLoadingDialog(context);
    // Allow the UI to render the loading dialog before starting heavy work
    await Future.delayed(const Duration(milliseconds: 200));

    try {
      // Load Arabic font
      final arabicFont = await _loadArabicFont();

      // 1. Capture the widget as an image
      final currentCtx = tableKey.currentContext;
      if (currentCtx != null) {
        try {
          await Scrollable.ensureVisible(
            currentCtx,
            duration: const Duration(milliseconds: 100),
            alignment: 0.5,
          );
          // Allow layout and repaint to settle after scroll
          await Future.delayed(const Duration(milliseconds: 150));
        } catch (e) {
          debugPrint('[PDF] Scrollable.ensureVisible failed: $e');
        }
      }

      final boundary = tableKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        if (context.mounted) Navigator.pop(context);
        return;
      }

      // Ensure the boundary is fully painted
      if (kDebugMode && boundary.debugNeedsPaint) {
        await Future.delayed(const Duration(milliseconds: 50));
      }

      // Wait for the current frame to fully complete (prevents toImage() null errors on web)
      await WidgetsBinding.instance.endOfFrame;
      await Future.delayed(const Duration(milliseconds: 100));

      final double ratio = kIsWeb ? 1.5 : 3.0;
      final image = await boundary.toImage(pixelRatio: ratio);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        if (context.mounted) Navigator.pop(context);
        return;
      }
      final pngBytes = byteData.buffer.asUint8List();
      final imageProvider = pw.MemoryImage(pngBytes);

      final double logicalWidth = image.width.toDouble() / ratio;
      final double logicalHeight = image.height.toDouble() / ratio;

      final logoBytes = await rootBundle.load('assets/images/logo.png');
      final logoImage = pw.MemoryImage(logoBytes.buffer.asUint8List());

      final role = GetStoragePrefs.getRole();
      final isUniversityAdmin = role == 'UniversityAdmin';

      final String collegeName = facultyName ??
          (GetStoragePrefs.read(AppConstants.facultyName) as String? ?? 'اسم الكلية');

      // Load College Logo
      pw.MemoryImage? collegeLogoImage;
      String collegeLogoPath = facultyLogoUrl ?? '';
      if (collegeLogoPath.isEmpty && !isUniversityAdmin) {
        collegeLogoPath = GetStoragePrefs.read(AppConstants.facultyLogoUrl) as String? ?? '';
      }

      debugPrint('[PDF] College logo raw path: "$collegeLogoPath"');
      if (collegeLogoPath.isNotEmpty) {
        String fullUrl = collegeLogoPath.trim();
        // Normalize URL
        if (!fullUrl.startsWith('http://') && !fullUrl.startsWith('https://')) {
          if (!fullUrl.startsWith('/')) {
            fullUrl = '/$fullUrl';
          }
          fullUrl = 'https://hallsmanagmentsystem.runasp.net$fullUrl';
        }
        debugPrint('[PDF] Fetching college logo from: $fullUrl');
        final bytes = await _fetchNetworkImage(fullUrl);
        if (bytes != null) {
          collegeLogoImage = pw.MemoryImage(bytes);
          debugPrint('[PDF] College logo loaded successfully');
        } else {
          debugPrint('[PDF] College logo fetch returned null, will use placeholder');
        }
      } else {
        debugPrint('[PDF] College logo URL is empty');
      }

      // Ensure a minimum page width of 750 to fit headers and signatures nicely
      final double pageWidth = (logicalWidth + 60).clamp(750.0, double.infinity);
      final double pageHeight = logicalHeight + 252;
      final pageFormat = PdfPageFormat(pageWidth, pageHeight, marginAll: 30);

      // 2. Create PDF
      final pdf = pw.Document();
      pdf.addPage(
        pw.Page(
          pageFormat: pageFormat,
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    // Right side: University Logo
                    pw.Container(
                      width: 80,
                      height: 80,
                      child: pw.Image(logoImage, fit: pw.BoxFit.contain),
                    ),

                    // Center: College Name and Table Caption
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.center,
                        mainAxisAlignment: pw.MainAxisAlignment.center,
                        children: [
                          pw.Text(
                            collegeName,
                            style: pw.TextStyle(
                              font: arabicFont,
                              fontSize: 18,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.black,
                            ),
                            textDirection: pw.TextDirection.rtl,
                            textAlign: pw.TextAlign.center,
                          ),
                          pw.SizedBox(height: 4),
                          if (tableCaption != null && tableCaption.isNotEmpty)
                            pw.Text(
                              tableCaption,
                              style: pw.TextStyle(
                                font: arabicFont,
                                fontSize: 12,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.grey700,
                              ),
                              textDirection: pw.TextDirection.rtl,
                              textAlign: pw.TextAlign.center,
                            ),
                        ],
                      ),
                    ),

                    // Left side: College Logo (Network Image)
                    pw.Container(
                      width: 80,
                      height: 80,
                      child: collegeLogoImage != null
                          ? pw.Image(collegeLogoImage, fit: pw.BoxFit.contain)
                          : pw.SizedBox(width: 80, height: 80),
                    ),
                  ],
                ),
                pw.SizedBox(height: 10),
                pw.Divider(color: PdfColors.blueGrey700, thickness: 1.5),
                pw.SizedBox(height: 12),
                pw.Expanded(
                  child: pw.Center(
                    child: pw.Container(
                      width: logicalWidth,
                      height: logicalHeight,
                      child: pw.Image(imageProvider, fit: pw.BoxFit.contain),
                    ),
                  ),
                ),
                pw.SizedBox(height: 12),
                pw.Divider(color: PdfColors.blueGrey700, thickness: 1.5),
                pw.SizedBox(height: 14),
                pw.Row(
                  children: [
                    // Left: Dean signature
                    pw.Padding(
                      padding: const pw.EdgeInsets.only(left: 40),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.center,
                        children: [
                          pw.Text(
                            'توقيع عميد الكلية',
                            style: pw.TextStyle(
                              font: arabicFont,
                              fontSize: 12,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.black,
                            ),
                            textDirection: pw.TextDirection.rtl,
                          ),
                          pw.SizedBox(height: 35),
                          pw.Container(
                            width: 150,
                            height: 1,
                            color: PdfColors.grey400,
                          ),
                        ],
                      ),
                    ),
                    pw.Spacer(),
                    // Right: Faculty member signature
                    pw.Padding(
                      padding: const pw.EdgeInsets.only(right: 40),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.center,
                        children: [
                          pw.Text(
                            'توقيع عضو هيئة التدريس',
                            style: pw.TextStyle(
                              font: arabicFont,
                              fontSize: 12,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.black,
                            ),
                            textDirection: pw.TextDirection.rtl,
                          ),
                          pw.SizedBox(height: 35),
                          pw.Container(
                            width: 150,
                            height: 1,
                            color: PdfColors.grey400,
                          ),
                        ],
                      ),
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
      if (kIsWeb) {
        await Printing.sharePdf(
          bytes: await pdf.save(),
          filename: fileName,
        );
      } else {
        await Printing.layoutPdf(
          onLayout: (PdfPageFormat format) async => pdf.save(),
          name: fileName,
        );
      }
    } catch (e) {
      debugPrint('[PDF] Error generating PDF: $e');
      if (context.mounted) {
        Navigator.pop(context);
        
        String friendlyMessage = 'حدث خطأ أثناء تصدير ملف PDF: $e';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(friendlyMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 7),
          ),
        );
      }
    }
  }
}
