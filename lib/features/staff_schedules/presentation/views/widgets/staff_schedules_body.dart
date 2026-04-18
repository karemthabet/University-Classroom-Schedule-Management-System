import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/features/create_schedule/data/reservation_service.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class StaffSchedulesBody extends StatefulWidget {
  const StaffSchedulesBody({super.key});

  @override
  State<StaffSchedulesBody> createState() => _StaffSchedulesBodyState();
}

class _StaffSchedulesBodyState extends State<StaffSchedulesBody> {
  late final ReservationService _reservationService;
  List<ReservationModel> _allReservations = [];
  List<String> _allStaffNames = [];
  String? _selectedStaffName;
  bool _isLoading = true;
  late AppLocalizations l10n;

  final List<String> _englishDays = [
    'Saturday',
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
  ];

  final List<Map<String, String>> _fixedTimeSlots = [
    {'label': '1', 'time': '08:45-09:35'},
    {'label': '2', 'time': '09:35-10:25'},
    {'label': '3', 'time': '10:30-11:20'},
    {'label': '4', 'time': '11:20-12:10'},
    {'label': '5', 'time': '12:30-01:20'},
    {'label': '6', 'time': '01:20-02:10'},
    {'label': '7', 'time': '02:15-03:05'},
    {'label': '8', 'time': '03:05-03:55'},
  ];

