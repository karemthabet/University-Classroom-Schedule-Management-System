import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/features/create_schedule/data/reservation_service.dart';
import 'package:whatsapp/features/hall_details/data/models/hall_info.dart';
import 'package:whatsapp/features/request_hall/data/models/time_slot_model.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class HallScheduleBody extends StatefulWidget {
  const HallScheduleBody({super.key, required this.hallInfo});

  final HallInfo hallInfo;

  @override
  State<HallScheduleBody> createState() => _HallScheduleBodyState();
}

class _HallScheduleBodyState extends State<HallScheduleBody> {
  late final ReservationService _reservationService;

  List<ReservationModel> _reservations = [];
  List<TimeSlotModel> _allSlots = [];
  bool _isLoading = true;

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
    _reservationService = ReservationService(getIt<ApiService>());
    _loadReservations();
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
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 800;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.grey[800]),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Hall ${widget.hallInfo.hallNumber} Schedule',
          style: AppTextStyles.displayMedium(context).copyWith(
            color: AppColors.primaryBlue,
            fontWeight: FontWeight.w700,
            fontSize: 20.sp,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: Colors.grey[800]),
            onPressed: _isLoading ? null : _loadReservations,
          ),
          16.w.pw,
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadReservations,
        color: AppColors.primaryBlue,
        child: CustomScrollView(
          slivers: [
            // Hall Info Card
            SliverToBoxAdapter(
              child: Container(
                margin: EdgeInsets.all(24.w),
                padding: EdgeInsets.all(24.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primaryBlue,
                      AppColors.primaryBlue.withOpacity(0.85),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryBlue.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(12.w),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Icon(
                            Icons.meeting_room_rounded,
                            color: Colors.white,
                            size: 28.sp,
                          ),
                        ),
                        16.w.pw,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Hall ${widget.hallInfo.hallNumber}',
                                style: GoogleFonts.inter(
                                  fontSize: 24.sp,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              4.h.ph,
                              Text(
                                widget.hallInfo.type,
                                style: GoogleFonts.inter(
                                  fontSize: 14.sp,
                                  color: Colors.white.withOpacity(0.9),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    20.h.ph,
                    Row(
                      children: [
                        _buildInfoChip(
                          icon: Icons.people_rounded,
                          label: AppLocalizations.of(context)!.capacity,
                          value: widget.hallInfo.capacity,
                        ),
                        12.w.pw,
                        _buildInfoChip(
                          icon: Icons.event_available_rounded,
                          label: AppLocalizations.of(context)!.reservations,
                          value: '${_reservations.length}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Content
            if (_isLoading)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 50.w,
                        height: 50.h,
                        child: const CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.primaryBlue,
                          ),
                        ),
                      ),
                      20.h.ph,
                      Text(
                        AppLocalizations.of(context)!.loadingSchedule,
                        style: GoogleFonts.inter(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
                  child: _buildScheduleTable(isSmallScreen),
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
  }) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 18.sp),
            8.w.pw,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.inter(
                      fontSize: 10.sp,
                      color: Colors.white.withOpacity(0.8),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  2.h.ph,
                  Text(
                    value,
                    style: GoogleFonts.inter(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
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

  Widget _buildScheduleTable(bool isSmallScreen) {
    final organizedData = _organizeReservations();

    return LayoutBuilder(
      builder: (context, constraints) {
        final double availableWidth = constraints.maxWidth;
        final int columnsCount = _allSlots.length + 1; // Days + Slots

        // Define minimum widths
        final double minDayWidth = 100.w;
        final double minSlotWidth = 120.w;
        final double totalMinWidth =
            minDayWidth + (minSlotWidth * _allSlots.length);

        final bool canFit = availableWidth >= totalMinWidth;

        double dayWidth;
        double slotWidth;

        if (canFit) {
          // Distribute width
          final double unitWidth = availableWidth / columnsCount;
          dayWidth = unitWidth;
          slotWidth = unitWidth;
        } else {
          dayWidth = minDayWidth;
          slotWidth = minSlotWidth;
        }

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Row(
                    children: [
                      Text(
                        AppLocalizations.of(context)!.weeklySchedule,
                        style: GoogleFonts.inter(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.grey[800],
                        ),
                      ),
                      const Spacer(),
                      if (!canFit)
                        Icon(
                          Icons.swipe_left_rounded,
                          color: Colors.grey[400],
                          size: 20.sp,
                        ),
                    ],
                  ),
                ),
                Divider(height: 1, color: Colors.grey[200]),

                // Table
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: canFit
                      ? const NeverScrollableScrollPhysics()
                      : const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      // Header Row
                      _buildTableHeader(dayWidth, slotWidth, isSmallScreen),
                      // Data Rows
                      ..._days.asMap().entries.map((entry) {
                        final dayId = entry.key + 1; // 1-indexed (Sat=1, Sun=2...)
                        return _buildTableRow(
                          entry.value,
                          organizedData[dayId] ?? {},
                          dayWidth,
                          slotWidth,
                          isSmallScreen,
                          isEven: entry.key % 2 == 0,
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTableHeader(
    double dayWidth,
    double slotWidth,
    bool isSmallScreen,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primaryBlue.withOpacity(0.08),
        border: Border(
          bottom: BorderSide(color: AppColors.primaryBlue.withOpacity(0.1)),
        ),
      ),
      child: Row(
        children: [
          _buildHeaderCell(
            AppLocalizations.of(context)!.day,
            dayWidth,
            isSmallScreen,
            isFirst: true,
          ),
          ..._allSlots.map(
            (slot) => _buildHeaderCell(slot.displayTime, slotWidth, isSmallScreen),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCell(
    String text,
    double width,
    bool isSmallScreen, {
    bool isFirst = false,
  }) {
    return Container(
      width: width,
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 16.h),
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(color: Colors.grey[300]!.withOpacity(0.5)),
        ),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: GoogleFonts.inter(
          fontSize: isSmallScreen ? 11.sp : 12.sp,
          fontWeight: FontWeight.w700,
          color: AppColors.primaryBlue,
        ),
      ),
    );
  }

  Widget _buildTableRow(
    String day,
    Map<int, ReservationModel?> dayData,
    double dayWidth,
    double slotWidth,
    bool isSmallScreen, {
    required bool isEven,
  }) {
    List<Widget> cells = [_buildDayCell(day, dayWidth, isSmallScreen)];

    int i = 0;
    while (i < _allSlots.length) {
      final slot = _allSlots[i];
      final reservation = dayData[slot.id];

      int span = 1;
      if (reservation != null) {
        // Look ahead for the same reservation in consecutive slots
        while (i + span < _allSlots.length &&
            dayData[_allSlots[i + span].id]?.id == reservation.id) {
          span++;
        }
      }

      cells.add(_buildScheduleCell(
        reservation,
        slotWidth * span,
        isSmallScreen,
      ));
      i += span;
    }

    return Container(
      decoration: BoxDecoration(
        color: isEven ? Colors.white : Colors.grey[50]!.withOpacity(0.5),
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
        children: cells,
      ),
    );
  }

  Widget _buildDayCell(String day, double width, bool isSmallScreen) {
    return Container(
      width: width,
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
      decoration: BoxDecoration(
        border: Border(right: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Text(
        day,
        textAlign: TextAlign.center,
        style: GoogleFonts.inter(
          fontSize: isSmallScreen ? 12.sp : 13.sp,
          fontWeight: FontWeight.w700,
          color: Colors.grey[800],
        ),
      ),
    );
  }

  Widget _buildScheduleCell(
    ReservationModel? reservation,
    double width,
    bool isSmallScreen,
  ) {
    return Container(
      width: width,
      height: 150.h,
      padding: EdgeInsets.all(6.w),
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(color: Colors.grey[200]!.withOpacity(0.5)),
        ),
      ),
      child: reservation != null
          ? Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: reservation.reservationType == 0
                    ? const Color(0xFFA3E635) // Lecture
                    : const Color(0xFFE2E8F0), // Section
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: Colors.black12, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          reservation.subjectName.isNotEmpty
                              ? reservation.subjectName
                              : reservation.userName,
                          style: GoogleFonts.inter(
                            fontSize: isSmallScreen ? 10.sp : 11.sp,
                            fontWeight: FontWeight.w800,
                            color: Colors.black87,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      // Type Indicator
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 4.w,
                          vertical: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(4.r),
                          border: Border.all(color: Colors.black12),
                        ),
                        child: Text(
                          reservation.reservationType == 0 ? 'Lec' : 'Sec',
                          style: GoogleFonts.inter(
                            fontSize: 7.sp,
                            fontWeight: FontWeight.w900,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                  2.h.ph,
                  if (reservation.instName.isNotEmpty) ...[
                    Row(
                      children: [
                        Icon(
                          Icons.person_rounded,
                          size: 10.sp,
                          color: Colors.black54,
                        ),
                        4.w.pw,
                        Expanded(
                          child: Text(
                            reservation.instName,
                            style: GoogleFonts.inter(
                              fontSize: isSmallScreen ? 9.sp : 10.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    2.h.ph,
                  ],
                  // Level and Groups
                  if (reservation.levelName.isNotEmpty ||
                      reservation.groupNames.isNotEmpty) ...[
                    Row(
                      children: [
                        Icon(
                          Icons.groups_rounded,
                          size: 10.sp,
                          color: Colors.black54,
                        ),
                        4.w.pw,
                        Expanded(
                          child: Text(
                            '${reservation.levelName} (${reservation.groupNames.join(', ')})',
                            style: GoogleFonts.inter(
                              fontSize: isSmallScreen ? 8.sp : 9.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    2.h.ph,
                  ],
                  // Departments
                  if (reservation.departmentNames.isNotEmpty) ...[
                    Row(
                      children: [
                        Icon(
                          Icons.account_balance_rounded,
                          size: 10.sp,
                          color: Colors.black54,
                        ),
                        4.w.pw,
                        Expanded(
                          child: Text(
                            reservation.departmentNames.join(' - '),
                            style: GoogleFonts.inter(
                              fontSize: isSmallScreen ? 8.sp : 9.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            )

          : Center(
              child: Container(
                width: 24.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
    );
  }
}
