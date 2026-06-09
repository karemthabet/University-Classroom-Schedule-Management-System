import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/core/utils/constants/app_constants.dart';
import 'package:whatsapp/features/create_schedule/data/reservation_service.dart';
import 'package:whatsapp/features/hall_details/data/models/hall_info.dart';
import 'package:whatsapp/features/request_hall/data/models/time_slot_model.dart';
import 'package:whatsapp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:whatsapp/core/helper/pdf_helper.dart';

class HallScheduleBody extends StatefulWidget {
  const HallScheduleBody({super.key, required this.hallInfo, this.isExamMode});

  final HallInfo hallInfo;
  final bool? isExamMode;

  @override
  State<HallScheduleBody> createState() => _HallScheduleBodyState();
}

class _HallScheduleBodyState extends State<HallScheduleBody> {
  late final ReservationService _reservationService;
  final GlobalKey _tableKey = GlobalKey();

  List<ReservationModel> _reservations = [];
  List<ExamScheduleModel> _examSchedules = [];
  List<TimeSlotModel> _allSlots = [];
  bool _isLoading = true;
  late bool _isExamMode;

  String? get _extractedFacultyLogoUrl {
    for (final r in _reservations) {
      if (r.imageUrl != null && r.imageUrl!.isNotEmpty) {
        return r.imageUrl;
      }
    }
    return null;
  }

  List<String> get _days => [
    AppLocalizations.of(context)!.saturday,
    AppLocalizations.of(context)!.sunday,
    AppLocalizations.of(context)!.monday,
    AppLocalizations.of(context)!.tuesday,
    AppLocalizations.of(context)!.wednesday,
    AppLocalizations.of(context)!.thursday,
  ];

  // Will be fetched from API
  // Removed hardcoded _timeSlots

  @override
  void initState() {
    super.initState();
    _isExamMode = widget.isExamMode ?? (GetStoragePrefs.read<String>(AppConstants.facultyMode) == AppConstants.examMode);
    _reservationService = ReservationService(getIt<ApiService>());
    _loadData();
  }

  Future<void> _loadData() async {
    if (_isExamMode) {
      await _loadExamSchedules();
    } else {
      await _loadReservations();
    }
  }

