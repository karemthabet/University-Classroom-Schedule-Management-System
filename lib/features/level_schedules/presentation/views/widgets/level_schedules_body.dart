import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/core/utils/constants/app_constants.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_cubit.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_state.dart';
import 'package:whatsapp/features/level_schedules/data/models/level_reservation_model.dart';
import 'package:whatsapp/features/level_schedules/presentation/manager/level_schedules_cubit.dart';
import 'package:whatsapp/l10n/app_localizations.dart';
import 'package:whatsapp/core/helper/pdf_helper.dart';
import 'package:whatsapp/core/widgets/empty_state_widget.dart';
import 'package:whatsapp/core/helper/extensions.dart';

class LevelSchedulesBody extends StatefulWidget {
  final int? reservationType;
  final String? title;
  final int? facultyId;
  final bool isReadOnly;
  final bool hideHeader;
  final String? facultyName;
  final String? facultyLogoUrl;
  const LevelSchedulesBody({
    super.key,
    this.reservationType,
    this.title,
    this.facultyId,
    this.isReadOnly = false,
    this.hideHeader = false,
    this.facultyName,
    this.facultyLogoUrl,
  });

  @override
  State<LevelSchedulesBody> createState() => _LevelSchedulesBodyState();
}

class _LevelSchedulesBodyState extends State<LevelSchedulesBody> {
  int? _selectedLevelId;
  final Map<int, GlobalKey> _tableKeys = {};

  GlobalKey _getOrTableKey(int id) {
    return _tableKeys.putIfAbsent(id, () => GlobalKey());
  }

