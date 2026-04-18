import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_cubit.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_state.dart';
import 'package:whatsapp/l10n/app_localizations.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class LevelSchedulesBody extends StatefulWidget {
  const LevelSchedulesBody({super.key});

  @override
  State<LevelSchedulesBody> createState() => _LevelSchedulesBodyState();
}

class _LevelSchedulesBodyState extends State<LevelSchedulesBody> {
  int? _selectedLevelId;
  final List<String> _dayKeys = [
    'saturday',
    'sunday',
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
  ];
  
  final List<Map<String, String>> _timeSlots = [
    {'label': '1st', 'time': '08:45-09:35'},
    {'label': '2nd', 'time': '09:35-10:25'},
    {'label': '3rd', 'time': '10:30-11:20'},
    {'label': '4th', 'time': '11:20-12:10'},
    {'label': '5th', 'time': '12:30-01:20'},
    {'label': '6th', 'time': '01:20-02:10'},
    {'label': '7th', 'time': '02:15-03:05'},
    {'label': '8th', 'time': '03:05-03:55'},
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const primaryBlue = Color(0xFF12527F);

    return BlocBuilder<FacultyManagementCubit, FacultyManagementState>(
      builder: (context, state) {
        final levels = state.levels;
        final displayLevels = _selectedLevelId == null 
            ? levels 
            : levels.where((l) => l.id == _selectedLevelId).toList();

        return Column(
          children: [
            _buildTopBar(l10n, levels, primaryBlue),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                itemCount: displayLevels.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: 32.h),
                    child: _buildLevelScheduleCard(displayLevels[index], primaryBlue),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTopBar(AppLocalizations l10n, List<dynamic> levels, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
      decoration: BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: Colors.grey[200]!))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.calendar_view_month_rounded, color: color, size: 26.sp),
              SizedBox(width: 12.w),
              Text(l10n.levelSchedules, style: GoogleFonts.cairo(fontSize: 20.sp, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
          Row(
            children: [
              _buildLevelPicker(l10n, levels, color),
              SizedBox(width: 12.w),
              _buildExportButton(l10n),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLevelPicker(AppLocalizations l10n, List<dynamic> levels, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(8.r)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int?>(
          value: _selectedLevelId,
          hint: Text('جميع المستويات', style: GoogleFonts.cairo(fontSize: 13.sp)),
          items: [
            const DropdownMenuItem(value: null, child: Text('جميع المستويات')),
            ...levels.map((l) => DropdownMenuItem(value: l.id, child: Text(l.name))),
          ],
          onChanged: (val) => setState(() => _selectedLevelId = val),
        ),
      ),
    );
  }

  Widget _buildExportButton(AppLocalizations l10n) {
    return IconButton(
      onPressed: _exportToPdf,
      icon: const Icon(Icons.picture_as_pdf_outlined, color: Color(0xFFEF4444)),
      tooltip: l10n.exportPdf,
    );
  }

  Widget _buildLevelScheduleCard(dynamic level, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
            decoration: BoxDecoration(color: color.withOpacity(0.05), borderRadius: BorderRadius.vertical(top: Radius.circular(12.r))),
            child: Text(level.name, style: GoogleFonts.cairo(fontSize: 16.sp, fontWeight: FontWeight.bold, color: color)),
          ),
          _buildCompactGrid(level),
        ],
      ),
    );
  }

  Widget _buildCompactGrid(dynamic level) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate cell widths to fit screen
        // 1 column for Day, 1 for Track, 8 for time slots
        final availableWidth = constraints.maxWidth;
        final dayWidth = 40.w;
        final trackWidth = 50.w;
        final slotWidth = (availableWidth - dayWidth - trackWidth) / 8;