  Future<void> _loadReservations() async {
    setState(() => _isLoading = true);

    try {
      final results = await Future.wait([
        _reservationService.getReservationsByHallId(widget.hallInfo.id),
        _reservationService.getAllSlots(),
      ]);

      if (mounted) {
        setState(() {
          _reservations = results[0] as List<ReservationModel>;
          _allSlots = results[1] as List<TimeSlotModel>;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        AppSnackBar.error(
          context,
          AppLocalizations.of(context)!.failedToLoadHallSchedule,
        );
      }
    }
  }

  Future<void> _loadExamSchedules() async {
    setState(() => _isLoading = true);

    try {
      final results = await _reservationService.getExamScheduleByHallId(widget.hallInfo.id);

      if (mounted) {
        setState(() {
          _examSchedules = results;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        AppSnackBar.error(
          context,
          AppLocalizations.of(context)!.failedToLoadHallSchedule,
        );
      }
    }
  }

  Map<int, Map<int, ReservationModel?>> _organizeReservations() {
    final Map<int, Map<int, ReservationModel?>> organized = {};

    // Initialize day IDs (1 to 6 for Saturday to Thursday) and time slots
    for (int i = 1; i <= 6; i++) {
      organized[i] = {};
      for (final slot in _allSlots) {
        organized[i]![slot.id] = null;
      }
    }

    // Fill in reservations
    for (final reservation in _reservations) {
      final dayId = reservation.dayId;
      if (organized.containsKey(dayId)) {
        for (final slot in reservation.timeSlots) {
          if (organized[dayId]!.containsKey(slot.id)) {
            organized[dayId]![slot.id] = reservation;
          }
        }
      }
    }

    return organized;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(
                    color: Color(0xFF12527F),
                  ),
                  24.h.ph,
                  Text(
                    AppLocalizations.of(context)!.loadingSchedule,
                    style: GoogleFonts.cairo(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            )
          : CustomScrollView(
              slivers: [
                // ==================== PREMIUM HEADER ====================
                SliverToBoxAdapter(
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(40.w, 60.h, 40.w, 40.h),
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
                      children: [
                        Positioned(
                          top: -50,
                          right: -50,
                          child: Container(
                            width: 200,
                            height: 200,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.05),
                            ),
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                InkWell(
                                  onTap: () => Navigator.pop(context),
                                  child: Container(
                                    padding: EdgeInsets.all(10.r),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12.r),
                                      border: Border.all(color: Colors.white24),
                                    ),
                                    child: Icon(
                                      Icons.arrow_back_ios_new_rounded,
                                      color: Colors.white,
                                      size: 20.sp,
                                    ),
                                  ),
                                ),
                                24.w.pw,
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _isExamMode 
                                          ? AppLocalizations.of(context)!.examSchedule 
                                          : AppLocalizations.of(context)!.weeklySchedule,
                                      style: GoogleFonts.cairo(
                                        fontSize: 32.sp,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                        height: 1.2,
                                      ),
                                    ),
                                    Text(
                                      '${AppLocalizations.of(context)!.hall} ${widget.hallInfo.hallNumber} • ${widget.hallInfo.faculty}',
                                      style: GoogleFonts.cairo(
                                        fontSize: 16.sp,
                                        color: Colors.white70,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    final caption = _isExamMode 
                                        ? 'جدول امتحانات قاعة ${widget.hallInfo.hallNumber}' 
                                        : 'جدول محاضرات قاعة ${widget.hallInfo.hallNumber}';
                                    PdfHelper.generateAndOpenPdf(
                                      context: context,
                                      tableKey: _tableKey,
                                      fileName: 'Schedule_Hall_${widget.hallInfo.hallNumber}.pdf',
                                      tableCaption: caption,
                                      facultyName: widget.hallInfo.faculty,
                                      facultyLogoUrl: _extractedFacultyLogoUrl,
                                    );
                                  },
                                  icon: Icon(Icons.picture_as_pdf_rounded, size: 18.sp, color: Colors.white),
                                  label: Text(
                                    AppLocalizations.of(context)!.downloadPdf,
                                    style: GoogleFonts.cairo(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.sp,
                                      color: Colors.white,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFE11D48),
                                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                                    elevation: 0,
                                  ),
                                ),
                                12.w.pw,
                                IconButton(
                                  onPressed: _loadData,
                                  icon: Icon(Icons.refresh_rounded, color: Colors.white, size: 28.sp),
                                  style: IconButton.styleFrom(
                                    backgroundColor: Colors.white.withOpacity(0.1),
                                    padding: EdgeInsets.all(12.r),
                                  ),
                                ),
                              ],
                            ),
                            24.h.ph,
                            Container(
                              padding: EdgeInsets.all(4.r),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(14.r),
                                border: Border.all(color: Colors.white.withOpacity(0.1)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _buildModeTab(
                                    label: AppLocalizations.of(context)!.studySchedule,
                                    icon: Icons.school_rounded,
                                    isExam: false,
                                  ),
                                  8.w.pw,
                                  _buildModeTab(
                                    label: AppLocalizations.of(context)!.examSchedule,
                                    icon: Icons.assignment_rounded,
                                    isExam: true,
                                  ),
                                ],
                              ),
                            ),
                            24.h.ph,
                            // Hall Details Row
                            Row(
                              children: [
                                _buildInfoChip(
                                  icon: Icons.meeting_room_rounded,
                                  label: AppLocalizations.of(context)!.type,
                                  value: widget.hallInfo.type,
                                  color: Colors.white,
                                ),
                                20.w.pw,
                                _buildInfoChip(
                                  icon: Icons.event_note_rounded,
                                  label: AppLocalizations.of(context)!.reservations,
                                  value: _isExamMode ? '${_examSchedules.length}' : '${_reservations.length}',
                                  color: Colors.white,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // ==================== SCHEDULE CONTENT ====================
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(32.r),
                    child: RepaintBoundary(
                      key: _tableKey,
                      child: Container(
                        color: const Color(0xFFF8FAFC),
                        child: _isExamMode ? _buildExamScheduleList() : _buildScheduleTable(),
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(child: 40.h.ph),
              ],
            ),
    );
  }

  Widget _buildModeTab({
    required String label,
    required IconData icon,
    required bool isExam,
  }) {
    final isSelected = _isExamMode == isExam;
    return GestureDetector(
      onTap: () {
        if (_isExamMode != isExam) {
          setState(() {
            _isExamMode = isExam;
          });
          _loadData();
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10.r),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? const Color(0xFF12527F) : Colors.white70,
              size: 16.sp,
            ),
            8.w.pw,
            Text(
              label,
              style: GoogleFonts.cairo(
                color: isSelected ? const Color(0xFF12527F) : Colors.white70,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                fontSize: 13.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String label,
    required String value,
    Color color = Colors.white,
  }) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: Colors.white12),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8.r),
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(icon, color: Colors.white, size: 20.sp),
            ),
            16.w.pw,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.cairo(
                      fontSize: 12.sp,
                      color: Colors.white60,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    value,
                    style: GoogleFonts.cairo(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleTable() {
    final organizedData = _organizeReservations();

    return LayoutBuilder(
      builder: (context, constraints) {
        final double availableWidth = constraints.maxWidth;
        final double minDayWidth = 80.w;
        final double minSlotWidth = 110.w;
        final double totalMinWidth = minDayWidth + (minSlotWidth * _allSlots.length);
        final bool canFit = availableWidth >= totalMinWidth;

        // تصغير عرض الجدول لتقليل حجمه العام
        double dayWidth = canFit ? availableWidth / (_allSlots.length + 1) : minDayWidth;
        double slotWidth = canFit ? availableWidth / (_allSlots.length + 1) : minSlotWidth;

        // إذا كانت الشاشة كبيرة جدًا، نخلي الجدول مايزيدش بشكل مبالغ فيه
        dayWidth = dayWidth.clamp(75.w, 95.w);
        slotWidth = slotWidth.clamp(90.w, 120.w);


        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLegend(),
            24.h.ph,
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24.r),
                child: Column(
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        children: [
                          _buildTableHeader(dayWidth, slotWidth),
                          ..._days.asMap().entries.map((entry) {
                            final dayId = entry.key + 1;
                            return _buildTableRow(
                              entry.value,
                              organizedData[dayId] ?? {},
                              dayWidth,
                              slotWidth,
                              isEven: entry.key % 2 == 0,
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLegend() {
    final types = List.generate(7, (index) => index);

    return Wrap(
      spacing: 14.w,
      runSpacing: 10.h,
      children: types
          .map((type) => _legendItem(
                _reservationTypeColor(type),
                _reservationTypeLabel(type),
              ))
          .toList(),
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
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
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

  Widget _buildTableHeader(double dayWidth, double slotWidth) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFF8FAFC), Color(0xFFF1F5F9)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Row(
        children: [
          _buildHeaderCell(AppLocalizations.of(context)!.day, dayWidth),
          ..._allSlots.map((slot) => _buildHeaderCell(slot.displayTime, slotWidth)),
        ],
      ),
    );
  }

  Widget _buildHeaderCell(String text, double width) {
    return Container(
      width: width,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
      alignment: Alignment.center,
      child: Text(
        text,
        style: GoogleFonts.cairo(
          fontSize: 14.sp,
          fontWeight: FontWeight.w800,
          color: const Color(0xFF1E293B),
        ),
      ),
    );
  }

  Widget _buildTableRow(String day, Map<int, ReservationModel?> dayData, double dayWidth, double slotWidth, {required bool isEven}) {
    List<Widget> cells = [_buildDayCell(day, dayWidth)];

    int i = 0;
    while (i < _allSlots.length) {
      final slot = _allSlots[i];
      final reservation = dayData[slot.id];

      int span = 1;
      if (reservation != null) {
        while (i + span < _allSlots.length && dayData[_allSlots[i + span].id]?.id == reservation.id) {
          span++;
        }
      }

      cells.add(_buildScheduleCell(reservation, slotWidth * span));
      i += span;
    }

    return Container(
      decoration: BoxDecoration(
        color: isEven ? Colors.white : const Color(0xFFF8FAFC),
        border: const Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
      ),
      child: Row(children: cells),
    );
  }

  Widget _buildDayCell(String day, double width) {
    return Container(
      width: width,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        border: Border(right: BorderSide(color: Color(0xFFF1F5F9))),
      ),
      child: Text(
        day,
        style: GoogleFonts.cairo(
          fontSize: 15.sp,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF475569),
        ),
      ),
    );
  }

  Widget _buildScheduleCell(ReservationModel? reservation, double width) {
    final typeColor = reservation == null
        ? const Color(0xFFCBD5E1)
        : _reservationTypeColor(reservation.reservationType);
    final typeBackground = reservation == null
        ? Colors.white
        : _reservationTypeBackground(reservation.reservationType);

    final textDir = Directionality.of(context);

    return Container(
      width: width,
      height: 125.h,
      padding: EdgeInsets.all(3.r),
      decoration: const BoxDecoration(
        border: Border(right: BorderSide(color: Color(0xFFF1F5F9))),
      ),
      child: reservation != null
          ? Container(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: typeBackground,
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(
                  color: typeColor.withOpacity(0.25),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: typeColor.withOpacity(0.04),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned.directional(
                    textDirection: textDir,
                    top: 0,
                    end: 0,
                    child: Container(
                      width: 2.5.r,
                      height: 12.r,
                      decoration: BoxDecoration(
                        color: typeColor,
                        borderRadius: BorderRadius.circular(1.5.r),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                            decoration: BoxDecoration(
                              color: typeColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            child: Text(
                              _reservationTypeLabel(reservation.reservationType),
                              style: GoogleFonts.cairo(
                                fontSize: 8.sp,
                                fontWeight: FontWeight.w800,
                                color: typeColor,
                                height: 1.1,
                              ),
                            ),
                          ),
                          const Spacer(),
                          if (reservation.status == 1)
                            Icon(Icons.check_circle_rounded, color: const Color(0xFF10B981), size: 12.sp),
                        ],
                      ),
                      2.h.ph,
                      Flexible(
                        child: Text(
                          _reservationTitle(reservation),
                          style: GoogleFonts.cairo(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF1E293B),
                            height: 1.15,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      2.h.ph,
                      _cardInfoRow(Icons.person_rounded, reservation.instName),
                      1.h.ph,
                      _cardInfoRow(Icons.account_tree_rounded, reservation.departmentNames.join(', ')),
                      1.h.ph,
                      _cardInfoRow(Icons.groups_rounded, _reservationLevelGroupsText(reservation)),
                    ],
                  ),
                ],
              ),
            )
          : Center(
              child: Container(
                width: 20.w,
                height: 2.h,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
    );
  }

  Widget _cardInfoRow(IconData icon, String text) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Row(
      children: [
        Icon(icon, size: 8.5.sp, color: const Color(0xFF64748B)),
        4.w.pw,
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.cairo(
              fontSize: 8.5.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF475569),
              height: 1.1,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  String _reservationTypeLabel(int type) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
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

  Color _reservationTypeColor(int type) {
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

  Color _reservationTypeBackground(int type) {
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

  String _reservationTitle(ReservationModel reservation) {
    if (reservation.subjectName.trim().isNotEmpty) {
      return reservation.subjectName;
    }
    return _reservationTypeLabel(reservation.reservationType);
  }

  String _reservationLevelGroupsText(ReservationModel reservation) {
    final parts = <String>[];
    if (reservation.levelName.trim().isNotEmpty) {
      parts.add(reservation.levelName);
    }
    if (reservation.groupNames.isNotEmpty) {
      parts.add('(${reservation.groupNames.join(', ')})');
    }
    return parts.join(' ');
  }

  Widget _buildExamScheduleList() {
    if (_examSchedules.isEmpty) {
      return Center(
        child: Column(
          children: [
            Icon(Icons.event_busy_rounded, size: 80.sp, color: Colors.grey[300]),
            24.h.ph,
            Text(
              AppLocalizations.of(context)!.noSchedulesFound,
              style: GoogleFonts.cairo(
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildExamLegend(),
        24.h.ph,
        ..._examSchedules.map((exam) => _buildExamScheduleCard(exam)),
      ],
    );
  }

  Widget _buildExamLegend() {
    return Wrap(
      spacing: 14.w,
      runSpacing: 10.h,
      children: [
        _legendItem(_examTypeColor(0), AppLocalizations.of(context)!.midterm),
        _legendItem(_examTypeColor(1), AppLocalizations.of(context)!.finalExam),
      ],
    );
  }

  Widget _buildExamScheduleCard(ExamScheduleModel exam) {
    DateTime? examDate;
    try {
      examDate = DateTime.parse(exam.examDate);
    } catch (_) {}
    final examColor = _examTypeColor(exam.examType);
    final examBackground = _examTypeBackground(exam.examType);

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: examBackground,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: examColor.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(color: examColor.withOpacity(0.24), width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: examColor,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  exam.examType == 0 ? AppLocalizations.of(context)!.midterm : AppLocalizations.of(context)!.finalExam,
                  style: GoogleFonts.cairo(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                examDate != null ? DateFormat('yyyy/MM/dd').format(examDate) : exam.examDate,
                style: GoogleFonts.cairo(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF64748B),
                ),
              ),
            ],
          ),
          12.h.ph,
          Text(
            exam.courseName,
            style: GoogleFonts.cairo(
              fontSize: 16.sp,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF1E293B),
            ),
          ),
          8.h.ph,
          Row(
            children: [
              _infoIconText(Icons.layers_rounded, '${AppLocalizations.of(context)!.level} ${exam.levelName}'),
              16.w.pw,
              _infoIconText(Icons.access_time_rounded, '${exam.startTime.substring(0, 5)} - ${exam.endTime.substring(0, 5)}'),
            ],
          ),
          10.h.ph,
          const Divider(color: Color(0xFFF1F5F9)),
          10.h.ph,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)!.students,
                    style: GoogleFonts.cairo(
                      fontSize: 11.sp,
                      color: const Color(0xFF94A3B8),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${exam.registeredStudentsCount}',
                    style: GoogleFonts.cairo(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.all(8.r),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  children: [
                    Icon(Icons.person_outline_rounded, size: 16.sp, color: const Color(0xFF64748B)),
                    6.w.pw,
                    Text(
                      exam.userName,
                      style: GoogleFonts.cairo(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoIconText(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 15.sp, color: const Color(0xFF94A3B8)),
        6.w.pw,
        Text(
          text,
          style: GoogleFonts.cairo(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF64748B),
          ),
        ),
      ],
    );
  }

  Color _examTypeColor(int? type) {
    return type == 0 ? const Color(0xFFF59E0B) : const Color(0xFFE11D48);
  }

  Color _examTypeBackground(int? type) {
    return type == 0 ? const Color(0xFFFFFBEB) : const Color(0xFFFFF1F2);
  }
}