  // تصغير عرض الأعمدة/الارتفاعات لتقليل حجم الجداول وظهورها أوضح
  static const double _dayColWidth = 50.0;
  static const double _groupColWidth = 65.0;
  static const double _hierarchyWidth = _dayColWidth + _groupColWidth;
  static const double _slotWidth = 130.0;
  static const double _headerHeight = 42.0;
  static const double _rowHeight = 70.0;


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
    _initialLoad();
  }

  @override
  void didUpdateWidget(covariant LevelSchedulesBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reservationType != widget.reservationType) {
      _initialLoad();
    }
  }

  void _initialLoad() {
    if (widget.facultyId != null) {
      context.read<FacultyManagementCubit>().fetchLevelsByFacultyId(widget.facultyId!);
    } else {
      context.read<FacultyManagementCubit>().fetchLevels();
    }
    final facultyId = widget.facultyId ?? GetStoragePrefs.read<int>(AppConstants.facultyId) ?? 0;
    
    if (widget.reservationType == 3) {
      if (widget.facultyId != null) {
        context.read<LevelSchedulesCubit>().fetchMidtermSchedulesForFaculty(widget.facultyId!);
      } else {
        context.read<LevelSchedulesCubit>().fetchMidtermSchedules();
      }
    } else if (widget.reservationType == 4) {
      if (widget.facultyId != null) {
        context.read<LevelSchedulesCubit>().fetchFinalSchedulesForFaculty(widget.facultyId!);
      } else {
        context.read<LevelSchedulesCubit>().fetchFinalSchedules();
      }
    } else {
      context.read<LevelSchedulesCubit>().fetchFacultySchedules(facultyId);
    }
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
      {'id': 1, 'name': l10n.saturday, 'eng': 'Saturday'},
      {'id': 2, 'name': l10n.sunday, 'eng': 'Sunday'},
      {'id': 3, 'name': l10n.monday, 'eng': 'Monday'},
      {'id': 4, 'name': l10n.tuesday, 'eng': 'Tuesday'},
      {'id': 5, 'name': l10n.wednesday, 'eng': 'Wednesday'},
      {'id': 6, 'name': l10n.thursday, 'eng': 'Thursday'},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        color: const Color(0xFF1E293B),
        backgroundColor: Colors.white,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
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
                            Icons.grid_view_rounded,
                            color: Colors.white,
                            size: 32.sp,
                          ),
                        ),
                        28.w.pw,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.title ?? l10n.levelSchedules,
                              style: GoogleFonts.cairo(
                                fontSize: 32.sp,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                height: 1.1,
                              ),
                            ),
                            4.h.ph,
                            Text(
                              l10n.browseLevelSchedulesSubtitle,
                              style: GoogleFonts.cairo(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w400,
                                color: Colors.white.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        // Global Delete Button (Only for Academic Schedules)
                        if (widget.reservationType == null && !widget.isReadOnly)
                          ElevatedButton.icon(
                            onPressed: () => _showDeleteAllFacultyConfirmDialog(),
                            icon: const Icon(Icons.delete_forever_rounded, color: Colors.white, size: 24),
                            label: Text(
                              l10n.deleteAllSchedules,
                              style: GoogleFonts.cairo(
                                fontWeight: FontWeight.w800,
                                fontSize: 14.sp,
                                color: Colors.white,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFE11D48).withOpacity(0.9),
                              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16.r),
                                side: const BorderSide(color: Colors.white24, width: 1.5),
                              ),
                              elevation: 8,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

          if (widget.reservationType != 3 && widget.reservationType != 4)
            SliverToBoxAdapter(child: _buildFilters(l10n)),


          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 32.h),
            sliver: BlocBuilder<FacultyManagementCubit, FacultyManagementState>(
              builder: (context, facultyState) {
                return BlocBuilder<LevelSchedulesCubit, LevelSchedulesState>(
                  builder: (context, state) {
                    if (state.status == LevelSchedulesStatus.loading) {
                      return const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: CircularProgressIndicator(color: Color(0xFF12527F))),
                      );
                    }
                    if (state.status == LevelSchedulesStatus.failure) {
                      return SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: Text(state.errorMessage ?? l10n.errorOccurred)),
                      );
                    }

                    var displayedReservations = state.reservations;
                    if (widget.reservationType != null) {
                      displayedReservations = state.reservations
                          .where((r) => r.reservationType == widget.reservationType)
                          .toList();
                    } else {
                      displayedReservations = state.reservations
                          .where((r) => r.reservationType == 0 || r.reservationType == 1)
                          .toList();
                    }

                    if (widget.reservationType == 3 || widget.reservationType == 4) {
                      final key = _getOrTableKey(0);
                      final reservationsToShow = displayedReservations;

                      if (reservationsToShow.isEmpty) {
                        return SliverFillRemaining(
                          hasScrollBody: false,
                          child: EmptyStateWidget(
                            title: l10n.noSchedulesFound,
                            description: widget.reservationType == 4 
                                ? l10n.noFinalExamsFound 
                                : l10n.noMidtermExamsFound,
                            icon: Icons.event_busy_rounded,
                          ),
                        );
                      }

                      return SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 60.h),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildLevelHeader(widget.title ?? l10n.examScheduleTable, key, l10n, levelId: 0),
                              24.h.ph,
                              widget.reservationType == 4
                                  ? _buildFinalExamTableWithScroll(reservationsToShow, localizedDays, l10n, tableKey: key)
                                  : _buildExamTableWithScroll(reservationsToShow, localizedDays, l10n, tableKey: key),
                            ],
                          ),
                        ),
                      );
                    }


                    if (displayedReservations.isEmpty) {
                      return SliverFillRemaining(
                        hasScrollBody: false,
                        child: EmptyStateWidget(
                          title: l10n.noSchedulesFound,
                          description: l10n.noSchedulesFound,
                          icon: Icons.calendar_today_outlined,
                        ),
                      );
                    }



                    if (_selectedLevelId != null) {
                      final filteredReservations =
                          displayedReservations.where((r) => r.levelId == _selectedLevelId).toList();
                      if (filteredReservations.isEmpty) {
                        return SliverFillRemaining(
                          hasScrollBody: false,
                          child: EmptyStateWidget(
                            title: l10n.noSchedulesFound,
                            description: l10n.noSchedulesFound,
                            icon: Icons.calendar_today_outlined,
                          ),
                        );
                      }
                      final key = _getOrTableKey(_selectedLevelId!);
                      return SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLevelHeader(
                                facultyState.levels.firstWhere((l) => l.id == _selectedLevelId).name, key, l10n, levelId: _selectedLevelId),
                            16.h.ph,
                            _buildScheduleTypeLegend(l10n),
                            24.h.ph,
                            _buildTimetableWithScroll(filteredReservations, localizedDays, l10n, tableKey: key),
                          ],
                        ),
                      );
                    }

                    return SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final level = facultyState.levels[index];
                          final levelReservations = displayedReservations.where((r) => r.levelId == level.id).toList();
                          final key = _getOrTableKey(level.id);
                          return Padding(
                            padding: EdgeInsets.only(bottom: 60.h),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLevelHeader(level.name, key, l10n, levelId: level.id),
                                16.h.ph,
                                _buildScheduleTypeLegend(l10n),
                                24.h.ph,
                                if (levelReservations.isEmpty)
                                  EmptyStateWidget(
                                    title: l10n.noSchedulesFound,
                                    icon: Icons.calendar_month_outlined,
                                  )
                                else
                                  _buildTimetableWithScroll(levelReservations, localizedDays, l10n, tableKey: key),
                              ],
                            ),
                          );
                        },
                        childCount: facultyState.levels.length,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

  Future<void> _handleRefresh() async {
    _initialLoad();
    // Small delay to ensure the UI shows the loading state briefly if it's very fast
    await Future.delayed(const Duration(milliseconds: 500));
  }

  Widget _buildTimetableWithScroll(List<LevelReservationModel> reservations, List<Map<String, dynamic>> days, AppLocalizations l10n, {GlobalKey? tableKey}) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width - 48),
        child: RepaintBoundary(
          key: tableKey,
          child: _buildTimetable(reservations, days, l10n),
        ),
      ),
    );
  }

  Widget _buildLevelHeader(String name, GlobalKey key, AppLocalizations l10n, {int? levelId}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: const Color(0xFF12527F).withOpacity(0.08),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: const Color(0xFF12527F).withOpacity(0.1)),
          ),
          child: Text(
            name,
            style: GoogleFonts.cairo(
              fontSize: 20.sp,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF12527F),
            ),
          ),
        ),
        Row(
          children: [
            if (levelId != null && levelId != 0 && !widget.isReadOnly) ...[
              ElevatedButton.icon(
                onPressed: () => _showDeleteAllConfirmDialog(levelId, name),
                icon: const Icon(Icons.delete_sweep_rounded, size: 20),
                label: Text(l10n.deleteAllBookings, style: GoogleFonts.cairo(fontWeight: FontWeight.w700)),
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
            if (levelId == 0 && (widget.reservationType == 3 || widget.reservationType == 4) && !widget.isReadOnly) ...[
              ElevatedButton.icon(
                onPressed: () => _showDeleteExamScheduleConfirmDialog(widget.reservationType!),
                icon: const Icon(Icons.delete_forever_rounded, size: 20),
                label: Text(
                  widget.reservationType == 3
                      ? (l10n.localeName == 'ar' ? 'حذف جدول الميدترم' : 'Delete Midterm')
                      : (l10n.localeName == 'ar' ? 'حذف جدول الفاينال' : 'Delete Final'),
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
              onPressed: () {
                final logoUrl = widget.facultyLogoUrl ?? 
                    context.read<LevelSchedulesCubit>().state.facultyImageUrl;
                PdfHelper.generateAndOpenPdf(
                  context: context,
                  tableKey: key,
                  fileName: 'Schedule_$name.pdf',
                  tableCaption: name.toLowerCase().contains('جدول')
                      ? name
                      : 'جدول المحاضرات الدراسي - $name',
                  facultyName: widget.facultyName,
                  facultyLogoUrl: logoUrl,
                );
              },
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
      ],
    );
  }

  Widget _buildScheduleTypeLegend(AppLocalizations l10n, {bool includeExams = false}) {
    final isAr = l10n.localeName == 'ar';
    final items = [
      MapEntry(_reservationTypeColor(1), isAr ? 'محاضرة' : 'Lecture'),
      MapEntry(_reservationTypeColor(0), isAr ? 'معمل' : 'Lab'),
      if (includeExams) MapEntry(_reservationTypeColor(3), l10n.midterm),
      if (includeExams) MapEntry(_reservationTypeColor(4), l10n.finalExam),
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

  Future<void> _showDeleteAllConfirmDialog(int levelId, String levelName) async {
    final l10n = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Text('تأكيد الحذف النهائي', style: GoogleFonts.cairo(fontWeight: FontWeight.w900, color: const Color(0xFFE11D48))),
        content: Text(
          'هل أنت متأكد من مسح جميع الحجوزات الخاصة بـ ($levelName)؟\nهذا الإجراء لا يمكن التراجع عنه.',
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
            child: Text('حذف الكل', style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final facultyId = widget.facultyId ?? GetStoragePrefs.read<int>(AppConstants.facultyId) ?? 0;
      await context.read<LevelSchedulesCubit>().deleteAllReservationsForLevel(levelId, facultyId);
      if (mounted) {
        AppSnackBar.success(context, 'تم مسح جميع حجوزات $levelName بنجاح');
      }
    }
  }

  Future<void> _showDeleteExamScheduleConfirmDialog(int type) async {
    final l10n = AppLocalizations.of(context)!;
    final isAr = l10n.localeName == 'ar';
    final typeName = type == 3
        ? (isAr ? 'امتحانات الميدترم' : 'Midterm Exams')
        : (isAr ? 'امتحانات الفاينال' : 'Final Exams');
        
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
              ? 'هل أنت متأكد من مسح جدول $typeName بالكامل؟\nهذا الإجراء لا يمكن التراجع عنه.'
              : 'Are you sure you want to delete the entire $typeName schedule?\nThis action cannot be undone.',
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
      final examType = type == 3 ? 0 : 1; // 3: Midterm (examType = 0), 4: Final (examType = 1)
      final facultyId = widget.facultyId ?? GetStoragePrefs.read<int>(AppConstants.facultyId);
      await context.read<LevelSchedulesCubit>().deleteExamSchedulesByType(examType, facultyId: facultyId);
      if (mounted) {
        AppSnackBar.success(
          context,
          isAr ? 'تم مسح جدول $typeName بنجاح' : '$typeName schedule deleted successfully',
        );
      }
    }
  }

  Future<void> _showDeleteAllFacultyConfirmDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Color(0xFFE11D48), size: 28),
            12.w.pw,
            Text('تحذير: حذف شامل', style: GoogleFonts.cairo(fontWeight: FontWeight.w900, color: const Color(0xFFE11D48))),
          ],
        ),
        content: Text(
          'أنت على وشك مسح جميع جداول الكلية بالكامل لكافة المستويات.\nهل تريد الاستمرار؟',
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
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
            ),
            child: Text('نعم، امسح الكل', style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final facultyId = widget.facultyId ?? GetStoragePrefs.read<int>(AppConstants.facultyId) ?? 0;
      await context.read<LevelSchedulesCubit>().deleteAllFacultyReservations(facultyId);
      if (mounted) {
        AppSnackBar.success(context, 'تم مسح جميع جداول الكلية بنجاح');
      }
    }
  }

  Widget _buildFilters(AppLocalizations l10n) {
    return BlocBuilder<FacultyManagementCubit, FacultyManagementState>(
      builder: (context, facultyState) {
        return Container(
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
              Row(
                children: [
                  Icon(Icons.filter_list_rounded, size: 18.sp, color: const Color(0xFF64748B)),
                  10.w.pw,
                  Text(
                    l10n.selectLevel,
                    style: GoogleFonts.cairo(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.sp,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
              16.h.ph,
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    _buildFilterChip(
                      label: l10n.all,
                      isSelected: _selectedLevelId == null,
                      onSelected: (_) {
                        setState(() => _selectedLevelId = null);
                        final facultyId = widget.facultyId ?? GetStoragePrefs.read<int>(AppConstants.facultyId) ?? 0;
                        context.read<LevelSchedulesCubit>().fetchFacultySchedules(facultyId);
                      },
                    ),
                    ...facultyState.levels.map((level) {
                      final isSelected = _selectedLevelId == level.id;
                      return Padding(
                        padding: EdgeInsets.only(right: 12.w),
                        child: _buildFilterChip(
                          label: level.name,
                          isSelected: isSelected,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _selectedLevelId = level.id);
                              context.read<LevelSchedulesCubit>().fetchLevelSchedules(level.id);
                            } else {
                              setState(() => _selectedLevelId = null);
                              final facultyId = widget.facultyId ?? GetStoragePrefs.read<int>(AppConstants.facultyId) ?? 0;
                              context.read<LevelSchedulesCubit>().fetchFacultySchedules(facultyId);
                            }
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required ValueChanged<bool> onSelected,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: onSelected,
      selectedColor: const Color(0xFF12527F),
      backgroundColor: const Color(0xFFF1F5F9),
      labelStyle: GoogleFonts.cairo(
        color: isSelected ? Colors.white : const Color(0xFF475569),
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
        fontSize: 13.sp,
      ),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(
          color: isSelected ? const Color(0xFF12527F) : Colors.transparent,
        ),
      ),
      elevation: isSelected ? 4 : 0,
      pressElevation: 0,
    );
  }

  Widget _buildTimetable(List<LevelReservationModel> reservations, List<Map<String, dynamic>> days, AppLocalizations l10n) {

    final groupsList = reservations
        .expand((r) => r.groupNames)
        .map((name) => name.trim())
        .toSet()
        .toList()
        ..sort();
    if (groupsList.isEmpty) groupsList.add('General');

    final List<Map<String, dynamic>> rowDefinitions = [];
    for (final day in days) {
      for (final group in groupsList) {
        rowDefinitions.add({
          'day': day,
          'group': group,
        });
      }
    }

    const double dayColWidth = _dayColWidth;
    const double groupColWidth = _groupColWidth;
    const double hierarchyWidth = _hierarchyWidth;
    const double slotWidth = _slotWidth;
    const double headerHeight = _headerHeight;
    const double rowHeight = _rowHeight;

    const double totalWidth = hierarchyWidth + (slotWidth * 8);
    final double totalHeight = headerHeight + (rowDefinitions.length * rowHeight);

    final textDir = Directionality.of(context);

    return Container(
      width: totalWidth,
      height: totalHeight,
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
          _buildGridLines(rowDefinitions.length, hierarchyWidth, slotWidth, headerHeight, rowHeight, totalWidth, totalHeight, textDir),
          _buildTableHeaders(days, groupsList, rowDefinitions, dayColWidth, groupColWidth, slotWidth, headerHeight, rowHeight, l10n, textDir),
          _buildDaySeparators(rowDefinitions, headerHeight, rowHeight, textDir),
          ..._buildGroupedReservations(reservations, rowDefinitions, hierarchyWidth, slotWidth, headerHeight, rowHeight, textDir),
        ],
      ),
    );
  }

  Widget _buildGridLines(int rowCount, double hierarchyWidth, double slotWidth, double headerHeight, double rowHeight, double totalW, double totalH, TextDirection textDir) {
    return Stack(
      children: [
        ...List.generate(rowCount + 1, (i) => Positioned.directional(
          textDirection: textDir,
          top: headerHeight + (i * rowHeight),
          start: 0,
          end: 0,
          child: Container(height: 1, color: const Color(0xFFF1F5F9)),
        )),
        ...List.generate(9, (i) => Positioned.directional(
          textDirection: textDir,
          start: hierarchyWidth + (i * slotWidth),
          top: 0,
          bottom: 0,
          child: Container(width: 1, color: const Color(0xFFF1F5F9)),
        )),
      ],
    );
  }

  Widget _buildDaySeparators(List<Map<String, dynamic>> rowDefinitions, double headerHeight, double rowHeight, TextDirection textDir) {
    final List<Widget> separators = [];
    for (int i = 1; i < rowDefinitions.length; i++) {
      if (rowDefinitions[i]['day']['id'] != rowDefinitions[i-1]['day']['id']) {
        separators.add(Positioned.directional(
          textDirection: textDir,
          top: headerHeight + (i * rowHeight) - 1.5,
          start: 0,
          end: 0,
          child: Container(
            height: 3,
            color: const Color(0xFF12527F).withOpacity(0.4),
          ),
        ));
      }
    }
    return Stack(clipBehavior: Clip.none, children: separators);
  }

  Widget _buildTableHeaders(List<Map<String, dynamic>> days, List<String> groupsList, List<Map<String, dynamic>> rows, double dayW, double groupW, double slotW, double headH, double rowH, AppLocalizations l10n, TextDirection textDir) {
    return Stack(
      children: [
        Positioned.directional(
          textDirection: textDir,
          top: 0,
          start: hierarchyWidth,
          child: Row(
            children: _fixedTimeSlots.map((s) => Column(
              children: [
                _buildHeaderCell(s['time'], slotW, 24, color: const Color(0xFF0F172A), textColor: Colors.white.withOpacity(0.7), forceLtr: true),
                _buildHeaderCell(s['label'], slotW, 18, color: const Color(0xFF1E293B), textColor: Colors.white),
              ],
            )).toList(),
          ),
        ),
        Positioned.directional(
          textDirection: textDir,
          top: 0,
          start: 0,
          child: Row(
            children: [
              _buildHeaderCell(l10n.day, dayW, 42, color: const Color(0xFF0F172A), textColor: Colors.white),
              _buildHeaderCell(l10n.group, groupW, 42, color: const Color(0xFF0F172A), textColor: Colors.white),
            ],
          ),
        ),
        ...List.generate(rows.length, (index) {
          final row = rows[index];
          final day = row['day'] as Map<String, dynamic>;
          final group = row['group'] as String;

          final bool isFirstDay = rows.indexWhere((r) => r['day']['id'] == day['id']) == index;
          final bool isFirstGroup = rows.indexWhere((r) => r['day']['id'] == day['id'] && r['group'] == group) == index;

          final int daySpan = rows.where((r) => r['day']['id'] == day['id']).length;
          final int groupSpan = rows.where((r) => r['day']['id'] == day['id'] && r['group'] == group).length;

          return Positioned.directional(
            textDirection: textDir,
            top: headH + (index * rowH),
            start: 0,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isFirstDay) _buildVerticalHeader(day['name'], dayW, rowH * daySpan, isDay: true),
                if (!isFirstDay) SizedBox(width: dayW),
                if (isFirstGroup) _buildVerticalHeader(group, groupW, rowH * groupSpan, color: _getGroupColor(group)),
                if (!isFirstGroup) SizedBox(width: groupW),
              ],
            ),
          );
        }),
      ],
    );
  }

  double get hierarchyWidth => _hierarchyWidth;

  Widget _buildHeaderCell(String label, double width, double height, {Color color = Colors.white, Color textColor = Colors.black, bool forceLtr = false}) {
    Widget textWidget = FittedBox(
      fit: BoxFit.scaleDown,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        child: Text(
          label,
          style: GoogleFonts.cairo(
            fontWeight: FontWeight.w800,
            fontSize: 11.sp,
            color: textColor,
          ),
        ),
      ),
    );
    if (forceLtr) {
      textWidget = Directionality(textDirection: TextDirection.ltr, child: textWidget);
    }
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: Colors.white.withOpacity(0.05), width: 0.5),
      ),
      alignment: Alignment.center,
      child: textWidget,
    );
  }

  Widget _buildVerticalHeader(String label, double width, double height, {bool isDay = false, Color color = Colors.white}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1),
      ),
      alignment: Alignment.center,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              fontWeight: isDay ? FontWeight.w900 : FontWeight.w700,
              fontSize: 11.sp,
              color: isDay ? const Color(0xFF1E293B) : const Color(0xFF475569),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildGroupedReservations(List<LevelReservationModel> reservations, List<Map<String, dynamic>> rowDefinitions, double hWidth, double slotW, double headH, double rowH, TextDirection textDir) {
    // Deduplicate by id (non-nullable int)
    final Map<int, LevelReservationModel> uniqueRes = {};
    for (final r in reservations) {
      uniqueRes[r.id] = r;
    }

    return uniqueRes.values.map((res) {
      int startIdx = 0;
      if (res.timeSlots.isNotEmpty) {
        final sortedSlots = res.timeSlots.toList()..sort((a, b) => a.id.compareTo(b.id));
        String rawSt = sortedSlots.first.startTime.trim();
        if (rawSt.length >= 5) rawSt = rawSt.substring(0, 5); // e.g. "02:15"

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

      final double x = hWidth + (startIdx * slotW);
      final double width = slotCount * slotW;

      final List<int> matchingRowIndices = [];
      for (int i = 0; i < rowDefinitions.length; i++) {
        final row = rowDefinitions[i];
        final String rowGroup = (row['group'] as String).trim().toLowerCase();
        
        if (row['day']['id'] == res.dayId &&
            res.groupNames.any((d) => d.trim().toLowerCase() == rowGroup)) {
          matchingRowIndices.add(i);
        }
      }

      if (matchingRowIndices.isEmpty) return const SizedBox.shrink();

      final List<List<int>> blocks = _groupIndicesIntoBlocks(matchingRowIndices);

      return Stack(
        children: blocks.map((block) {
          final int topIdx = block.first;
          final int count = block.length;
          final double y = headH + (topIdx * rowH);
          final double height = count * rowH;

          return Positioned.directional(
            textDirection: textDir,
            top: y,
            start: x,
            width: width,
            height: height,
            child: _buildReservationCard(res),
          );
        }).toList(),
      );
    }).toList();
  }

  List<List<int>> _groupIndicesIntoBlocks(List<int> indices) {
    if (indices.isEmpty) return [];
    indices.sort();
    final List<List<int>> blocks = [];
    List<int> currentBlock = [indices[0]];

    for (int i = 1; i < indices.length; i++) {
      if (indices[i] == indices[i - 1] + 1) {
        currentBlock.add(indices[i]);
      } else {
        blocks.add(currentBlock);
        currentBlock = [indices[i]];
      }
    }
    blocks.add(currentBlock);
    return blocks;
  }

  Widget _buildReservationCard(LevelReservationModel r) {
    final primaryColor = _reservationTypeColor(r.reservationType);
    final bgColor = _reservationTypeBackground(r.reservationType);
    final l10n = AppLocalizations.of(context)!;

    return LayoutBuilder(
      builder: (context, constraints) {
        final contentWidth = (constraints.maxWidth - 24.r).clamp(0.0, double.infinity).toDouble();

        return Container(
          margin: EdgeInsets.all(2.r),
          padding: EdgeInsets.symmetric(horizontal: 5.r, vertical: 3.r),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: primaryColor.withOpacity(0.35), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withOpacity(0.07),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.directional(
                textDirection: Directionality.of(context),
                top: 0,
                end: 0,
                child: Container(
                  width: 4.r,
                  height: 18.r,
                  decoration: BoxDecoration(
                    color: primaryColor,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              Positioned.fill(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.center,
                    child: SizedBox(
                      width: contentWidth,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 6.r, vertical: 2.r),
                            decoration: BoxDecoration(
                              color: primaryColor.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Text(
                              _getReservationTypeLabel(r.reservationType, l10n),
                              style: GoogleFonts.cairo(
                                fontSize: 8.sp,
                                fontWeight: FontWeight.w800,
                                color: primaryColor,
                                height: 1.1,
                              ),
                            ),
                          ),
                          1.h.ph,
                          Text(
                            r.subjectName,
                            style: GoogleFonts.cairo(
                              fontSize: 9.5.sp,
                              fontWeight: FontWeight.w900,
                              color: const Color(0xFF1E293B),
                              height: 1.1,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          0.5.h.ph,
                          Text(
                            r.instName,
                            style: GoogleFonts.cairo(
                              fontSize: 7.5.sp,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF64748B),
                              height: 1.1,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Divider(height: 2.h, thickness: 0.5, color: primaryColor.withOpacity(0.14)),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.location_on_rounded, size: 9.sp, color: primaryColor),
                              3.w.pw,
                              Flexible(
                                child: Text(
                                  r.hallName,
                                  style: GoogleFonts.poppins(
                                    fontSize: 9.sp,
                                    fontWeight: FontWeight.w800,
                                    color: primaryColor,
                                    height: 1.1,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          if (r.registeredStudentsCount != null && r.registeredStudentsCount! > 0) ...[
                            3.h.ph,
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 6.r, vertical: 1.r),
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
                                    '${r.registeredStudentsCount}',
                                    style: GoogleFonts.poppins(
                                      fontSize: 8.sp,
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFF0369A1),
                                      height: 1.1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          if (r.groupNames.isNotEmpty) ...[
                            3.h.ph,
                            Text(
                              r.groupNames.toSet().join(' / '),
                              style: GoogleFonts.poppins(
                                fontSize: 8.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF94A3B8),
                                height: 1.1,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getGroupColor(String group) {
    final int hash = group.hashCode;
    final List<Color> colors = [
      const Color(0xFFE0F2FE),
      const Color(0xFFFEF9C3),
      const Color(0xFFBBF7D0),
      const Color(0xFFFFEDD5),
      const Color(0xFFF3E8FF),
      const Color(0xFFFCE7F3),
    ];
    return colors[hash.abs() % colors.length];
  }

  Color _getLevelColor(int? levelId) {
    if (levelId == null) return Colors.white;
    final List<Color> colors = [
      const Color(0xFFDCFCE7), // Mint Green
      const Color(0xFFE0F2FE), // Sky Blue
      const Color(0xFFFEF9C3), // Soft Yellow
      const Color(0xFFFFEDD5), // Soft Orange
      const Color(0xFFF3E8FF), // Soft Purple
      const Color(0xFFFCE7F3), // Soft Pink
      const Color(0xFFE2E8F0), // Slate Gray
    ];
    return colors[levelId % colors.length];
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
        return const Color(0xFFF0FDFA); // Lab
      case 1:
        return const Color(0xFFEFF6FF); // Lecture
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

  Widget _buildExamTableWithScroll(List<LevelReservationModel> reservations, List<Map<String, dynamic>> days, AppLocalizations l10n, {GlobalKey? tableKey}) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width - 48),
        child: RepaintBoundary(
          key: tableKey,
          child: _buildExamTable(reservations, days, l10n),
        ),
      ),
    );
  }

  Widget _buildExamTable(List<LevelReservationModel> reservations, List<Map<String, dynamic>> days, AppLocalizations l10n) {
    // Get Unique Dates for Columns (Sorted chronological)
    final List<String> sortedDates = reservations
        .map((r) => r.customDate ?? r.dayName)
        .toSet()
        .toList()
        ..sort((a, b) {
           try {
             final aDate = a.split(' ').last;
             final bDate = b.split(' ').last;
             final aParts = aDate.split('/');
             final bParts = bDate.split('/');
             if (aParts.length == 3 && bParts.length == 3) {
                final aVal = int.parse(aParts[2]) * 10000 + int.parse(aParts[1]) * 100 + int.parse(aParts[0]);
                final bVal = int.parse(bParts[2]) * 10000 + int.parse(bParts[1]) * 100 + int.parse(bParts[0]);
                return aVal.compareTo(bVal);
             }
             return a.compareTo(b);
           } catch (e) {
             return a.compareTo(b);
           }
        });

    // Get Unique (Time Slot + Level) for Rows
    final List<Map<String, dynamic>> rowDefinitions = [];
    final Set<String> uniqueRows = {};

    for (final res in reservations) {
      final startTime = res.customStartTime ?? '09:00 ص';
      final endTime = res.customEndTime ?? '11:00 ص';
      final timeRange = '$startTime - $endTime';
      
      if (!uniqueRows.contains(timeRange)) {
        uniqueRows.add(timeRange);
        rowDefinitions.add({
          'timeRange': timeRange,
          'sortValue': _timeToComparableInt(startTime),
        });
      }
    }
    
    rowDefinitions.sort((a, b) => (a['sortValue'] as int).compareTo(b['sortValue'] as int));

    const double sideHeaderWidth = 115.0;
    const double dateColWidth = 160.0;
    const double headerHeight = 65.0;
    const double rowHeight = 125.0;

    final double totalWidth = sideHeaderWidth + (dateColWidth * sortedDates.length);

    return Container(
      width: totalWidth + 5.0,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Row(
            children: [
              _buildFinalCornerHeader(sideHeaderWidth, headerHeight),
              ...sortedDates.map((date) => Container(
                width: dateColWidth,
                height: headerHeight,
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  border: Border.all(color: Colors.white.withOpacity(0.12), width: 0.8),
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _getDayName(date),
                      style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 13.sp, color: Colors.white),
                    ),
                    Text(
                      _getDatePart(date),
                      style: GoogleFonts.cairo(fontWeight: FontWeight.w700, fontSize: 11.sp, color: Colors.white.withOpacity(0.7)),
                    ),
                  ],
                ),
              )),
            ],
          ),
          ...rowDefinitions.asMap().entries.map((entry) {
            final rowIndex = entry.key;
            final row = entry.value;

            return Row(
              children: [
                Container(
                  width: sideHeaderWidth,
                  height: rowHeight,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    border: Border.all(color: const Color(0xFFE2E8F0), width: 0.8),
                  ),
                  child: Center(
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Text(
                        row['timeRange'],
                        style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 11.sp, color: Colors.white),
                      ),
                    ),
                  ),
                ),
                ...sortedDates.map((date) {
                  final resList = reservations.where((r) =>
                    (r.customDate ?? r.dayName) == date &&
                    '${r.customStartTime ?? "09:00 ص"} - ${r.customEndTime ?? "11:00 ص"}' == row['timeRange']
                  ).toList();

                  return Container(
                    width: dateColWidth,
                    height: rowHeight,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFFE2E8F0), width: 0.8),
                    ),
                    alignment: Alignment.center,
                    child: resList.isEmpty ? null : _buildExamCardContent(resList),
                  );
                }),
              ],
            );
          }),
        ],
      ),
    );
  }

  int _timeToComparableInt(String timeStr) {
    try {
      // Handle format like "9:00 ص" or "09:00 ص"
      final parts = timeStr.trim().split(' ');
      if (parts.length < 2) return 0;
      
      final timeParts = parts[0].split(':');
      int h = int.parse(timeParts[0]);
      final int m = int.parse(timeParts[1]);
      
      final bool isPm = parts[1] == 'م';
      if (isPm && h < 12) h += 12;
      if (!isPm && h == 12) h = 0;
      
      // Logical day shift: times between 12:00 AM and 5:59 AM 
      // are sorted as if they occur after 11:59 PM (end of day).
      if (h < 6) h += 24;
      
      return h * 100 + m;
    } catch (e) {
      return 0;
    }
  }

  // Helper to extract Day name from customDate or dayKey
  String _getDayName(String key) {
    if (key.contains(' ')) {
      // If it's "Saturday 28/3/2026", return "Saturday"
      return key.split(' ').first;
    }
    // If it's just "Saturday", return it
    return key;
  }

  // Helper to extract Date from customDate or dayKey
  String _getDatePart(String key) {
    if (key.contains(' ')) {
      return key.split(' ').last;
    }
    // Try to find if it matches our dummy data format "28/3/2026"
    if (key.contains('/')) return key;
    return '';
  }



  Widget _buildExamCardContent(List<LevelReservationModel> reservations) {
    if (reservations.isEmpty) return const SizedBox.shrink();
    
    return Padding(
      padding: EdgeInsets.all(3.r),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: reservations.map((res) {
          final isLast = reservations.last == res;
          return Container(
            margin: EdgeInsets.only(bottom: isLast ? 0 : 2.h),
            padding: EdgeInsets.all(4.r),
            width: double.infinity,
            decoration: BoxDecoration(
              color: _getLevelColor(res.levelId),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: Colors.black12),
            ),
            child: Column(
              children: [
                Text(
                  res.levelName,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 10.sp, color: Colors.black),
                ),
                1.h.ph,
                Text(
                  res.subjectName,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 9.sp, color: Colors.black),
                ),
                1.h.ph,
                Text(
                  '(${res.registeredStudentsCount}) ${res.hallName}',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 8.5.sp, color: const Color(0xFF475569)),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }


  Widget _buildTableCell(
    String text, 
    double width, {
    bool isBold = false, 
    Color color = const Color(0xFF1E293B),
    bool isLtr = false,
    bool center = false,
    IconData? icon,
    Color? iconColor,
    bool badge = false,
    Color? badgeColor,
    Color? badgeTextColor,
  }) {
    // This is no longer used by _buildExamTable but kept for other potential usages
    return SizedBox(
      width: width,
      child: Text(text),
    );
  }


  Widget _buildFinalExamTableWithScroll(List<LevelReservationModel> reservations, List<Map<String, dynamic>> days, AppLocalizations l10n, {GlobalKey? tableKey}) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width - 48),
        child: RepaintBoundary(
          key: tableKey,
          child: _buildFinalExamTable(reservations, days, l10n),
        ),
      ),
    );
  }

  Widget _buildFinalExamTable(List<LevelReservationModel> reservations, List<Map<String, dynamic>> days, AppLocalizations l10n) {
    // Get Unique Dates for Columns (Sorted chronological)
    final List<String> sortedDates = reservations
        .map((r) => r.customDate ?? r.dayName)
        .toSet()
        .toList()
        ..sort((a, b) {
           // Simple sort for dummy data dates "السبت 28/3/2026"
           try {
             final aDate = a.split(' ').last;
             final bDate = b.split(' ').last;
             // Sort by date part (assuming DD/MM/YYYY)
             final aParts = aDate.split('/');
             final bParts = bDate.split('/');
             if (aParts.length == 3 && bParts.length == 3) {
                final aVal = int.parse(aParts[2]) * 10000 + int.parse(aParts[1]) * 100 + int.parse(aParts[0]);
                final bVal = int.parse(bParts[2]) * 10000 + int.parse(bParts[1]) * 100 + int.parse(bParts[0]);
                return aVal.compareTo(bVal);
             }
             return a.compareTo(b);
           } catch (e) {
             return a.compareTo(b);
           }
        });

    // Get Unique (Time Slot + Level) for Rows
    final List<Map<String, dynamic>> rowDefinitions = [];
    final Set<String> uniqueRows = {};

    for (final res in reservations) {
      final startTime = res.customStartTime ?? '09:00 ص';
      final endTime = res.customEndTime ?? '11:00 ص';
      final timeRange = '$startTime - $endTime';

      if (!uniqueRows.contains(timeRange)) {
        uniqueRows.add(timeRange);
        rowDefinitions.add({
          'timeRange': timeRange,
          'sortValue': _timeToComparableInt(startTime),
        });
      }
    }
    
    rowDefinitions.sort((a, b) => (a['sortValue'] as int).compareTo(b['sortValue'] as int));

    const double sideHeaderWidth = 115.0;
    const double dateColWidth = 160.0;
    const double headerHeight = 65.0;
    const double rowHeight = 125.0;

    final double totalWidth = sideHeaderWidth + (dateColWidth * sortedDates.length);

    return Container(
      width: totalWidth + 5.0,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // ================== HEADER ROW (RTL: Corner Header on Right) ==================
          Row(
            children: [
              // Corner Header
              _buildFinalCornerHeader(sideHeaderWidth, headerHeight),
              
              // Dates
              ...sortedDates.map((date) => Container(
                width: dateColWidth,
                height: headerHeight,
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  border: Border.all(color: Colors.white.withOpacity(0.12), width: 0.8),
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _getDayName(date),
                      style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 13.sp, color: Colors.white),
                    ),
                    Text(
                      _getDatePart(date),
                      style: GoogleFonts.cairo(fontWeight: FontWeight.w700, fontSize: 11.sp, color: Colors.white.withOpacity(0.7)),
                    ),
                  ],
                ),
              )),
            ],
          ),
          // ================== DATA ROWS ==================
          ...rowDefinitions.asMap().entries.map((entry) {
            final rowIndex = entry.key;
            final row = entry.value;

            return Row(
              children: [
                // Side Header (Time Only)
                Container(
                  width: sideHeaderWidth,
                  height: rowHeight,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    border: Border.all(color: const Color(0xFFE2E8F0), width: 0.8),
                  ),
                  child: Center(
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(10.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        row['timeRange'],
                        style: GoogleFonts.cairo(
                          fontWeight: FontWeight.w900, 
                          fontSize: 11.sp, 
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),

                // Data Cells
                ...sortedDates.map((date) {
                  final resList = reservations.where((r) =>
                    (r.customDate ?? r.dayName) == date &&
                    '${r.customStartTime ?? "09:00 ص"} - ${r.customEndTime ?? "11:00 ص"}' == row['timeRange']
                  ).toList();

                  return Container(
                    width: dateColWidth,
                    height: rowHeight,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFFE2E8F0), width: 0.8),
                    ),
                    alignment: Alignment.center,
                    child: resList.isEmpty ? null : _buildExamCardContent(resList),
                  );
                }),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFinalCornerHeader(double w, double h) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        border: Border.all(color: Colors.white.withOpacity(0.12), width: 0.8),
      ),
      alignment: Alignment.center,
      child: Text(
        AppLocalizations.of(context)!.examTiming,
        style: GoogleFonts.cairo(
          fontWeight: FontWeight.w900, 
          fontSize: 14.sp, 
          color: Colors.white,
        ),
      ),
    );
  }


  Widget _buildExamVerticalHeader(String label, double w, double h) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE2E8F0), width: 0.8),
      ),
      alignment: Alignment.center,
      child: RotatedBox(
        quarterTurns: 0,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 14.sp),
        ),
      ),
    );
  }
}

class DiagonalLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 1.5;
    // Top-Right to Bottom-Left
    canvas.drawLine(Offset(size.width, 0), Offset(0, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
