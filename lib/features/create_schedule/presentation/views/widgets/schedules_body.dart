import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/features/create_schedule/data/reservation_service.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class SchedulesBody extends StatefulWidget {
  const SchedulesBody({super.key});

  @override
  State<SchedulesBody> createState() => _SchedulesBodyState();
}

class _SchedulesBodyState extends State<SchedulesBody> {
  late final ReservationService _reservationService;

  List<ReservationModel> _reservations = [];
  bool _isLoading = true;

  List<String> getDays(BuildContext context) => [
    AppLocalizations.of(context)!.saturday,
    AppLocalizations.of(context)!.sunday,
    AppLocalizations.of(context)!.monday,
    AppLocalizations.of(context)!.tuesday,
    AppLocalizations.of(context)!.wednesday,
    AppLocalizations.of(context)!.thursday,
  ];

  @override
  void initState() {
    super.initState();
    _reservationService = ReservationService(getIt<ApiService>());
    _loadReservations();
  }

  Future<void> _loadReservations() async {
    setState(() => _isLoading = true);

    try {
      final reservations = await _reservationService.getAllReservations();

      if (mounted) {
        setState(() {
          _reservations = reservations;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        AppSnackBar.error(
          context,
          AppLocalizations.of(context)!.failedToLoadReservations,
        );
      }
    }
  }

  Map<String, Map<String, List<ReservationModel>>> _organizeReservations(BuildContext context) {
    final Map<String, Map<String, List<ReservationModel>>> organized = {};

    for (final day in getDays(context)) {
      organized[day] = {};
    }

    for (final reservation in _reservations) {
      final day = reservation.dayName;
      final timeKey = reservation.formattedTime;

      if (organized.containsKey(day)) {
        if (organized[day]!.containsKey(timeKey)) {
          organized[day]![timeKey]!.add(reservation);
        } else {
          organized[day]![timeKey] = [reservation];
        }
      }
    }

    return organized;
  }

  Set<String> _getAllTimeSlotsOrdered() {
    final timeSlots = <String>{};
    for (final reservation in _reservations) {
      timeSlots.add(reservation.formattedTime);
    }

    final sortedList = timeSlots.toList()
      ..sort((a, b) {
        final aStart = a.split(' - ')[0];
        final bStart = b.split(' - ')[0];
        return aStart.compareTo(bStart);
      });

    return sortedList.toSet();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 800;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: RefreshIndicator(
        onRefresh: _loadReservations,
        color: const Color(0xFF2563EB),
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.all(isSmallScreen ? 20 : 32),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF8B5CF6), Color(0xFFA78BFA)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF8B5CF6).withOpacity(0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.calendar_view_week_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.of(context)!.weeklySchedule,
                                style: GoogleFonts.inter(
                                  fontSize: isSmallScreen ? 24 : 32,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF0F172A),
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                AppLocalizations.of(
                                  context,
                                )!.viewAllHallReservations,
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: const Color(0xFF64748B),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: IconButton(
                            icon: const Icon(
                              Icons.refresh_rounded,
                              color: Color(0xFF475569),
                            ),
                            onPressed: _isLoading ? null : _loadReservations,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Stats
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF8B5CF6).withOpacity(0.1),
                            const Color(0xFFA78BFA).withOpacity(0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF8B5CF6).withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.event_available_rounded,
                            color: Color(0xFF8B5CF6),
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Total Reservations: ',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF64748B),
                            ),
                          ),
                          Text(
                            '${_reservations.length}',
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF8B5CF6),
                            ),
                          ),
                        ],
                      ),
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
                      const SizedBox(
                        width: 50,
                        height: 50,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFF8B5CF6),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        AppLocalizations.of(context)!.loadingSchedule,
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else if (_reservations.isEmpty)
              SliverFillRemaining(child: _buildEmptyState())
            else
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(isSmallScreen ? 20 : 32),
                  child: _buildScheduleTable(isSmallScreen),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(40),
        margin: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFFF1F5F9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.calendar_month_outlined,
                size: 56,
                color: Color(0xFF94A3B8),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              AppLocalizations.of(context)!.noReservationsYet,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(
                context,
              )!.createYourFirstReservationToSeeItHere,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: const Color(0xFF64748B),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleTable(bool isSmallScreen) {
    final organizedData = _organizeReservations(context);
    final timeSlots = _getAllTimeSlotsOrdered().toList();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Column(
          children: [
            // Header Row
            _buildTableHeader(timeSlots, isSmallScreen),
            // Data Rows
            ...getDays(context).map(
              (day) => _buildTableRow(
                day,
                timeSlots,
                organizedData[day] ?? {},
                isSmallScreen,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTableHeader(List<String> timeSlots, bool isSmallScreen) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF8B5CF6).withOpacity(0.1),
            const Color(0xFFA78BFA).withOpacity(0.05),
          ],
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          _buildHeaderCell(
            AppLocalizations.of(context)!.day,
            isSmallScreen,
            isFirst: true,
          ),
          ...timeSlots.map((time) => _buildHeaderCell(time, isSmallScreen)),
        ],
      ),
    );
  }

  Widget _buildHeaderCell(
    String text,
    bool isSmallScreen, {
    bool isFirst = false,
  }) {
    return Container(
      width: isSmallScreen ? 80 : 115,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          right: const BorderSide(color: Color(0xFFE2E8F0)),
          bottom: BorderSide(color: const Color(0xFF8B5CF6).withOpacity(0.2)),
        ),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: GoogleFonts.inter(
          fontSize: isSmallScreen ? 11 : 12,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF8B5CF6),
        ),
      ),
    );
  }

  Widget _buildTableRow(
    String day,
    List<String> timeSlots,
    Map<String, List<ReservationModel>> dayData,
    bool isSmallScreen,
  ) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Row(
        children: [
          _buildDayCell(day, isSmallScreen),
          ...timeSlots.map((time) {
            final reservations = dayData[time] ?? [];
            return _buildScheduleCell(reservations, isSmallScreen);
          }),
        ],
      ),
    );
  }

  Widget _buildDayCell(String day, bool isSmallScreen) {
    return Container(
      width: isSmallScreen ? 80 : 115,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
        border: Border(right: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Text(
        day,
        textAlign: TextAlign.center,
        style: GoogleFonts.inter(
          fontSize: isSmallScreen ? 11 : 12,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF0F172A),
        ),
      ),
    );
  }

  Widget _buildScheduleCell(
    List<ReservationModel> reservations,
    bool isSmallScreen,
  ) {
    return Container(
      width: isSmallScreen ? 110 : 140,
      padding: const EdgeInsets.all(4),
      decoration: const BoxDecoration(
        border: Border(right: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: reservations.map((reservation) {
          final typeColor = _reservationTypeColor(reservation.reservationType);
          final typeBg = _reservationTypeBackground(reservation.reservationType);
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: typeBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: typeColor.withOpacity(0.3), width: 1.2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hall Name Badge & Type
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.black12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.meeting_room_rounded,
                              color: Colors.black87,
                              size: 10,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              'Hall ${reservation.hallName}',
                              style: GoogleFonts.inter(
                                fontSize: isSmallScreen ? 8.5 : 9.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: typeColor,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: Text(
                          _reservationTypeLabel(context, reservation.reservationType),
                          style: GoogleFonts.inter(
                            fontSize: 8,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Subject Name
                  Text(
                    reservation.subjectName.isNotEmpty
                        ? reservation.subjectName
                        : reservation.userName,
                    style: GoogleFonts.inter(
                      fontSize: isSmallScreen ? 9.5 : 11.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),

                  // Instructor Name
                  if (reservation.instName.isNotEmpty) ...[
                    Row(
                      children: [
                        const Icon(
                          Icons.person_rounded,
                          color: Colors.black54,
                          size: 10,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            reservation.instName,
                            style: GoogleFonts.inter(
                              fontSize: isSmallScreen ? 8.5 : 9.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                  ],

                  // Level and Groups
                  if (reservation.levelName.isNotEmpty ||
                      reservation.groupNames.isNotEmpty) ...[
                    Row(
                      children: [
                        const Icon(
                          Icons.groups_rounded,
                          color: Colors.black54,
                          size: 10,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${reservation.levelName} (${reservation.groupNames.join(', ')})',
                            style: GoogleFonts.inter(
                              fontSize: isSmallScreen ? 8 : 9,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                  ],

                  // Departments
                  if (reservation.departmentNames.isNotEmpty) ...[
                    Row(
                      children: [
                        const Icon(
                          Icons.account_balance_rounded,
                          color: Colors.black54,
                          size: 10,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            reservation.departmentNames.join(' - '),
                            style: GoogleFonts.inter(
                              fontSize: isSmallScreen ? 8 : 9,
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
            ),
          );
        }).toList(),
      ),
    );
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

  String _reservationTypeLabel(BuildContext context, int type) {
    final l10n = AppLocalizations.of(context)!;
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
}