        return Column(
          children: [
            // Header Row
            Row(
              children: [
                _buildHeaderCell('Days', dayWidth, 40.h),
                _buildHeaderCell('Trk', trackWidth, 40.h),
                ..._timeSlots.map((slot) => _buildHeaderCell(slot['label']!, slotWidth, 40.h, sub: slot['time'])),
              ],
            ),
            // Data Rows
            ..._dayKeys.asMap().entries.map((entry) => _buildDayRow(entry.value, entry.key, level, dayWidth, trackWidth, slotWidth)).toList(),
          ],
        );
      },
    );
  }

  Widget _buildHeaderCell(String label, double width, double height, {String? sub}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: const Color(0xFFF1F5F9), border: Border.all(color: const Color(0xFFE2E8F0), width: 0.5)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: GoogleFonts.poppins(fontSize: 11.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
          if (sub != null) Text(sub, style: GoogleFonts.poppins(fontSize: 7.sp, color: const Color(0xFF64748B))),
        ],
      ),
    );
  }

  Widget _buildDayRow(String dayKey, int dayIndex, dynamic level, double dayW, double trackW, double slotW) {
    final l10n = AppLocalizations.of(context)!;
    final depts = ['CS', 'AI', 'IS', 'NT'];
    
    // Get localized day name
    String localizedDay;
    switch (dayKey) {
      case 'saturday': localizedDay = l10n.saturday; break;
      case 'sunday': localizedDay = l10n.sunday; break;
      case 'monday': localizedDay = l10n.monday; break;
      case 'tuesday': localizedDay = l10n.tuesday; break;
      case 'wednesday': localizedDay = l10n.wednesday; break;
      case 'thursday': localizedDay = l10n.thursday; break;
      default: localizedDay = dayKey;
    }

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: dayW,
              height: 100.h * depts.length,
              decoration: BoxDecoration(
                color: const Color(0xFF12527F).withOpacity(0.02),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 0.5),
              ),
              child: RotatedBox(
                quarterTurns: 3,
                child: Center(
                  child: Text(
                    localizedDay,
                    style: GoogleFonts.cairo(
                      fontWeight: FontWeight.bold,
                      fontSize: 10.sp,
                      color: const Color(0xFF12527F),
                    ),
                  ),
                ),
              ),
            ),
            Column(
              children: depts.asMap().entries.map((entry) => Row(
                children: [
                  Container(
                    width: trackW,
                    height: 100.h,
                    decoration: BoxDecoration(color: _getDeptColor(entry.value), border: Border.all(color: const Color(0xFFE2E8F0), width: 0.5)),
                    child: Center(child: Text(entry.value, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 10.sp))),
                  ),
                  ...List.generate(8, (i) => _buildScheduleCell(level, entry.value, i, dayIndex, entry.key, slotW)),
                ],
              )).toList(),
            ),
          ],
        ),
        // Visual Separator between days
        Container(
          height: 8.h,
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            border: Border(
              top: BorderSide(color: const Color(0xFFE2E8F0), width: 1.5),
              bottom: BorderSide(color: const Color(0xFFE2E8F0), width: 0.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScheduleCell(dynamic level, String dept, int slotIndex, int dayIndex, int deptIndex, double width) {
    // Distributed logic for mock data
    final isOccupied = (slotIndex + dayIndex + deptIndex * 2) % 6 == 0 || (slotIndex == 3 && deptIndex == 1);
    
    if (!isOccupied) return Container(width: width, height: 100.h, decoration: BoxDecoration(border: Border.all(color: const Color(0xFFE2E8F0), width: 0.5)));

    return Container(
      width: width,
      height: 100.h,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(color: _getSlotColor(slotIndex), border: Border.all(color: const Color(0xFFE2E8F0), width: 0.5)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('CSM423', style: GoogleFonts.poppins(fontSize: 9.sp, fontWeight: FontWeight.bold), maxLines: 1),
          Text('د. محمد ماهر', style: GoogleFonts.cairo(fontSize: 8.sp), maxLines: 1),
          Text('Room 6204', style: GoogleFonts.poppins(fontSize: 8.sp), maxLines: 1),
          Container(
            margin: EdgeInsets.only(top: 4.h),
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.5), borderRadius: BorderRadius.circular(4.r)),
            child: Text('Groups: A, B', style: GoogleFonts.poppins(fontSize: 7.sp, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Color _getDeptColor(String dept) {
    switch (dept) {
      case 'CS': return const Color(0xFFE0E7FF);
      case 'AI': return const Color(0xFFDCFCE7);
      case 'IS': return const Color(0xFFFEF9C3);
      case 'NT': return const Color(0xFFFEE2E2);
      default: return Colors.white;
    }
  }

  Color _getSlotColor(int index) {
    final colors = [const Color(0xFFDCFCE7), const Color(0xFFE0E7FF), const Color(0xFFFEF9C3), const Color(0xFFF3E8FF)];
    return colors[index % colors.length];
  }

  Future<void> _exportToPdf() async {
    final pdf = pw.Document();
    pdf.addPage(pw.MultiPage(pageFormat: PdfPageFormat.a4.landscape, build: (pw.Context context) => [
      pw.Header(level: 0, text: 'University Schedules'),
      pw.Table.fromTextArray(context: context, data: [
        ['Day', 'Track', 'Period', 'Subject', 'Doctor', 'Hall', 'Groups'],
        ['Saturday', 'CS', '1st', 'IOT', 'Dr. Ahmed Hassan', '6202', 'A, B'],
      ]),
    ]));
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }
}
