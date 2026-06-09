import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/core/utils/constants/api_constants.dart';
import 'package:whatsapp/features/level_schedules/data/models/level_reservation_model.dart';
import 'package:whatsapp/features/staff_schedules/data/models/instructor_schedule_model.dart';
import 'package:whatsapp/l10n/app_localizations.dart';
import 'package:whatsapp/core/helper/pdf_helper.dart';
import 'package:whatsapp/core/widgets/empty_state_widget.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/utils/constants/app_constants.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';


class StaffSchedulesBody extends StatefulWidget {
  final String? initialSearchQuery;
  final int? facultyId;
  final bool hideHeader;
  const StaffSchedulesBody({
    super.key,
    this.initialSearchQuery,
    this.facultyId,
    this.hideHeader = false,
  });

  @override
  State<StaffSchedulesBody> createState() => _StaffSchedulesBodyState();
}

class _StaffSchedulesBodyState extends State<StaffSchedulesBody> {
  final TextEditingController _searchController = TextEditingController();

  List<InstructorScheduleModel> _allInstructors = [];
  List<InstructorScheduleModel> _filteredInstructors = [];
  bool _isLoading = true;
  String? _error;
  final Map<String, GlobalKey> _tableKeys = {};

  static const double _dayColWidth = 65.0;
  static const double _slotWidth = 130.0;
  static const double _headerHeight = 50.0;
  static const double _rowHeight = 100.0;

  GlobalKey _getOrTableKey(String name) {
    return _tableKeys.putIfAbsent(name, () => GlobalKey());
  }

  final List<Map<String, dynamic>> _fixedTimeSlots = [
    {'id': 1, 'label': '1', 'time': '08:45 - 09:35', 'startTimeText': '08:45:00'},
    {'id': 2, 'label': '2', 'time': '09:35 - 10:25', 'startTimeText': '09:35:00'},
    {'id': 3, 'label': '3', 'time': '10:30 - 11:20', 'startTimeText': '10:30:00'},
    {'id': 4, 'label': '4', 'time': '11:20 - 12:10', 'startTimeText': '11:20:00'},
    {'id': 5, 'label': '5', 'time': '12:30 - 01:20', 'startTimeText': '12:30:00'},
    {'id': 6, 'label': '6', 'time': '01:20 - 02:10', 'startTimeText': '01:20:00'},
    {'id': 7, 'label': '7', 'time': '02:15 - 03:05', 'startTimeText': '02:15:00'},
    {'id': 8, 'label': '8', 'time': '03:05 - 03:55', 'startTimeText': '03:05:00'},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialSearchQuery != null) {
      _searchController.text = widget.initialSearchQuery!;
    }
    _loadData();
    _searchController.addListener(_onSearch);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final api = getIt<ApiService>();
      final response = await api.get(
        ApiPaths.getAllGroupedByInstructor,
        queryParameters: widget.facultyId != null ? {'facultyId': widget.facultyId} : null,
      );
      final instructors = (response as List)
          .map((e) => InstructorScheduleModel.fromJson(e as Map<String, dynamic>))
          .toList();
      if (mounted) {
        setState(() {
          _allInstructors = instructors;
          final q = _searchController.text.trim().toLowerCase();
          _filteredInstructors = q.isEmpty 
              ? instructors 
              : instructors.where((i) => i.instructorName.toLowerCase().contains(q)).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() { _isLoading = false; _error = e.toString(); });
    }
  }

  void _onSearch() {
    final q = _searchController.text.trim().toLowerCase();
    setState(() {
      _filteredInstructors = q.isEmpty
          ? _allInstructors
          : _allInstructors
              .where((i) => i.instructorName.toLowerCase().contains(q))
              .toList();
    });
  }

