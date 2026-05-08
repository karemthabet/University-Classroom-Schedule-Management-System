import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
import 'package:whatsapp/core/helper/extensions.dart';

class LevelSchedulesBody extends StatefulWidget {
  final int? reservationType;
  final String? title;
  const LevelSchedulesBody({super.key, this.reservationType, this.title});

  @override
  State<LevelSchedulesBody> createState() => _LevelSchedulesBodyState();
}

class _LevelSchedulesBodyState extends State<LevelSchedulesBody> {
  int? _selectedLevelId;
  final Map<int, GlobalKey> _tableKeys = {};

  GlobalKey _getOrTableKey(int id) {
    return _tableKeys.putIfAbsent(id, () => GlobalKey());
  }

  static const double _dayColWidth = 70.0;
  static const double _groupColWidth = 80.0;
  static const double _hierarchyWidth = _dayColWidth + _groupColWidth;
  static const double _slotWidth = 140.0;
  static const double _headerHeight = 50.0;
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
      body: CustomScrollView(
        slivers: [
          // ==================== PREMIUM HEADER ====================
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
                            'استعرض جداول المستويات الدراسية والقاعات',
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
                        child: Center(child: CircularProgressIndicator(color: Color(0xFF12527F))),
                      );
                    }
                    if (state.status == LevelSchedulesStatus.failure) {
                      return SliverFillRemaining(
                        child: Center(child: Text(state.errorMessage ?? l10n.errorOccurred)),
                      );
                    }

                    var displayedReservations = state.reservations;
                    if (widget.reservationType != null) {
                      displayedReservations = state.reservations
                          .where((r) => r.reservationType == widget.reservationType)
                          .toList();
                    }