  @override
  void initState() {
    super.initState();
    _reservationService = ReservationService(getIt<ApiService>());
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final reservations = await _reservationService.getAllReservations();
      
      // --- Mock Data for Example ---
      final mockData = [
        ReservationModel(
          id: -1,
          userId: 'mock',
          userName: 'Mock User',
          hallId: 6202,
          hallName: '6202',
          timeSlotId: 1,
          startTime: '08:45',
          endTime: '09:35',
          dayId: 3,
          dayName: 'Monday',
          createdAt: '',
          status: 1,
          instName: 'Dr. Hossam El-Bahira',
          subjectName: 'AIM 322-IP. & Pattern Recognition',
        ),
        ReservationModel(
          id: -2,
          userId: 'mock',
          userName: 'Mock User',
          hallId: 6202,
          hallName: '6202',
          timeSlotId: 3,
          startTime: '10:30',
          endTime: '11:20',
          dayId: 3,
          dayName: 'Monday',
          createdAt: '',
          status: 1,
          instName: 'Dr. Hossam El-Bahira',
          subjectName: 'NTE326a-E2: Image Processing',
        ),
        ReservationModel(
          id: -3,
          userId: 'mock',
          userName: 'Mock User',
          hallId: 6115,
          hallName: '6115',
          timeSlotId: 1,
          startTime: '08:45',
          endTime: '09:35',
          dayId: 4,
          dayName: 'Tuesday',
          createdAt: '',
          status: 1,
          instName: 'Dr. Hossam El-Bahira',
          subjectName: 'CSE326: Image Processing (A/B/C)',
        ),
      ];
      
      final combinedReservations = [...reservations, ...mockData];

      final names = combinedReservations
          .map((r) => r.instName.trim())
          .where((name) => name.isNotEmpty)
          .toSet()
          .toList();
      names.sort();

      if (mounted) {
        setState(() {
          _allReservations = combinedReservations;
          _allStaffNames = names;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        AppSnackBar.error(context, l10n.failedToLoadSchedules);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    l10n = AppLocalizations.of(context)!;
    final localizedDays = [
      l10n.saturday,
      l10n.sunday,
      l10n.monday,
      l10n.tuesday,
      l10n.wednesday,
      l10n.thursday,
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          _buildSearchSection(),
          const SizedBox(height: 16),
          if (_isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 100),
                itemCount: _selectedStaffName != null ? 1 : _allStaffNames.length,
                itemBuilder: (context, index) {
                  final staffName = _selectedStaffName ?? _allStaffNames[index];
                  final staffReservations = _allReservations
                      .where((r) => r.instName.trim().toLowerCase() == staffName.toLowerCase())
                      .toList();
                  
                  return _buildStaffSection(staffName, staffReservations, localizedDays);
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF12527F),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF12527F).withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Icons.people_alt_rounded, size: 24, color: Colors.white),
            ),
            const SizedBox(width: 16),
            Text(
              AppLocalizations.of(context)!.staffSchedules,
              style: GoogleFonts.poppins(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF0F172A),
              ),
            ),
          ],
        ),
        
        // PDF Export Button (Design only)
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () {
              // Logic to be implemented later
              AppSnackBar.success(context, "${l10n.exportPdf}...");
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.picture_as_pdf_rounded, color: Color(0xFFEF4444), size: 20),
                  const SizedBox(width: 8),
                  Text(
                    l10n.exportPdf,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF475569),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchSection() {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 600),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Autocomplete<String>(
        optionsBuilder: (TextEditingValue textEditingValue) {
          if (textEditingValue.text.isEmpty) {
            return const Iterable<String>.empty();
          }
          return _allStaffNames.where((option) =>
              option.toLowerCase().contains(textEditingValue.text.toLowerCase()));
        },
        onSelected: (selection) => setState(() => _selectedStaffName = selection),
        fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
          return TextField(
            controller: controller,
            focusNode: focusNode,
            decoration: InputDecoration(
              hintText: l10n.searchFacultyMember,
              prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF12527F)),
              suffixIcon: controller.text.isNotEmpty 
                ? IconButton(
                    icon: const Icon(Icons.close_rounded, color: Color(0xFF12527F)),
                    onPressed: () {
                      controller.clear();
                      setState(() => _selectedStaffName = null);
                    },
                  )
                : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStaffSection(String name, List<ReservationModel> reservations, List<String> localizedDays) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 48),
        _buildNameBanner(name),
        const SizedBox(height: 24),
        _buildScheduleTable(reservations, localizedDays),
      ],
    );
  }

  Widget _buildNameBanner(String name) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 32),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE0E7FF), Color(0xFFEEF2FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFC7D2FE), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.school_rounded, color: Color(0xFF4338CA), size: 28),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              name,
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF312E81),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleTable(List<ReservationModel> reservations, List<String> localizedDays) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cellWidth = (constraints.maxWidth - 2) / 9;

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              // Header
              Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    _buildHeaderCell(l10n.day, cellWidth, isCorner: true),
                    ..._fixedTimeSlots.map((slot) => _buildHeaderCell(slot['label']!, cellWidth, time: slot['time']!)),
                  ],
                ),
              ),
              // Body
              ...localizedDays.map((day) => _buildTableRowForDay(day, reservations, cellWidth, isLast: day == localizedDays.last)),
            ],
          ),
        );
      }
    );
  }

  Widget _buildHeaderCell(String label, double width, {String? time, bool isCorner = false}) {
    return Container(
      width: width,
      height: 80,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(color: const Color(0xFFE2E8F0), width: isCorner ? 1 : 0.5),
          bottom: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: isCorner ? 15 : 16,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1E293B),
            ),
          ),
          if (time != null)
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 2, right: 2),
              child: Text(
                time,
                style: GoogleFonts.poppins(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF64748B),
                ),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTableRowForDay(String day, List<ReservationModel> reservations, double width, {bool isLast = false}) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: const Color(0xFFE2E8F0), width: isLast ? 0 : 1),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Day Column
          Container(
            width: width,
            height: 120,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              border: Border(right: BorderSide(color: Color(0xFFE2E8F0), width: 1)),
            ),
            child: Text(
              day,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1E293B),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          // Data Cells
          ..._fixedTimeSlots.map((slot) {
            final dayReservations = reservations.where((r) {
              return _isSameDay(r.dayName, day) && 
                     _isSameTime(r.formattedTime, slot['time']!);
            }).toList();

            return Container(
              width: width,
              height: 120,
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                border: Border(right: BorderSide(color: Color(0xFFE2E8F0), width: 0.5)),
              ),
              alignment: Alignment.center,
              child: dayReservations.isEmpty 
                ? null 
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: dayReservations.map((r) => _buildCompactCard(r)).toList(),
                  ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCompactCard(ReservationModel r) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFF94A3B8).withOpacity(0.3), width: 0.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Top Row: Level and Room
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "LVL-03", // Placeholder for Level
                style: GoogleFonts.inter(
                  fontSize: 7.5,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1E293B),
                ),
              ),
              Text(
                "${l10n.hall}: ${r.hallName}",
                style: GoogleFonts.inter(
                  fontSize: 7.5,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          
          // Middle: Subject Name
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text(
              r.subjectName,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 8.5,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF0F172A),
                height: 1.1,
              ),
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Bottom: Group
          Text(
            "A/B/C", // Placeholder for Groups
            style: GoogleFonts.inter(
              fontSize: 7.5,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF475569),
            ),
          ),
        ],
      ),
    );
  }

  bool _isSameDay(String dataDay, String localizedDay) {
    final Map<String, String> normalizationMap = {
      'السبت': 'saturday',
      'سبت': 'saturday',
      'saturday': 'saturday',
      'الأحد': 'sunday',
      'احد': 'sunday',
      'sunday': 'sunday',
      'الاثنين': 'monday',
      'الثنين': 'monday',
      'تنين': 'monday',
      'monday': 'monday',
      'الثلاثاء': 'tuesday',
      'ثلاثاء': 'tuesday',
      'tuesday': 'tuesday',
      'الأربعاء': 'wednesday',
      'اربعاء': 'wednesday',
      'wednesday': 'wednesday',
      'الخميس': 'thursday',
      'خميس': 'thursday',
      'thursday': 'thursday',
      'الجمعة': 'friday',
      'جمعة': 'friday',
      'friday': 'friday',
    };

    String normalize(String day) {
      final d = day.trim().toLowerCase();
      for (var entry in normalizationMap.entries) {
        if (d.contains(entry.key.toLowerCase())) return entry.value;
      }
      return d;
    }

    // Map localizedDay back to English for internal comparison
    final Map<String, String> localizedToEnglish = {
      l10n.saturday: 'saturday',
      l10n.sunday: 'sunday',
      l10n.monday: 'monday',
      l10n.tuesday: 'tuesday',
      l10n.wednesday: 'wednesday',
      l10n.thursday: 'thursday',
      l10n.friday: 'friday',
    };

    final dataDayNormalized = normalize(dataDay);
    final targetDayNormalized = localizedToEnglish[localizedDay] ?? normalize(localizedDay);

    return dataDayNormalized == targetDayNormalized;
  }

  bool _isSameTime(String dataTime, String slotTime) {
    final cleanData = dataTime.trim().replaceAll(' ', '');
    final cleanSlot = slotTime.trim().replaceAll(' ', '');
    return cleanData == cleanSlot;
  }
}
