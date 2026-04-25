import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/core/utils/constants/api_constants.dart';
import 'package:whatsapp/features/level_schedules/data/models/level_reservation_model.dart';
import 'package:whatsapp/features/staff_schedules/data/models/instructor_schedule_model.dart';
import 'package:whatsapp/l10n/app_localizations.dart';
import 'package:whatsapp/core/helper/pdf_helper.dart';
import 'package:whatsapp/core/widgets/empty_state_widget.dart';

class StaffSchedulesBody extends StatefulWidget {
  const StaffSchedulesBody({super.key});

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
      final response = await api.get(ApiPaths.getAllGroupedByInstructor);
      final instructors = (response as List)
          .map((e) => InstructorScheduleModel.fromJson(e as Map<String, dynamic>))
          .toList();
      if (mounted) {
        setState(() {
          _allInstructors = instructors;
          _filteredInstructors = instructors;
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

    return Container(
      color: const Color(0xFFF8FAFC),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── Header + Search ───────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF12527F),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.people_alt_rounded, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Text(l10n.staffSchedules,
                        style: GoogleFonts.cairo(fontSize: 26, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A))),
                  ],
                ),
                const SizedBox(height: 16),
                // Search bar
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: l10n.searchFacultyMember,
                    hintStyle: GoogleFonts.cairo(color: Colors.grey),
                    prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF12527F)),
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
                    fillColor: const Color(0xFFF1F5F9),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
              ],
            ),
          ),

          // ─── Body ──────────────────────────────────────────────────
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(child: Text(_error!, style: GoogleFonts.cairo(color: Colors.red)))
                    : _filteredInstructors.isEmpty
                        ? EmptyStateWidget(
                            title: l10n.noSchedulesFound,
                            description: 'No faculty members found or they have no reservations.',
                            icon: Icons.person_off_outlined,
                            onRetry: _loadData,
                            retryText: l10n.retry,
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(24),
                            itemCount: _filteredInstructors.length,
                            itemBuilder: (context, index) {
                              final inst = _filteredInstructors[index];
                              return _buildInstructorSection(inst, localizedDays, l10n);
                            },
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructorSection(InstructorScheduleModel inst, List<Map<String, dynamic>> days, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Name Banner
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFE0E7FF), Color(0xFFEEF2FF)]),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFC7D2FE), width: 1.5),
          ),
          child: Row(
            children: [
              const Icon(Icons.school_rounded, color: Color(0xFF4338CA), size: 26),
              const SizedBox(width: 14),
              Text(inst.instructorName,
                  style: GoogleFonts.cairo(fontSize: 22, fontWeight: FontWeight.bold, color: const Color(0xFF312E81))),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: const Color(0xFF4338CA).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: Text('${inst.reservations.length} ${l10n.reservations}',
                    style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF4338CA), fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => PdfHelper.generateAndOpenPdf(
                  tableKey: _getOrTableKey(inst.instructorName),
                  fileName: 'Schedule_${inst.instructorName}.pdf',
                ),
                icon: const Icon(Icons.picture_as_pdf, color: Colors.red),
                tooltip: 'Download PDF',
              ),
            ],
          ),
        ),

        // Timetable
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: RepaintBoundary(
            key: _getOrTableKey(inst.instructorName),
            child: _buildTimetable(inst.reservations, days, l10n),
          ),
        ),

        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildTimetable(List<LevelReservationModel> reservations, List<Map<String, dynamic>> days, AppLocalizations l10n) {
    const double dayColW = 90.0;
    const double slotW   = 160.0;
    const double headerH = 70.0;
    const double rowH    = 80.0;

    const double totalW = dayColW + (slotW * 8);
    final double totalH = headerH + (days.length * rowH);

    final textDir = Directionality.of(context);

    return Container(
      width: totalW,
      height: totalH,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 1),
        borderRadius: BorderRadius.circular(8),
      ),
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
                  _cell(s['time'] as String, slotW, 40, color: const Color(0xFFCBD5E1), forceLtr: true),
                  _cell(s['label'], slotW, 30, color: const Color(0xFFE2E8F0)),
                ],
              )).toList(),
            ),
          ),
          // Corner
          Positioned.directional(
            textDirection: textDir,
            top: 0, start: 0,
            child: Row(children: [
              _cell(l10n.day, dayColW, 70, color: const Color(0xFFE2E8F0)),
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
        child: Container(height: 0.5, color: Colors.black),
      )),
      ...List.generate(9, (i) => Positioned.directional(
        textDirection: textDir,
        start: dayW + (i * slotW), top: 0, bottom: 0,
        child: Container(width: 0.5, color: Colors.black),
      )),
    ]);
  }

  Widget _cell(String title, double w, double h, {Color color = Colors.white, bool forceLtr = false}) {
    Widget textWidget = Text(title, textAlign: TextAlign.center, style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13));
    if (forceLtr) {
      textWidget = Directionality(textDirection: TextDirection.ltr, child: textWidget);
    }
    return Container(
      width: w, height: h,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, border: Border.all(color: Colors.black, width: 0.2)),
      child: textWidget,
    );
  }

  Widget _dayCell(String name, double width, double height) {
    return Container(
      width: width, height: height,
      color: const Color(0xFFF1F5F9),
      alignment: Alignment.center,
      child: Text(name, textAlign: TextAlign.center,
          style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFF1E293B))),
    );
  }

  List<Widget> _buildCards(List<LevelReservationModel> reservations, List<Map<String, dynamic>> days,
      double dayW, double slotW, double headH, double rowH, TextDirection textDir) {
    // Deduplicate by id
    final Map<int, LevelReservationModel> unique = {};
    for (final r in reservations) { unique[r.id] = r; }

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

      final isLecture = res.reservationType == 0;
      final cardColor = isLecture ? const Color(0xFFA3E635) : const Color(0xFFBFDBFE);

      return Positioned.directional(
        textDirection: textDir,
        top: y, start: x, width: w, height: rowH,
        child: Container(
          margin: const EdgeInsets.all(1),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(color: cardColor, border: Border.all(color: Colors.black26)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(res.subjectName,
                  style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
              Text(res.levelName,
                  style: GoogleFonts.cairo(fontSize: 9, color: Colors.black54),
                  textAlign: TextAlign.center),
              Text(res.hallName,
                  style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center),
              if (res.groupNames.isNotEmpty)
                Text(res.groupNames.join(' / '),
                    style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.black87),
                    textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      );
    }).toList();
  }
}