                    if (widget.reservationType == 3 || widget.reservationType == 4) {
                      final key = _getOrTableKey(0); // Single table for exams
                      
                      // Inject dummy data for visualization if empty
                      final reservationsToShow = (displayedReservations.isEmpty)
                        ? (widget.reservationType == 4 ? _getDummyFinalExamData() : _getDummyExamData()) 
                        : displayedReservations;

                      return SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 60.h),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildLevelHeader(widget.title ?? 'جدول الامتحانات', key),
                              32.h.ph,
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
                        child: EmptyStateWidget(
                          title: l10n.noSchedulesFound,
                          description: 'لا توجد جداول متاحة حالياً لهذه الكلية.',
                          icon: Icons.calendar_today_outlined,
                        ),
                      );
                    }



                    if (_selectedLevelId != null) {
                      final filteredReservations =
                          displayedReservations.where((r) => r.levelId == _selectedLevelId).toList();
                      if (filteredReservations.isEmpty) {
                        return SliverFillRemaining(
                          child: EmptyStateWidget(
                            title: l10n.noSchedulesFound,
                            description: 'لا توجد حجوزات متاحة لهذا المستوى في الوقت الحالي.',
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
                                facultyState.levels.firstWhere((l) => l.id == _selectedLevelId).name, key),
                            32.h.ph,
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
                                _buildLevelHeader(level.name, key),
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

  Widget _buildLevelHeader(String name, GlobalKey key) {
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
        ElevatedButton.icon(
          onPressed: () => PdfHelper.generateAndOpenPdf(
            tableKey: key,
            fileName: 'Schedule_$name.pdf',
          ),
          icon: const Icon(Icons.picture_as_pdf_rounded, size: 20),
          label: Text('تحميل PDF', style: GoogleFonts.cairo(fontWeight: FontWeight.w700)),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFE11D48),
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            elevation: 0,
          ),
        ),
      ],
    );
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
                        final facultyId = GetStoragePrefs.read<int>(AppConstants.facultyId) ?? 0;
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
                              final facultyId = GetStoragePrefs.read<int>(AppConstants.facultyId) ?? 0;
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

    final double totalWidth = hierarchyWidth + (slotWidth * 8);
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
                _buildHeaderCell(s['time'], slotW, 35, color: const Color(0xFF0F172A), textColor: Colors.white.withOpacity(0.7), forceLtr: true),
                _buildHeaderCell(s['label'], slotW, 25, color: const Color(0xFF1E293B), textColor: Colors.white),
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
              _buildHeaderCell(l10n.day, dayW, 60, color: const Color(0xFF0F172A), textColor: Colors.white),
              _buildHeaderCell('المجموعة', groupW, 60, color: const Color(0xFF0F172A), textColor: Colors.white),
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
    Widget textWidget = Text(
      label,
      style: GoogleFonts.cairo(
        fontWeight: FontWeight.w800,
        fontSize: 13.sp,
        color: textColor,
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
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: GoogleFonts.cairo(
          fontWeight: isDay ? FontWeight.w900 : FontWeight.w700,
          fontSize: 13.sp,
          color: isDay ? const Color(0xFF1E293B) : const Color(0xFF475569),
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
    final isLecture = r.reservationType == 0;
    final primaryColor = isLecture ? const Color(0xFF10B981) : const Color(0xFF64748B);
    final bgColor = isLecture ? const Color(0xFFECFDF5) : const Color(0xFFF8FAFC);

    return Container(
      margin: EdgeInsets.all(3.r),
      padding: EdgeInsets.symmetric(horizontal: 6.r, vertical: 4.r),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10.r),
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
            children: [
              Text(
                r.subjectName,
                style: GoogleFonts.cairo(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1E293B),
                  height: 1.1,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              2.h.ph,
              Text(
                r.instName,
                style: GoogleFonts.cairo(
                  fontSize: 9.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF64748B),
                  height: 1.1,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Divider(height: 6.h, color: primaryColor.withOpacity(0.1)),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.location_on_rounded, size: 9.sp, color: primaryColor),
                    4.w.pw,
                    Text(
                      r.hallName,
                      style: GoogleFonts.poppins(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w700,
                        color: primaryColor,
                        height: 1.1,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              if (r.groupNames.isNotEmpty) ...[
                4.h.ph,
                Text(
                  r.groupNames.toSet().join(' / '),
                  style: GoogleFonts.poppins(
                    fontSize: 8.sp,
                    fontWeight: FontWeight.w600,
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
        ],
      ),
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
    // Group by Date/Day
    final Map<String, List<LevelReservationModel>> groupedByDay = {};
    for (final res in reservations.isEmpty ? _getDummyExamData() : reservations) {
      final key = res.customDate ?? res.dayName;
      groupedByDay.putIfAbsent(key, () => []).add(res);
    }

    final List<String> sortedDayKeys = groupedByDay.keys.toList();

    // Group rows by Day and Level to handle multiple levels in one day
    final List<Map<String, dynamic>> rowDefinitions = [];
    for (final dayKey in sortedDayKeys) {
      final dayReservations = groupedByDay[dayKey]!;
      final Map<int, List<LevelReservationModel>> levelsInDay = {};
      for (final r in dayReservations) {
        levelsInDay.putIfAbsent(r.levelId ?? 0, () => []).add(r);
      }
      
      for (final levelId in levelsInDay.keys) {
        rowDefinitions.add({
          'dayKey': dayKey,
          'levelId': levelId,
          'levelName': levelsInDay[levelId]!.first.levelName,
          'reservations': levelsInDay[levelId],
        });
      }
    }

    const double dayColWidth = 140.0;
    const double slotWidth = 220.0;
    const double headerHeight = 70.0;
    const double rowHeight = 180.0;

    final double totalWidth = dayColWidth + (slotWidth * 5);

    return Container(
      width: totalWidth,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 2.5),
      ),
      child: Column(
        children: [
          // ================== HEADER ROW (RTL: Time on Right) ==================
          Row(
            children: [
              _buildExamHeaderCell(l10n.examTiming, dayColWidth, headerHeight, isGrey: false, isBold: true),
              _buildExamHeaderCell('9:00 - 10:00', slotWidth, headerHeight),
              _buildExamHeaderCell('10:25 - 11:25', slotWidth, headerHeight),
              _buildExamHeaderCell('11:50 - 12:50', slotWidth, headerHeight),
              _buildExamHeaderCell('1:15 - 2:15', slotWidth, headerHeight),
              _buildExamHeaderCell('2:40 - 3:40', slotWidth, headerHeight),
            ],
          ),
          // ================== DAY ROWS ==================
          ...List.generate(rowDefinitions.length, (index) {
            final row = rowDefinitions[index];
            final String dayKey = row['dayKey'];
            final List<LevelReservationModel> rowRes = row['reservations'];

            final bool isFirstInDay = rowDefinitions.indexWhere((r) => r['dayKey'] == dayKey) == index;
            final int daySpan = rowDefinitions.where((r) => r['dayKey'] == dayKey).length;

            return Row(
              children: [
                // Day Column (Only once per day span)
                if (isFirstInDay)
                  Container(
                    width: dayColWidth,
                    height: rowHeight * daySpan,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F2F2),
                      border: Border.all(color: Colors.black, width: 1.5),
                    ),
                    alignment: Alignment.center,
                    padding: EdgeInsets.all(8.r),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Day above Date
                        Text(
                          _getDayName(dayKey),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 16.sp, color: Colors.black),
                        ),
                        4.h.ph,
                        Text(
                          _getDatePart(dayKey),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.cairo(fontWeight: FontWeight.w700, fontSize: 14.sp, color: Colors.black),
                        ),
                      ],
                    ),
                  )
                else
                  const SizedBox.shrink(),

                // Slots (1, 2, 3, 4, 5)
                ...List.generate(5, (slotIdx) {
                  final slotId = slotIdx + 1;
                  // Group reservations for the same slot (to show multiple halls if needed)
                  final resList = rowRes.where((r) => r.startTimeSlotId == slotId).toList();
                  
                  final bool isYellow = (index + slotIdx) % 2 == 0;
                  final Color bgColor = isYellow ? const Color(0xFFFFFF00) : const Color(0xFFD9E1F2);

                  return Container(
                    width: slotWidth,
                    height: rowHeight,
                    decoration: BoxDecoration(
                      color: resList.isEmpty ? Colors.white : bgColor,
                      border: Border.all(color: Colors.black, width: 1.5),
                    ),
                    alignment: Alignment.center,
                    child: resList.isEmpty 
                      ? null 
                      : _buildExamCardContent(resList),
                  );
                }),
              ],
            );
          }),
        ],
      ),
    );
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

  Widget _buildExamHeaderCell(String label, double w, double h, {bool isGrey = true, bool isBold = false}) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: isGrey ? const Color(0xFFF2F2F2) : Colors.white,
        border: Border.all(color: Colors.black, width: 1.5),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: GoogleFonts.cairo(
          fontWeight: FontWeight.w900,
          fontSize: 18.sp,
          color: Colors.black,
        ),
      ),
    );
  }

  Widget _buildExamCardContent(List<LevelReservationModel> reservations) {
    if (reservations.isEmpty) return const SizedBox.shrink();
    
    final mainRes = reservations.first;
    // Collect all hall names for this subject/level/slot
    final hallNames = reservations.map((r) => r.hallName).toSet().join(' + ');

    return Padding(
      padding: EdgeInsets.all(8.r),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            mainRes.levelName,
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 15.sp, color: Colors.black),
          ),
          4.h.ph,
          Text(
            mainRes.subjectName,
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 14.sp, color: Colors.black),
          ),
          4.h.ph,
          Text(
            '(${mainRes.registeredStudentsCount}) $hallNames',
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 13.sp, color: Colors.black),
          ),
        ],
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
      final timeRange = '${res.customStartTime ?? "9:00"} - ${res.customEndTime ?? "11:00"}';
      final rowKey = '$timeRange|${res.levelId}|${res.levelName}';
      if (!uniqueRows.contains(rowKey)) {
        uniqueRows.add(rowKey);
        rowDefinitions.add({
          'timeRange': timeRange,
          'levelId': res.levelId,
          'levelName': res.levelName,
        });
      }
    }
    
    rowDefinitions.sort((a, b) => a['timeRange'].compareTo(b['timeRange']));

    const double sideHeaderWidth = 160.0;
    const double dateColWidth = 220.0;
    const double headerHeight = 90.0;
    const double rowHeight = 160.0;

    final double totalWidth = sideHeaderWidth + (dateColWidth * sortedDates.length);

    return Container(
      width: totalWidth,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 2.5),
      ),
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
                  color: const Color(0xFFF2F2F2),
                  border: Border.all(color: Colors.black, width: 1.5),
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _getDayName(date),
                      style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 16.sp, color: Colors.black),
                    ),
                    Text(
                      _getDatePart(date),
                      style: GoogleFonts.cairo(fontWeight: FontWeight.w700, fontSize: 14.sp, color: const Color(0xFF475569)),
                    ),
                  ],
                ),
              )).toList(),
            ],
          ),
          // ================== DATA ROWS ==================
          ...rowDefinitions.asMap().entries.map((entry) {
            final rowIndex = entry.key;
            final row = entry.value;

            return Row(
              children: [
                // Side Header (Level + Time)
                Container(
                  width: sideHeaderWidth,
                  height: rowHeight,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F2F2),
                    border: Border.all(color: Colors.black, width: 1.5),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        row['levelName'],
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 16.sp, color: Colors.black),
                      ),
                      8.h.ph,
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(color: Colors.black12),
                        ),
                        child: Text(
                          row['timeRange'],
                          style: GoogleFonts.cairo(fontWeight: FontWeight.w800, fontSize: 12.sp, color: const Color(0xFF1E293B)),
                        ),
                      ),
                    ],
                  ),
                ),

                // Data Cells
                ...sortedDates.map((date) {
                  final resList = reservations.where((r) =>
                    (r.customDate ?? r.dayName) == date &&
                    '${r.customStartTime ?? "9:00"} - ${r.customEndTime ?? "11:00"}' == row['timeRange'] &&
                    r.levelId == row['levelId']
                  ).toList();

                  final bool isEven = (rowIndex + sortedDates.indexOf(date)) % 2 == 0;
                  final Color bgColor = isEven ? const Color(0xFFD9E1F2) : const Color(0xFFD1FAE5);

                  return Container(
                    width: dateColWidth,
                    height: rowHeight,
                    decoration: BoxDecoration(
                      color: resList.isEmpty ? Colors.white : bgColor,
                      border: Border.all(color: Colors.black, width: 1.5),
                    ),
                    alignment: Alignment.center,
                    child: resList.isEmpty ? null : _buildExamCardContent(resList),
                  );
                }).toList(),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildFinalCornerHeader(double w, double h) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F2),
        border: Border.all(color: Colors.black, width: 1.5),
      ),
      child: Stack(
        children: [
          // Diagonal Line (Top-Right to Bottom-Left for RTL)
          CustomPaint(
            size: Size(w, h),
            painter: DiagonalLinePainter(),
          ),
          // Top Left text
          Positioned(
            left: 10.w,
            top: 8.h,
            child: Text(
              AppLocalizations.of(context)!.examTiming,
              style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 15.sp, color: Colors.black),
            ),
          ),
          // Bottom Right text
          Positioned(
            right: 10.w,
            bottom: 8.h,
            child: Text(
              AppLocalizations.of(context)!.levelTitle,
              style: GoogleFonts.cairo(fontWeight: FontWeight.w900, fontSize: 15.sp, color: Colors.black),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildExamVerticalHeader(String label, double w, double h) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 1),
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


  List<LevelReservationModel> _getDummyExamData() {
    return [
      LevelReservationModel(
        id: 1,
        userId: '1',
        userName: 'Admin',
        hallId: 101,
        hallName: 'القاعة الكبرى',
        dayId: 1,
        dayName: 'Saturday',
        customDate: 'السبت 28/3/2026',
        startTimeSlotId: 2, // 10:25 - 11:25
        slotCount: 1,
        status: 1,
        reservationType: 3,
        subjectName: 'Marketing & Digital Strategy',
        levelName: 'First Year',
        levelId: 1,
        instName: 'Inst 1',
        departmentNames: ['لائحة 2'],
        departmentIds: [1],
        groupIds: [1],
        groupNames: ['A'],
        timeSlots: [],
        registeredStudentsCount: 609,
      ),
      LevelReservationModel(
        id: 2,
        userId: '1',
        userName: 'Admin',
        hallId: 102,
        hallName: 'مدرج 202',
        dayId: 1,
        dayName: 'Saturday',
        customDate: 'السبت 28/3/2026',
        startTimeSlotId: 1, // 9:00 - 10:00
        slotCount: 1,
        status: 1,
        reservationType: 3,
        subjectName: 'Sociology of work',
        levelName: 'Second year',
        levelId: 2,
        instName: 'Inst 2',
        departmentNames: ['لائحة 2'],
        departmentIds: [2],
        groupIds: [2],
        groupNames: ['B'],
        timeSlots: [],
        registeredStudentsCount: 507,
      ),
      LevelReservationModel(
        id: 3,
        userId: '1',
        userName: 'Admin',
        hallId: 103,
        hallName: 'مدرج 105',
        dayId: 1,
        dayName: 'Saturday',
        customDate: 'السبت 28/3/2026',
        startTimeSlotId: 2, // 10:25 - 11:25 (Below First Year)
        slotCount: 1,
        status: 1,
        reservationType: 3,
        subjectName: 'Marketing and Selling',
        levelName: 'Fourth year',
        levelId: 4,
        instName: 'Inst 3',
        departmentNames: ['لائحة 1'],
        departmentIds: [1],
        groupIds: [1],
        groupNames: ['A'],
        timeSlots: [],
        registeredStudentsCount: 1,
      ),
    ];
  }



  List<LevelReservationModel> _getDummyFinalExamData() {
    return [
      LevelReservationModel(
        id: 10,
        userId: '1',
        userName: 'Admin',
        hallId: 101,
        hallName: 'Hall 1',
        dayId: 1,
        dayName: 'Wednesday',
        customDate: 'Wednesday 13/5/2026',
        customStartTime: '9:00',
        customEndTime: '11:00',
        startTimeSlotId: 1,
        slotCount: 1,
        status: 1,
        reservationType: 4,
        subjectName: 'Object Oriented Programming',
        levelName: 'المستوى الأول',
        levelId: 1,
        instName: 'Dr. Ali',
        departmentNames: ['لائحة 2'],
        departmentIds: [1],
        groupIds: [1],
        groupNames: ['A'],
        timeSlots: [],
        registeredStudentsCount: 620,
      ),
      LevelReservationModel(
        id: 11,
        userId: '1',
        userName: 'Admin',
        hallId: 102,
        hallName: 'Hall 2',
        dayId: 2,
        dayName: 'Saturday',
        customDate: 'Saturday 16/5/2026',
        customStartTime: '9:00',
        customEndTime: '11:00',
        startTimeSlotId: 1,
        slotCount: 1,
        status: 1,
        reservationType: 4,
        subjectName: 'Mathematics 2',
        levelName: 'المستوى الأول',
        levelId: 1,
        instName: 'Dr. Ahmed',
        departmentNames: ['لائحة 2'],
        departmentIds: [1],
        groupIds: [1],
        groupNames: ['A'],
        timeSlots: [],
        registeredStudentsCount: 650,
      ),
      LevelReservationModel(
        id: 12,
        userId: '1',
        userName: 'Admin',
        hallId: 103,
        hallName: 'Hall 3',
        dayId: 2,
        dayName: 'Saturday',
        customDate: 'Saturday 16/5/2026',
        customStartTime: '9:00',
        customEndTime: '11:00',
        startTimeSlotId: 1,
        slotCount: 1,
        status: 1,
        reservationType: 4,
        subjectName: 'Physics 2',
        levelName: 'المستوى الثاني',
        levelId: 2,
        instName: 'Dr. Sara',
        departmentNames: ['لائحة 1'],
        departmentIds: [2],
        groupIds: [2],
        groupNames: ['B'],
        timeSlots: [],
        registeredStudentsCount: 450,
      ),
      LevelReservationModel(
        id: 13,
        userId: '1',
        userName: 'Admin',
        hallId: 104,
        hallName: 'Hall 4',
        dayId: 3,
        dayName: 'Sunday',
        customDate: 'Sunday 17/5/2026',
        customStartTime: '12:00',
        customEndTime: '2:00',
        startTimeSlotId: 5,
        slotCount: 1,
        status: 1,
        reservationType: 4,
        subjectName: 'Operating Systems',
        levelName: 'المستوى الثالث',
        levelId: 3,
        instName: 'Dr. Mona',
        departmentNames: ['لائحة 2'],
        departmentIds: [3],
        groupIds: [3],
        groupNames: ['C'],
        timeSlots: [],
        registeredStudentsCount: 380,
      ),
    ];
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
