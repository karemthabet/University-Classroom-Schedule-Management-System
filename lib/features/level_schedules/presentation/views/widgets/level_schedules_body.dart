import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/utils/constants/app_constants.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_cubit.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_state.dart';
import 'package:whatsapp/features/level_schedules/data/models/level_reservation_model.dart';
import 'package:whatsapp/features/level_schedules/presentation/manager/level_schedules_cubit.dart';
import 'package:whatsapp/l10n/app_localizations.dart';
import 'package:whatsapp/core/helper/pdf_helper.dart';
import 'package:whatsapp/core/widgets/empty_state_widget.dart';

class LevelSchedulesBody extends StatefulWidget {
  const LevelSchedulesBody({super.key});

  @override
  State<LevelSchedulesBody> createState() => _LevelSchedulesBodyState();
}

class _LevelSchedulesBodyState extends State<LevelSchedulesBody> {
  int? _selectedLevelId;
  final Map<int, GlobalKey> _tableKeys = {};

  GlobalKey _getOrTableKey(int id) {
    return _tableKeys.putIfAbsent(id, () => GlobalKey());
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
    _initialLoad();
  }

  void _initialLoad() {
    context.read<FacultyManagementCubit>().fetchLevels();
    final facultyId = GetStoragePrefs.read<int>(AppConstants.facultyId) ?? 0;
    context.read<LevelSchedulesCubit>().fetchFacultySchedules(facultyId);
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
      appBar: AppBar(
        title: Text(l10n.levelSchedules, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildFilters(l10n),
          Expanded(
            child: BlocBuilder<FacultyManagementCubit, FacultyManagementState>(
              builder: (context, facultyState) {
                return BlocBuilder<LevelSchedulesCubit, LevelSchedulesState>(
                  builder: (context, state) {
                    if (state.status == LevelSchedulesStatus.loading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (state.status == LevelSchedulesStatus.failure) {
                      return Center(child: Text(state.errorMessage ?? l10n.errorOccurred));
                    }

                    if (state.reservations.isEmpty) {
                      return EmptyStateWidget(
                        title: l10n.noSchedulesFound,
                        description: 'There are no schedules available for any level in this faculty.',
                        icon: Icons.calendar_today_outlined,
                      );
                    }

                    if (_selectedLevelId != null) {
                      final filteredReservations = state.reservations.where((r) => r.levelId == _selectedLevelId).toList();
                      if (filteredReservations.isEmpty) {
                        return EmptyStateWidget(
                          title: l10n.noSchedulesFound,
                          description: 'No reservations available for this level at the moment.',
                          icon: Icons.calendar_today_outlined,
                        );
                      }
                      final key = _getOrTableKey(_selectedLevelId!);
                      return SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  facultyState.levels.firstWhere((l) => l.id == _selectedLevelId).name,
                                  style: GoogleFonts.cairo(fontSize: 22, fontWeight: FontWeight.bold, color: const Color(0xFF12527F)),
                                ),
                                IconButton(
                                  onPressed: () => PdfHelper.generateAndOpenPdf(
                                    tableKey: key,
                                    fileName: 'Schedule_${facultyState.levels.firstWhere((l) => l.id == _selectedLevelId).name}.pdf',
                                  ),
                                  icon: const Icon(Icons.picture_as_pdf, color: Colors.red),
                                  tooltip: 'Download PDF',
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _buildTimetableWithScroll(filteredReservations, localizedDays, l10n, tableKey: key),
                          ],
                        ),
                      );
                    }

                    // "All" mode: Show each level's timetable one after another
                    return ListView.builder(
                      padding: const EdgeInsets.all(24),
                      itemCount: facultyState.levels.length,
                      itemBuilder: (context, index) {
                        final level = facultyState.levels[index];
                        final levelReservations = state.reservations.where((r) => r.levelId == level.id).toList();

                        // Only show level if it has reservations or just show all levels' headers?
                        // User said show tables one after another.
                        final key = _getOrTableKey(level.id);
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    level.name,
                                    style: GoogleFonts.cairo(fontSize: 22, fontWeight: FontWeight.bold, color: const Color(0xFF12527F)),
                                  ),
                                  IconButton(
                                    onPressed: () => PdfHelper.generateAndOpenPdf(
                                      tableKey: key,
                                      fileName: 'Schedule_${level.name}.pdf',
                                    ),
                                    icon: const Icon(Icons.picture_as_pdf, color: Colors.red),
                                    tooltip: 'Download PDF',
                                  ),
                                ],
                              ),
                            ),
                            if (levelReservations.isEmpty)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 24),
                                child: EmptyStateWidget(
                                  title: l10n.noSchedulesFound,
                                  icon: Icons.calendar_month_outlined,
                                ),
                              )
                            else
                              Padding(
                                padding: const EdgeInsets.only(bottom: 40),
                                child: _buildTimetableWithScroll(levelReservations, localizedDays, l10n, tableKey: key),
                              ),
                          ],
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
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

  Widget _buildFilters(AppLocalizations l10n) {
    return BlocBuilder<FacultyManagementCubit, FacultyManagementState>(
      builder: (context, facultyState) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.selectLevel, style: GoogleFonts.cairo(fontWeight: FontWeight.w600, color: Colors.blueGrey)),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: Text(l10n.all),
                      selected: _selectedLevelId == null,
                      onSelected: (_) {
                        setState(() => _selectedLevelId = null);
                        final facultyId = GetStoragePrefs.read<int>(AppConstants.facultyId) ?? 0;
                        context.read<LevelSchedulesCubit>().fetchFacultySchedules(facultyId);
                      },
                      selectedColor: const Color(0xFF12527F),
                      labelStyle: TextStyle(color: _selectedLevelId == null ? Colors.white : Colors.black),
                    ),
                    const SizedBox(width: 8),
                    ...facultyState.levels.map((level) {
                      final isSelected = _selectedLevelId == level.id;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(level.name),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _selectedLevelId = level.id);
                              context.read<LevelSchedulesCubit>().fetchLevelSchedules(level.id);
                            } else {
                              setState(() => _selectedLevelId = null);
                              final facultyId = GetStoragePrefs.read<int>(AppConstants.facultyId) ?? 0;
                              context.read<LevelSchedulesCubit>().fetchFacultySchedules(facultyId);
                            }
                          },
                          selectedColor: const Color(0xFF12527F),
                          labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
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