  String _getReservationTypeLabel(int? type, AppLocalizations l10n) {
    final isAr = l10n.localeName == 'ar';
    switch (type) {
      case 0:
        return isAr ? 'معمل' : 'Lab';
      case 1:
        return isAr ? 'محاضرة' : 'Lecture';
      case 2:
        return isAr ? 'إرشاد أكاديمي' : 'Academic Advising';
      case 3:
        return isAr ? 'جودة' : 'Quality';
      case 4:
        return isAr ? 'ساعات مكتبية' : 'Office Hours';
      case 5:
        return isAr ? 'فارغ' : 'Free';
      case 6:
        return isAr ? 'آخر' : 'Other';
      default:
        return isAr ? 'آخر' : 'Other';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localizedDays = [
      {'id': 1, 'name': l10n.saturday},
      {'id': 2, 'name': l10n.sunday},
      {'id': 3, 'name': l10n.monday},
      {'id': 4, 'name': l10n.tuesday},
      {'id': 5, 'name': l10n.wednesday},
      {'id': 6, 'name': l10n.thursday},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: CustomScrollView(
        slivers: [
          // ==================== PREMIUM HEADER ====================
          if (!widget.hideHeader)
            SliverToBoxAdapter(
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(40.w, 80.h, 40.w, 50.h),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF0F172A),
                      Color(0xFF1E293B),
                      Color(0xFF12527F),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      top: -60.h,
                      right: -40.w,
                      child: Container(
                        width: 220.r,
                        height: 220.r,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.04),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(18.r),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(24.r),
                            border: Border.all(color: Colors.white24, width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.people_alt_rounded,
                            color: Colors.white,
                            size: 32.sp,
                          ),
                        ),
                        28.w.pw,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.staffSchedules,
                              style: GoogleFonts.cairo(
                                fontSize: 32.sp,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                height: 1.1,
                              ),
                            ),
                            4.h.ph,
                            Text(
                              l10n.browseStaffSchedulesSubtitle,
                              style: GoogleFonts.cairo(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w400,
                                color: Colors.white.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

          // ==================== SEARCH SECTION ====================
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.fromLTRB(40.w, 32.h, 40.w, 24.h),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.searchFacultyMemberTitle,
                    style: GoogleFonts.cairo(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.sp,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                  16.h.ph,
                  TextField(
                    controller: _searchController,
                    onChanged: (v) => _onSearch(),
                    decoration: InputDecoration(
                      hintText: l10n.searchFacultyMember,
                      hintStyle: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 14.sp),
                      prefixIcon: Icon(Icons.search_rounded, color: const Color(0xFF12527F), size: 22.sp),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _searchController.clear();
                                _onSearch();
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: const BorderSide(color: Color(0xFF12527F), width: 1.5),
                      ),
                      contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ==================== BODY SECTION ====================
          SliverPadding(
            padding: EdgeInsets.all(32.r),
            sliver: _isLoading
                ? const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator(color: Color(0xFF12527F))),
                  )
                : _error != null
                    ? SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: Text(_error!, style: GoogleFonts.cairo(color: Colors.red))),
                      )
                    : _filteredInstructors.isEmpty
                        ? SliverFillRemaining(
                            hasScrollBody: false,
                            child: EmptyStateWidget(
                              title: l10n.noSchedulesFound,
                              description: l10n.noFacultyMembersFound,
                              icon: Icons.person_off_outlined,
                              onRetry: _loadData,
                              retryText: l10n.retry,
                            ),
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final inst = _filteredInstructors[index];
                                return Padding(
                                  padding: EdgeInsets.only(bottom: 48.h),
                                  child: _buildInstructorSection(inst, localizedDays, l10n),
                                );
                              },
                              childCount: _filteredInstructors.length,
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructorSection(InstructorScheduleModel inst, List<Map<String, dynamic>> days, AppLocalizations l10n) {
    final key = _getOrTableKey(inst.instructorName);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Name Banner
        Container(
          padding: EdgeInsets.all(20.r),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(12.r),
                decoration: BoxDecoration(
                  color: const Color(0xFF12527F).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Icon(Icons.school_rounded, color: const Color(0xFF12527F), size: 24.sp),
              ),
              20.w.pw,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      inst.instructorName,
                      style: GoogleFonts.cairo(fontSize: 20.sp, fontWeight: FontWeight.w800, color: const Color(0xFF1E293B)),
                    ),
                    Text(
                      '${inst.reservations.length} ${l10n.confirmedBookings}',
                      style: GoogleFonts.cairo(fontSize: 12.sp, color: const Color(0xFF64748B), fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              if (GetStoragePrefs.read<String>(AppConstants.role)?.startsWith('Faculty_Admin') ?? false) ...[
                ElevatedButton.icon(
                  onPressed: () => _showDeleteInstructorReservationsDialog(inst.instructorId, inst.instructorName),
                  icon: const Icon(Icons.delete_forever_rounded, size: 20),
                  label: Text(
                    l10n.localeName == 'ar' ? 'حذف الجدول' : 'Delete Schedule',
                    style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFFE11D48),
                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      side: const BorderSide(color: Color(0xFFE11D48), width: 1),
                    ),
                    elevation: 0,
                  ),
                ),
                16.w.pw,
              ],
              ElevatedButton.icon(
                onPressed: () => PdfHelper.generateAndOpenPdf(
                  context: context,
                  tableKey: key,
                  fileName: 'Schedule_${inst.instructorName}.pdf',
                  tableCaption: 'جدول المحاضرات الدراسي - د. ${inst.instructorName}',
                ),
                icon: const Icon(Icons.picture_as_pdf_rounded, size: 20),
                label: Text(l10n.downloadPdf, style: GoogleFonts.cairo(fontWeight: FontWeight.w700)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE11D48),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                  elevation: 0,
                ),
              ),
            ],
          ),
        ),
        16.h.ph,
        _buildScheduleTypeLegend(l10n),
        24.h.ph,
        // Timetable
        _buildTimetableWithScroll(inst.reservations, days, l10n, key),
      ],
    );
  }

  Widget _buildTimetableWithScroll(List<LevelReservationModel> reservations, List<Map<String, dynamic>> days, AppLocalizations l10n, GlobalKey tableKey) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: RepaintBoundary(
        key: tableKey,
        child: _buildTimetable(reservations, days, l10n),
      ),
    );
  }

  Widget _buildScheduleTypeLegend(AppLocalizations l10n) {
    final isAr = l10n.localeName == 'ar';
    final items = [
      MapEntry(_reservationTypeColor(0), isAr ? 'معمل' : 'Lab'),
      MapEntry(_reservationTypeColor(1), isAr ? 'محاضرة' : 'Lecture'),
      MapEntry(_reservationTypeColor(2), isAr ? 'إرشاد أكاديمي' : 'Academic Advising'),
      MapEntry(_reservationTypeColor(3), isAr ? 'جودة' : 'Quality'),
      MapEntry(_reservationTypeColor(4), isAr ? 'ساعات مكتبية' : 'Office Hours'),
      MapEntry(_reservationTypeColor(5), isAr ? 'فارغ' : 'Free'),
      MapEntry(_reservationTypeColor(6), isAr ? 'آخر' : 'Other'),
    ];

    return Wrap(
      spacing: 14.w,
      runSpacing: 10.h,
      children: items.map((item) => _legendItem(item.key, item.value)).toList(),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color.withOpacity(0.24), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12.r,
            height: 12.r,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          8.w.pw,
          Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF334155),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimetable(List<LevelReservationModel> reservations, List<Map<String, dynamic>> days, AppLocalizations l10n) {
    const double dayColW = _dayColWidth;
    const double slotW   = _slotWidth;
    const double headerH = _headerHeight;
    const double rowH    = _rowHeight;

    const double totalW = dayColW + (slotW * 8);
    final double totalH = headerH + (days.length * rowH);

    final textDir = Directionality.of(context);

    return Container(
      width: totalW,
      height: totalH,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Grid lines
          _buildGrid(days.length, dayColW, slotW, headerH, rowH, totalW, textDir),

          // Header: Time labels
          Positioned.directional(
            textDirection: textDir,
            top: 0, start: dayColW,
            child: Row(
              children: _fixedTimeSlots.map((s) => Column(
                children: [
                  _cell(s['time'] as String, slotW, 35, color: const Color(0xFF0F172A), textColor: Colors.white.withOpacity(0.7), forceLtr: true),
                  _cell(s['label'], slotW, 25, color: const Color(0xFF1E293B), textColor: Colors.white),
                ],
              )).toList(),
            ),
          ),
          // Corner
          Positioned.directional(
            textDirection: textDir,
            top: 0, start: 0,
            child: Row(children: [
              _cell(l10n.day, dayColW, 60, color: const Color(0xFF0F172A), textColor: Colors.white),
            ]),
          ),

          // Day rows
          ...List.generate(days.length, (i) {
            final day = days[i];
            return Positioned.directional(
              textDirection: textDir,
              top: headerH + (i * rowH), start: 0,
              child: _dayCell(day['name'] as String, dayColW, rowH),
            );
          }),

          // Reservations
          ..._buildCards(reservations, days, dayColW, slotW, headerH, rowH, textDir),
        ],
      ),
    );
  }

  Widget _buildGrid(int rowCount, double dayW, double slotW, double headH, double rowH, double totalW, TextDirection textDir) {
    return Stack(children: [
      ...List.generate(rowCount + 1, (i) => Positioned.directional(
        textDirection: textDir,
        top: headH + (i * rowH), start: 0, end: 0,
        child: Container(height: 1, color: const Color(0xFFF1F5F9)),
      )),
      ...List.generate(9, (i) => Positioned.directional(
        textDirection: textDir,
        start: dayW + (i * slotW), top: 0, bottom: 0,
        child: Container(width: 1, color: const Color(0xFFF1F5F9)),
      )),
    ]);
  }

  Widget _cell(String title, double w, double h, {Color color = Colors.white, Color textColor = Colors.black, bool forceLtr = false}) {
    Widget textWidget = Text(
      title,
      textAlign: TextAlign.center,
      style: GoogleFonts.cairo(
        fontWeight: FontWeight.w800,
        fontSize: 11.sp,
        color: textColor,
      ),
    );
    if (forceLtr) {
      textWidget = Directionality(textDirection: TextDirection.ltr, child: textWidget);
    }
    return Container(
      width: w, height: h,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: Colors.white.withOpacity(0.05), width: 0.5),
      ),
      child: textWidget,
    );
  }

  Widget _dayCell(String name, double width, double height) {
    return Container(
      width: width, height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1),
      ),
      alignment: Alignment.center,
      child: Text(
        name,
        textAlign: TextAlign.center,
        style: GoogleFonts.cairo(
          fontWeight: FontWeight.w900,
          fontSize: 11.sp,
          color: const Color(0xFF1E293B),
        ),
      ),
    );
  }

  List<Widget> _buildCards(List<LevelReservationModel> reservations, List<Map<String, dynamic>> days,
      double dayW, double slotW, double headH, double rowH, TextDirection textDir) {
    // Deduplicate by id
    final Map<int, LevelReservationModel> unique = {};
    for (final r in reservations) { unique[r.id] = r; }

    final l10n = AppLocalizations.of(context)!;

    return unique.values.map((res) {
      int startIdx = 0;
      if (res.timeSlots.isNotEmpty) {
        final sortedSlots = res.timeSlots.toList()..sort((a, b) => a.id.compareTo(b.id));
        String rawSt = sortedSlots.first.startTime.trim();
        if (rawSt.length >= 5) rawSt = rawSt.substring(0, 5);

        startIdx = _fixedTimeSlots.indexWhere((s) {
          final fixSt = s['startTimeText'] as String;
          return fixSt.startsWith(rawSt);
        });
        if (startIdx == -1) startIdx = _fixedTimeSlots.indexWhere((s) => s['id'] == res.startTimeSlotId);
      } else {
        startIdx = _fixedTimeSlots.indexWhere((s) => s['id'] == res.startTimeSlotId);
      }
      if (startIdx == -1) startIdx = 0;

      int slotCount = res.slotCount > 0 ? res.slotCount : res.timeSlots.length;
      if (slotCount == 0) slotCount = 1;

      // Find the row (day index)
      final dayIdx = days.indexWhere((d) => d['id'] == res.dayId);
      if (dayIdx == -1) return const SizedBox.shrink();

      final double x = dayW + (startIdx * slotW);
      final double y = headH + (dayIdx * rowH);
      final double w = slotCount * slotW;

      final primaryColor = _reservationTypeColor(res.reservationType);
      final bgColor = _reservationTypeBackground(res.reservationType);

      return Positioned.directional(
        textDirection: textDir,
        top: y,
        start: x,
        width: w,
        height: rowH,
        child: Container(
          margin: EdgeInsets.all(2.r),
          padding: EdgeInsets.symmetric(horizontal: 5.r, vertical: 3.r),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: primaryColor.withOpacity(0.2), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withOpacity(0.06),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 3.r,
                  height: 16.r,
                  decoration: BoxDecoration(
                    color: primaryColor,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 6.r, vertical: 2.r),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    child: Text(
                      _getReservationTypeLabel(res.reservationType, l10n),
                      style: GoogleFonts.cairo(
                        fontSize: 8.sp,
                        fontWeight: FontWeight.w800,
                        color: primaryColor,
                        height: 1.1,
                      ),
                    ),
                  ),
                  2.h.ph,
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      res.subjectName,
                      style: GoogleFonts.cairo(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF1E293B),
                        height: 1.1,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  1.h.ph,
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      res.levelName,
                      style: GoogleFonts.cairo(
                        fontSize: 9.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF64748B),
                        height: 1.1,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Divider(height: 4.h, color: primaryColor.withOpacity(0.1)),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.location_on_rounded, size: 9.sp, color: primaryColor),
                        4.w.pw,
                        Text(
                          res.hallName,
                          style: GoogleFonts.poppins(
                            fontSize: 9.sp,
                            fontWeight: FontWeight.w800,
                            color: primaryColor,
                            height: 1.1,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  if (res.registeredStudentsCount != null && res.registeredStudentsCount! > 0) ...[
                    2.h.ph,
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 6.r, vertical: 2.r),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0F9FF),
                          borderRadius: BorderRadius.circular(6.r),
                          border: Border.all(color: const Color(0xFF0EA5E9).withOpacity(0.2), width: 0.8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.people_alt_rounded, size: 9.sp, color: const Color(0xFF0EA5E9)),
                            3.w.pw,
                            Text(
                              '${res.registeredStudentsCount}',
                              style: GoogleFonts.poppins(
                                fontSize: 8.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF0369A1),
                                height: 1.1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (res.groupNames.isNotEmpty) ...[
                    2.h.ph,
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        res.groupNames.toSet().join(' / '),
                        style: GoogleFonts.poppins(
                          fontSize: 8.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF94A3B8),
                          height: 1.1,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  Color _reservationTypeColor(int? type) {
    switch (type) {
      case 0:
        return const Color(0xFF0D9488); // Lab (Teal)
      case 1:
        return const Color(0xFF2563EB); // Lecture (Blue)
      case 2:
        return const Color(0xFFEA580C); // AcademicAdvising (Orange)
      case 3:
        return const Color(0xFFC026D3); // Quality / Midterm (Fuchsia)
      case 4:
        return const Color(0xFF16A34A); // OfficeHours / Final (Green)
      case 5:
        return const Color(0xFF64748B); // Free (Slate/Gray)
      case 6:
        return const Color(0xFFBE123C); // Other (Rose)
      default:
        return const Color(0xFF3B82F6);
    }
  }

  Color _reservationTypeBackground(int? type) {
    switch (type) {
      case 0:
        return const Color(0xFFF0FDFA);
      case 1:
        return const Color(0xFFEFF6FF);
      case 2:
        return const Color(0xFFFFF7ED);
      case 3:
        return const Color(0xFFFDF4FF);
      case 4:
        return const Color(0xFFF0FDF4);
      case 5:
        return const Color(0xFFF8FAFC);
      case 6:
        return const Color(0xFFFFF1F2);
      default:
        return const Color(0xFFEFF6FF);
    }
  }

  Future<void> _showDeleteInstructorReservationsDialog(int instructorId, String instructorName) async {
    final l10n = AppLocalizations.of(context)!;
    final isAr = l10n.localeName == 'ar';
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Text(
          isAr ? 'تأكيد الحذف النهائي' : 'Confirm Permanent Deletion',
          style: GoogleFonts.cairo(fontWeight: FontWeight.w900, color: const Color(0xFFE11D48)),
        ),
        content: Text(
          isAr
              ? 'هل أنت متأكد من مسح جميع حجوزات د. ($instructorName)؟\nهذا الإجراء لا يمكن التراجع عنه.'
              : 'Are you sure you want to delete all reservations for Dr. ($instructorName)?\nThis action cannot be undone.',
          style: GoogleFonts.cairo(fontWeight: FontWeight.w600, fontSize: 16.sp),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel, style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: const Color(0xFF64748B))),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE11D48),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
            child: Text(
              isAr ? 'حذف الكل' : 'Delete All',
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      setState(() {
        _isLoading = true;
      });
      try {
        final api = getIt<ApiService>();
        await api.delete(
          'api/Reservation/DeleteReservationForSpecificInstructor?instructorId=$instructorId',
        );
        if (mounted) {
          AppSnackBar.success(
            context,
            isAr ? 'تم مسح جميع حجوزات المحاضر بنجاح' : 'All reservations for the instructor deleted successfully',
          );
          _loadData();
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          AppSnackBar.error(
            context,
            isAr ? 'حدث خطأ أثناء الحذف' : 'An error occurred while deleting',
          );
        }
      }
    }
  }
}