  Widget _buildTimetable(List<LevelReservationModel> reservations, List<Map<String, dynamic>> days, AppLocalizations l10n) {

    final depts = reservations
        .expand((r) => r.departmentNames)
        .map((name) => name.trim())
        .toSet()
        .toList();
    if (depts.isEmpty) depts.add('General');

    final List<Map<String, dynamic>> rowDefinitions = [];
    for (final day in days) {
      for (final dept in depts) {
        rowDefinitions.add({
          'day': day,
          'dept': dept,
        });
      }
    }

    const double dayColWidth = 100.0;
    const double deptColWidth = 100.0;
    const double hierarchyWidth = dayColWidth + deptColWidth;
    const double slotWidth = 160.0;
    const double headerHeight = 70.0;
    const double rowHeight = 80.0;

    const double totalWidth = hierarchyWidth + (slotWidth * 8);
    final double totalHeight = headerHeight + (rowDefinitions.length * rowHeight);

    final textDir = Directionality.of(context);

    return Container(
      width: totalWidth,
      height: totalHeight,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 1),
      ),
      child: Stack(
        children: [
          _buildGridLines(rowDefinitions.length, hierarchyWidth, slotWidth, headerHeight, rowHeight, totalWidth, totalHeight, textDir),
          _buildTableHeaders(days, depts, rowDefinitions, dayColWidth, deptColWidth, slotWidth, headerHeight, rowHeight, l10n, textDir),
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
          child: Container(height: 0.5, color: Colors.black),
        )),
        ...List.generate(9, (i) => Positioned.directional(
          textDirection: textDir,
          start: hierarchyWidth + (i * slotWidth),
          top: 0,
          bottom: 0,
          child: Container(width: 0.5, color: Colors.black),
        )),
      ],
    );
  }

  Widget _buildTableHeaders(List<Map<String, dynamic>> days, List<String> depts, List<Map<String, dynamic>> rows, double dayW, double deptW, double slotW, double headH, double rowH, AppLocalizations l10n, TextDirection textDir) {
    return Stack(
      children: [
        Positioned.directional(
          textDirection: textDir,
          top: 0,
          start: hierarchyWidth,
          child: Row(
            children: _fixedTimeSlots.map((s) => Column(
              children: [
                _buildHeaderCell(s['time'], slotW, 40, color: const Color(0xFFCBD5E1), forceLtr: true),
                _buildHeaderCell(s['label'], slotW, 30, color: const Color(0xFFE2E8F0)),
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
              _buildHeaderCell(l10n.day, dayW, 70, color: const Color(0xFFE2E8F0)),
              _buildHeaderCell(l10n.department, deptW, 70, color: const Color(0xFFE2E8F0)),
            ],
          ),
        ),
        ...List.generate(rows.length, (index) {
          final row = rows[index];
          final day = row['day'] as Map<String, dynamic>;
          final dept = row['dept'] as String;

          final bool isFirstDay = rows.indexWhere((r) => r['day']['id'] == day['id']) == index;
          final bool isFirstDept = rows.indexWhere((r) => r['day']['id'] == day['id'] && r['dept'] == dept) == index;

          final int daySpan = rows.where((r) => r['day']['id'] == day['id']).length;
          final int deptSpan = rows.where((r) => r['day']['id'] == day['id'] && r['dept'] == dept).length;

          return Positioned.directional(
            textDirection: textDir,
            top: headH + (index * rowH),
            start: 0,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isFirstDay) _buildVerticalHeader(day['name'], dayW, rowH * daySpan, isDay: true),
                if (!isFirstDay) SizedBox(width: dayW),
                if (isFirstDept) _buildVerticalHeader(dept, deptW, rowH * deptSpan, color: _getDeptColor(dept)),
                if (!isFirstDept) SizedBox(width: deptW),
              ],
            ),
          );
        }),
      ],
    );
  }

  double get hierarchyWidth => 100.0 + 100.0;

  Widget _buildHeaderCell(String label, double width, double height, {Color color = Colors.white, bool forceLtr = false}) {
    Widget textWidget = Text(label, style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13));
    if (forceLtr) {
      textWidget = Directionality(textDirection: TextDirection.ltr, child: textWidget);
    }
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: color, border: Border.all(color: Colors.black, width: 0.2)),
      alignment: Alignment.center,
      child: textWidget,
    );
  }

  Widget _buildVerticalHeader(String label, double width, double height, {bool isDay = false, Color color = Colors.white}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: color, border: Border.all(color: Colors.black, width: 0.5)),
      alignment: Alignment.center,
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13),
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
        if (row['day']['id'] == res.dayId &&
            res.departmentNames.contains(row['dept'])) {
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
    final isLecture = r.reservationType == 0;
    final cardColor = isLecture ? const Color(0xFFA3E635) : const Color(0xFFE2E8F0);

    return Container(
      margin: const EdgeInsets.all(0.5),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        color: cardColor,
        border: Border.all(color: Colors.black, width: 0.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(r.subjectName, 
            style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
          Text(r.instName, 
            style: GoogleFonts.cairo(fontSize: 9, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center, maxLines: 1),
          Text(r.hallName, 
            style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center),
          if (r.groupNames.isNotEmpty)
            Text(r.groupNames.toSet().join(' / '),
                style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.black87),
                textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Color _getDeptColor(String dept) {
    switch (dept.toUpperCase()) {
      case 'CS': return const Color(0xFFE0F2FE);
      case 'AI': return const Color(0xFFFEF9C3);
      case 'IS': return const Color(0xFFFEF08A);
      case 'NT': return const Color(0xFFBBF7D0);
      default: return const Color(0xFFF1F5F9);
    }
  }
}
