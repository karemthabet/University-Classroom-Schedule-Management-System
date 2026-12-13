import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/utils/constants/app_constants.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_cubit.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_state.dart';
import 'package:whatsapp/features/create_schedule/presentation/manager/create_schedule_cubit.dart';
import 'package:whatsapp/features/create_schedule/presentation/manager/create_schedule_state.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_cubit.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_state.dart';
import 'package:whatsapp/features/college_halls/data/models/college_hall.dart';
import 'package:whatsapp/features/faculty_management/data/models/faculty_structure_models.dart';
import 'package:whatsapp/features/request_hall/data/models/day_model.dart';
import 'package:whatsapp/features/request_hall/data/models/time_slot_model.dart';
import 'package:whatsapp/l10n/app_localizations.dart';
import 'package:whatsapp/core/widgets/empty_state_widget.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:intl/intl.dart';

class CreateScheduleBody extends StatefulWidget {
  const CreateScheduleBody({super.key});

  @override
  State<CreateScheduleBody> createState() => _CreateScheduleBodyState();
}

class _CreateScheduleBodyState extends State<CreateScheduleBody> {
  final TextEditingController _doctorSearchController = TextEditingController();
  String? _selectedHallName;

  late String _mode;

  @override
  void initState() {
    super.initState();
    final storedMode =
        GetStoragePrefs.read<String>(AppConstants.facultyMode) ??
        AppConstants.studyMode;
    _mode = storedMode;
    if (storedMode == AppConstants.examMode ||
        storedMode.toLowerCase().contains('exam')) {
      context.read<CreateScheduleCubit>().updateType(3);
    } else {
      context.read<CreateScheduleCubit>().updateType(0);
    }
    _loadFirstPage();
  }

  void _loadFirstPage() {
    final facultyId = GetStoragePrefs.read<int>(AppConstants.facultyId) ?? 0;
    context.read<CollegeHallsCubit>().getCollegeHallsWithFilters(
      queryParams: {'Primary': true, 'facultyId': facultyId},
      pageNumber: 1,
      pageSize: 10,
    );
    context.read<FacultyManagementCubit>().fetchLevels();
    context.read<FacultyManagementCubit>().fetchInstructors();
    context.read<FacultyManagementCubit>().fetchDepartments();
    context.read<CreateScheduleCubit>().fetchSlots();
  }

  @override
  void dispose() {
    _doctorSearchController.dispose();
    super.dispose();
  }

  bool _requiresFullAcademicFields(int reservationType) =>
      reservationType == 0 || reservationType == 1;

  bool _requiresInstructorOnly(int reservationType) =>
      reservationType == 2 || reservationType == 4 || reservationType == 3;

  bool _showsInstructorField(int reservationType) =>
      _requiresFullAcademicFields(reservationType) ||
      _requiresInstructorOnly(reservationType);

  bool _showsAcademicInfo(int reservationType) =>
      _requiresFullAcademicFields(reservationType) ||
      _requiresInstructorOnly(reservationType);

  bool _showsClassificationFields(int reservationType) =>
      _requiresFullAcademicFields(reservationType) ||
      _requiresInstructorOnly(reservationType);

  String _reservationTypeLabel(
    BuildContext context,
    AppLocalizations l10n,
    int reservationType,
  ) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    switch (reservationType) {
      case 0:
        return isArabic ? 'معمل' : 'Lab';
      case 1:
        return l10n.lecture;
      case 2:
        return isArabic ? 'إرشاد أكاديمي' : 'Academic Advising';
      case 3:
        return isArabic ? 'الجودة' : 'Quality';
      case 4:
        return isArabic ? 'ساعات مكتبية' : 'Office Hours';
      case 5:
        return isArabic ? 'حجز حر' : 'Free';
      case 6:
        return isArabic ? 'أخرى' : 'Other';
      default:
        return '--';
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF12527F);
    const backgroundGray = Color(0xFFF8FAFC);

    return BlocBuilder<FacultyManagementCubit, FacultyManagementState>(
      builder: (context, facultyState) {
        return BlocBuilder<CreateScheduleCubit, CreateScheduleState>(
          builder: (context, state) {
            final l10n = AppLocalizations.of(context)!;
            final selectedLevel =
                state.levelId != null
                    ? facultyState.levels.firstWhere(
                      (l) => l.id == state.levelId,
                      orElse: () => facultyState.levels.first,
                    )
                    : null;
            final isExamMode =
                _mode == AppConstants.examMode ||
                _mode.toLowerCase().contains('exam');
            final needsLevel =
                isExamMode || _requiresFullAcademicFields(state.reservationType);
            final canContinue = !needsLevel || state.levelId != null;

            return Scaffold(
              backgroundColor: backgroundGray,
              body: BlocListener<CreateScheduleCubit, CreateScheduleState>(
                listener: (context, state) {
                  if (state.status == CreateScheduleStatus.success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.scheduleCreatedSuccessfully),
                        backgroundColor: Colors.green,
                      ),
                    );
                  } else if (state.status == CreateScheduleStatus.failure) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          state.errorMessage ?? 'An error occurred',
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                child: CustomScrollView(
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
                            Positioned(
                              bottom: -30.h,
                              left: 60.w,
                              child: Container(
                                width: 140.r,
                                height: 140.r,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withOpacity(0.02),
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
                                    border: Border.all(
                                      color: Colors.white24,
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.15),
                                        blurRadius: 20,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.calendar_today_rounded,
                                    color: Colors.white,
                                    size: 32.sp,
                                  ),
                                ),
                                28.w.pw,
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.createSchedule,
                                      style: GoogleFonts.cairo(
                                        fontSize: 36.sp,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                        height: 1.1,
                                      ),
                                    ),
                                    4.h.ph,
                                    Text(
                                      l10n.createNewSchedulesForFacultyHallsAndClas,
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

                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 40.w,
                          vertical: 40.h,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Left Column: The Form
                            Expanded(
                              flex: 3,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildSectionCard(
                                    title: l10n.type,
                                    icon: Icons.category_rounded,
                                    child: _buildTypeDropdown(
                                      context,
                                      l10n,
                                      state,
                                    ),
                                  ),

                                  if (needsLevel) ...[
                                    32.h.ph,
                                  // Step 1: Level Selection
                                  _buildSectionCard(
                                    title: l10n.level,
                                    icon: Icons.layers_rounded,
                                    child: _buildLevelPicker(
                                      context,
                                      facultyState,
                                      state,
                                      primaryBlue,
                                    ),
                                  ),
                                  ],

                                  if (facultyState.isLoading &&
                                      facultyState.levels.isEmpty &&
                                      needsLevel) ...[
                                    40.h.ph,
                                    const Center(
                                      child: CircularProgressIndicator(
                                        color: primaryBlue,
                                      ),
                                    ),
                                  ] else if (facultyState.levels.isEmpty &&
                                      needsLevel) ...[
                                    24.h.ph,
                                    EmptyStateWidget(
                                      title: l10n.noLevelsAddedYet,
                                      description: l10n.startByAddingFirstLevel,
                                      icon: Icons.layers_clear_outlined,
                                      onRetry:
                                          () => _showAddLevelDialog(context),
                                      retryText: l10n.addLevel,
                                    ),
                                  ] else if (canContinue) ...[
                                    if (_showsAcademicInfo(state.reservationType) ||
                                        isExamMode) ...[
                                      32.h.ph,
                                    // Step 2: Course Information
                                    _buildSectionCard(
                                      title: l10n.courseInformation,
                                      icon: Icons.school_rounded,
                                      child: Column(
                                        children: [
                                          Row(
                                            children: [
                                          if (_showsInstructorField(state.reservationType) &&
                                              !isExamMode) ...[
                                            Expanded(
                                              child: _buildDropdownWithAdd<
                                                DoctorModel
                                              >(
                                                label: l10n.doctorName,
                                                hint: l10n.enterDoctorName,
                                                value:
                                                    facultyState.doctors.any(
                                                          (d) =>
                                                              d.id ==
                                                              state
                                                                  .instructorId,
                                                        )
                                                        ? facultyState.doctors
                                                            .firstWhere(
                                                              (d) =>
                                                                  d.id ==
                                                                  state
                                                                      .instructorId,
                                                            )
                                                        : null,
                                                items: facultyState.doctors,
                                                itemLabel: (d) => d.name,
                                                onChanged:
                                                    (val) => context
                                                        .read<
                                                          CreateScheduleCubit
                                                        >()
                                                        .updateInstructorId(
                                                          val!.id,
                                                        ),
                                                onAdd:
                                                    () => _showQuickAddDoctor(
                                                      context,
                                                    ),
                                                searchController:
                                                    _doctorSearchController,
                                              ),
                                            ),
                                            24.w.pw,
                                          ],
                                          if (_requiresFullAcademicFields(
                                                state.reservationType,
                                              ) ||
                                              isExamMode)
                                          Expanded(
                                            child: _buildDropdownWithAdd<
                                              SubjectModel
                                            >(
                                              label: l10n.courseName,
                                              hint: l10n.enterCourseName,
                                              value:
                                                  selectedLevel?.subjects.any(
                                                            (s) =>
                                                                s.id ==
                                                                state.courseId,
                                                          ) ??
                                                          false
                                                      ? selectedLevel?.subjects
                                                          .firstWhere(
                                                            (s) =>
                                                                s.id ==
                                                                state.courseId,
                                                          )
                                                      : null,
                                              items:
                                                  selectedLevel?.subjects ?? [],
                                              itemLabel: (s) => s.name,
                                              onChanged:
                                                  (val) => context
                                                      .read<
                                                        CreateScheduleCubit
                                                      >()
                                                      .updateCourseId(val!.id),
                                              onAdd:
                                                  () => _showQuickAddSubject(
                                                    context,
                                                    state.levelId!,
                                                  ),
                                            ),
                                          ),
                                            ],
                                          ),
                                          if (_requiresFullAcademicFields(
                                            state.reservationType,
                                          )) ...[
                                            24.h.ph,
                                            _buildNumberOfStudentsField(
                                              context,
                                              l10n,
                                              state,
                                              primaryBlue,
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    ],

                                    32.h.ph,
                                    // Step 3: Logistics
                                    _buildSectionCard(
                                      title: l10n.logisticsDetails,
                                      icon: Icons.location_on_rounded,
                                      child: Column(
                                        children: [
                                          _buildHallSelector(
                                            context,
                                            l10n,
                                            state,
                                          ),
                                          if (_mode == AppConstants.examMode ||
                                              _mode.toLowerCase().contains(
                                                'exam',
                                              )) ...[
                                            24.h.ph,
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: _buildDatePickerField(
                                                    context,
                                                    l10n,
                                                    state,
                                                    primaryBlue,
                                                  ),
                                                ),
                                                24.w.pw,
                                                Expanded(
                                                  child:
                                                      _buildRegisteredStudentsField(
                                                        context,
                                                        l10n,
                                                        state,
                                                        primaryBlue,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ],
                                          24.h.ph,
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Expanded(
                                                flex: 2,
                                                child: _buildDayChips(
                                                  context,
                                                  primaryBlue,
                                                ),
                                              ),
                                              32.w.pw,
                                              Expanded(
                                                flex: 3,
                                                child:
                                                    (_mode ==
                                                                AppConstants
                                                                    .examMode ||
                                                            _mode
                                                                .toLowerCase()
                                                                .contains(
                                                                  'exam',
                                                                ))
                                                        ? _buildManualTimeInputs(
                                                          context,
                                                          l10n,
                                                          state,
                                                          primaryBlue,
                                                        )
                                                        : _buildTimeSlotPickers(
                                                          context,
                                                          l10n,
                                                          state,
                                                          primaryBlue,
                                                        ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),

                                    if (_showsClassificationFields(
                                      state.reservationType,
                                    )) ...[
                                      32.h.ph,
                                    // Step 4: Groups & Classification
                                    _buildSectionCard(
                                      title: l10n.groupsAndClassification,
                                      icon: Icons.groups_rounded,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          if (_requiresFullAcademicFields(
                                            state.reservationType,
                                          )) ...[
                                            _buildGroupChips(
                                              context,
                                              l10n,
                                              selectedLevel,
                                              primaryBlue,
                                            ),
                                            32.h.ph,
                                            Divider(
                                              color: Colors.grey[200],
                                              thickness: 1,
                                            ),
                                            24.h.ph,
                                          ],
                                          _buildDepartmentChips(
                                            context,
                                            l10n,
                                            facultyState,
                                            primaryBlue,
                                          ),
                                        ],
                                      ),
                                    ),
                                    ],

                                    48.h.ph,
                                    _buildSubmitButton(
                                      context,
                                      l10n,
                                      state,
                                      primaryBlue,
                                    ),
                                  ] else ...[
                                    32.h.ph,
                                    _buildEmptyStepPlaceholder(
                                      l10n.chooseLevelToContinue,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            32.w.pw,
                            // Right Column: Summary/Preview
                            Expanded(
                              flex: 1,
                              child: _buildSummarySidebar(
                                context,
                                l10n,
                                state,
                                facultyState,
                                selectedLevel,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(32.r),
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
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.r),
                decoration: BoxDecoration(
                  color: const Color(0xFF12527F).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(icon, color: const Color(0xFF12527F), size: 20.sp),
              ),
              16.w.pw,
              Text(
                title,
                style: GoogleFonts.cairo(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          24.h.ph,
          child,
        ],
      ),
    );
  }

  Widget _buildLevelPicker(
    BuildContext context,
    FacultyManagementState facultyState,
    CreateScheduleState state,
    Color color,
  ) {
    return Wrap(
      spacing: 12.w,
      runSpacing: 12.h,
      children:
          facultyState.levels.map((level) {
            final isSelected = state.levelId == level.id;
            return ChoiceChip(
              label: Text(
                level.name,
                style: GoogleFonts.cairo(
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  fontSize: 14.sp,
                ),
              ),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  context.read<CreateScheduleCubit>().updateLevel(level.id);
                  context.read<FacultyManagementCubit>().fetchCourses(level.id);
                  context.read<FacultyManagementCubit>().fetchGroups(level.id);
                }
              },
              selectedColor: const Color(0xFF12527F),
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF64748B),
              ),
              backgroundColor: const Color(0xFFF8FAFC),
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
                side: BorderSide(
                  color:
                      isSelected
                          ? const Color(0xFF12527F)
                          : const Color(0xFFE2E8F0),
                ),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildDropdownWithAdd<T>({
    required String label,
    required String hint,
    required T? value,
    required List<T> items,
    required String Function(T) itemLabel,
    required ValueChanged<T?> onChanged,
    required VoidCallback onAdd,
    TextEditingController? searchController,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF64748B),
          ),
        ),
        8.h.ph,
        Row(
          children: [
            Expanded(
              child: DropdownButtonHideUnderline(
                child: DropdownButton2<T>(
                  isExpanded: true,
                  hint: Text(
                    items.isEmpty ? 'No items' : hint,
                    style: GoogleFonts.cairo(
                      fontSize: 14.sp,
                      color: Colors.grey,
                    ),
                  ),
                  items:
                      items
                          .map(
                            (T item) => DropdownMenuItem<T>(
                              value: item,
                              child: Text(
                                itemLabel(item),
                                style: GoogleFonts.cairo(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF1E293B),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                  value: value,
                  onChanged: items.isEmpty ? null : onChanged,
                  buttonStyleData: ButtonStyleData(
                    height: 56.h,
                    padding: EdgeInsets.only(left: 14.w, right: 14.w),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      color: const Color(0xFFF8FAFC),
                    ),
                  ),
                  iconStyleData: const IconStyleData(
                    icon: Icon(Icons.keyboard_arrow_down_rounded),
                    iconSize: 24,
                    iconEnabledColor: Color(0xFF64748B),
                  ),
                  dropdownStyleData: DropdownStyleData(
                    maxHeight: 300.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16.r),
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    offset: const Offset(0, -4),
                    scrollbarTheme: ScrollbarThemeData(
                      radius: Radius.circular(40.r),
                      thickness: WidgetStateProperty.all(6),
                      thumbVisibility: WidgetStateProperty.all(true),
                    ),
                  ),
                  menuItemStyleData: MenuItemStyleData(
                    height: 48.h,
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                  ),
                  dropdownSearchData:
                      searchController != null
                          ? DropdownSearchData<T>(
                            searchController: searchController,
                            searchInnerWidgetHeight: 64.h,
                            searchInnerWidget: Container(
                              height: 64.h,
                              padding: EdgeInsets.fromLTRB(
                                16.w,
                                12.h,
                                16.w,
                                8.h,
                              ),
                              child: TextFormField(
                                expands: true,
                                maxLines: null,
                                controller: searchController,
                                style: GoogleFonts.cairo(fontSize: 14.sp),
                                decoration: InputDecoration(
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 8.h,
                                  ),
                                  hintText: 'Search...',
                                  hintStyle: GoogleFonts.cairo(fontSize: 12.sp),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.search,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),
                            searchMatchFn: (item, searchValue) {
                              return itemLabel(item.value as T)
                                  .toLowerCase()
                                  .contains(searchValue.toLowerCase());
                            },
                          )
                          : null,
                  onMenuStateChange: (isOpen) {
                    if (!isOpen && searchController != null) {
                      searchController.clear();
                    }
                  },
                ),
              ),
            ),
            12.w.pw,
            IconButton.filled(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xFF12527F).withOpacity(0.1),
                foregroundColor: const Color(0xFF12527F),
                fixedSize: Size(56.h, 56.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHallSelector(
    BuildContext context,
    AppLocalizations l10n,
    CreateScheduleState scheduleState,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.selectHall,
          style: GoogleFonts.cairo(
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF64748B),
          ),
        ),
        12.h.ph,
        BlocBuilder<CollegeHallsCubit, CollegeHallsState>(
          builder: (context, hallState) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () async {
                    final facultyId =
                        GetStoragePrefs.read<int>(AppConstants.facultyId) ?? 0;
                    context
                        .read<CollegeHallsCubit>()
                        .getCollegeHallsWithFilters(
                          queryParams: {
                            'Primary': true,
                            'facultyId': facultyId,
                          },
                          pageNumber: 1,
                          pageSize: 10,
                        );

                    await showDialog(
                      context: context,
                      builder:
                          (ctx) => MultiBlocProvider(
                            providers: [
                              BlocProvider.value(
                                value: context.read<CollegeHallsCubit>(),
                              ),
                              BlocProvider.value(
                                value: context.read<CreateScheduleCubit>(),
                              ),
                            ],
                            child: _HallSelectionDialog(mode: _mode),
                          ),
                    );
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 16.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          scheduleState.selectedHallIds.isEmpty
                              ? l10n.selectHall
                              : 'تم اختيار ${scheduleState.selectedHallIds.length} قاعات',
                          style: GoogleFonts.cairo(
                            color:
                                scheduleState.selectedHallIds.isNotEmpty
                                    ? const Color(0xFF1E293B)
                                    : Colors.grey,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Icon(
                          Icons.add_circle_outline_rounded,
                          color: Color(0xFF12527F),
                        ),
                      ],
                    ),
                  ),
                ),
                if (scheduleState.selectedHallNames.isNotEmpty) ...[
                  12.h.ph,
                  Wrap(
                    spacing: 8.w,
                    runSpacing: 8.h,
                    children:
                        scheduleState.selectedHallNames.asMap().entries.map((
                          entry,
                        ) {
                          final index = entry.key;
                          final name = entry.value;
                          final id = scheduleState.selectedHallIds[index];
                          return Chip(
                            label: Text(
                              name,
                              style: GoogleFonts.cairo(
                                fontSize: 12.sp,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            backgroundColor: const Color(0xFF12527F),
                            deleteIcon: const Icon(
                              Icons.close,
                              size: 14,
                              color: Colors.white,
                            ),
                            onDeleted:
                                () => context
                                    .read<CreateScheduleCubit>()
                                    .toggleHallSelection(id, name),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                          );
                        }).toList(),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildDayChips(BuildContext context, Color primaryColor) {
    final l10n = AppLocalizations.of(context)!;
    final days = [
      DayModel(id: 1, name: l10n.saturday),
      DayModel(id: 2, name: l10n.sunday),
      DayModel(id: 3, name: l10n.monday),
      DayModel(id: 4, name: l10n.tuesday),
      DayModel(id: 5, name: l10n.wednesday),
      DayModel(id: 6, name: l10n.thursday),
      DayModel(id: 7, name: l10n.friday),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.selectDay,
          style: GoogleFonts.cairo(
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF64748B),
          ),
        ),
        12.h.ph,
        BlocBuilder<CreateScheduleCubit, CreateScheduleState>(
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12.w,
                  runSpacing: 12.h,
                  children:
                      days.map((day) {
                        final isSelected = state.dayId == day.id;
                        return ChoiceChip(
                          label: Text(
                            day.name,
                            style: GoogleFonts.cairo(
                              fontWeight:
                                  isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                            ),
                          ),
                          selected: isSelected,
                          onSelected:
                              state.customDate != null
                                  ? null
                                  : (_) => context
                                      .read<CreateScheduleCubit>()
                                      .updateDayId(day.id),
                          selectedColor: const Color(0xFF12527F),
                          labelStyle: TextStyle(
                            color:
                                isSelected
                                    ? Colors.white
                                    : const Color(0xFF64748B),
                          ),
                          backgroundColor: const Color(0xFFF8FAFC),
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 8.h,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                            side: BorderSide(
                              color:
                                  isSelected
                                      ? const Color(0xFF12527F)
                                      : const Color(0xFFE2E8F0),
                            ),
                          ),
                        );
                      }).toList(),
                ),
                if (state.customDate != null) ...[
                  8.h.ph,
                  Text(
                    'تم تحديد اليوم تلقائياً بناءً على التاريخ المختار',
                    style: GoogleFonts.cairo(
                      fontSize: 12.sp,
                      color: const Color(0xFF12527F),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildTimeSlotPickers(
    BuildContext context,
    AppLocalizations l10n,
    CreateScheduleState state,
    Color color,
  ) {
    return Row(
      children: [
        Expanded(
          child: _buildModelDropdown<TimeSlotModel>(
            label: l10n.startSlot,
            value:
                state.slots.any((s) => s.id == state.startTimeSlotId)
                    ? state.slots.firstWhere(
                      (s) => s.id == state.startTimeSlotId,
                    )
                    : null,
            items: state.slots,
            itemLabel: (s) => s.startTimeFormatted,
            onChanged:
                (val) => context.read<CreateScheduleCubit>().updateStartSlotId(
                  val!.id,
                ),
            hint: l10n.chooseTimeSlot,
          ),
        ),
        20.w.pw,
        Expanded(
          child: _buildSimpleDropdown(
            label: l10n.durationSlots,
            value: state.duration?.toString(),
            items: List.generate(8, (i) => (i + 1).toString()),
            onChanged:
                (val) => context.read<CreateScheduleCubit>().updateDuration(
                  int.parse(val!),
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildManualTimeInputs(
    BuildContext context,
    AppLocalizations l10n,
    CreateScheduleState state,
    Color color,
  ) {
    return Row(
      children: [
        Expanded(
          child: _buildTimeInputField(
            label: 'وقت البدء',
            value: state.customStartTime,
            onTap: () async {
              final time = await showTimePicker(
                context: context,
                initialTime: TimeOfDay.now(),
              );
              if (time != null && context.mounted) {
                final formattedTime =
                    '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:00';
                context.read<CreateScheduleCubit>().updateCustomStartTime(
                  formattedTime,
                );
              }
            },
          ),
        ),
        20.w.pw,
        Expanded(
          child: _buildTimeInputField(
            label: 'وقت الانتهاء',
            value: state.customEndTime,
            onTap: () async {
              final time = await showTimePicker(
                context: context,
                initialTime: TimeOfDay.now(),
              );
              if (time != null && context.mounted) {
                final formattedTime =
                    '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:00';
                context.read<CreateScheduleCubit>().updateCustomEndTime(
                  formattedTime,
                );
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTimeInputField({
    required String label,
    required String? value,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF64748B),
          ),
        ),
        8.h.ph,
        InkWell(
          onTap: onTap,
          child: Container(
            height: 56.h,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              color: const Color(0xFFF8FAFC),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  value ?? 'اختر الوقت',
                  style: GoogleFonts.cairo(
                    fontSize: 14.sp,
                    color:
                        value != null ? const Color(0xFF1E293B) : Colors.grey,
                  ),
                ),
                const Icon(
                  Icons.access_time_rounded,
                  color: Color(0xFF64748B),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildModelDropdown<T>({
    required String label,
    required T? value,
    required List<T> items,
    required String Function(T) itemLabel,
    required String hint,
    required ValueChanged<T?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF64748B),
            ),
          ),
          8.h.ph,
        ],
        DropdownButtonHideUnderline(
          child: DropdownButton2<T>(
            isExpanded: true,
            hint: Text(
              hint,
              style: GoogleFonts.cairo(fontSize: 14.sp, color: Colors.grey),
            ),
            items:
                items
                    .map(
                      (T item) => DropdownMenuItem<T>(
                        value: item,
                        child: Text(
                          itemLabel(item),
                          style: GoogleFonts.cairo(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF1E293B),
                          ),
                        ),
                      ),
                    )
                    .toList(),
            value: value,
            onChanged: onChanged,
            buttonStyleData: ButtonStyleData(
              height: 56.h,
              padding: EdgeInsets.only(left: 14.w, right: 14.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                color: const Color(0xFFF8FAFC),
              ),
            ),
            iconStyleData: const IconStyleData(
              icon: Icon(Icons.keyboard_arrow_down_rounded),
              iconSize: 24,
              iconEnabledColor: Color(0xFF64748B),
            ),
            dropdownStyleData: DropdownStyleData(
              maxHeight: 300.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              offset: const Offset(0, -4),
            ),
            menuItemStyleData: MenuItemStyleData(
              height: 48.h,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSimpleDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF64748B),
          ),
        ),
        8.h.ph,
        DropdownButtonHideUnderline(
          child: DropdownButton2<String>(
            isExpanded: true,
            items:
                items
                    .map(
                      (String item) => DropdownMenuItem<String>(
                        value: item,
                        child: Text(
                          item,
                          style: GoogleFonts.cairo(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF1E293B),
                          ),
                        ),
                      ),
                    )
                    .toList(),
            value: value,
            onChanged: onChanged,
            buttonStyleData: ButtonStyleData(
              height: 56.h,
              padding: EdgeInsets.only(left: 14.w, right: 14.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                color: const Color(0xFFF8FAFC),
              ),
            ),
            iconStyleData: const IconStyleData(
              icon: Icon(Icons.keyboard_arrow_down_rounded),
              iconSize: 24,
              iconEnabledColor: Color(0xFF64748B),
            ),
            dropdownStyleData: DropdownStyleData(
              maxHeight: 300.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              offset: const Offset(0, -4),
            ),
            menuItemStyleData: MenuItemStyleData(
              height: 48.h,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRegisteredStudentsField(
    BuildContext context,
    AppLocalizations l10n,
    CreateScheduleState state,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'عدد مسجلين المقرر',
          style: GoogleFonts.cairo(
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF64748B),
          ),
        ),
        8.h.ph,
        TextField(
          onChanged: (val) {
            final count = int.tryParse(val);
            if (count != null) {
              context.read<CreateScheduleCubit>().updateRegisteredStudentsCount(
                count,
              );
            }
          },
          keyboardType: TextInputType.number,
          style: GoogleFonts.cairo(fontSize: 14.sp),
          decoration: InputDecoration(
            hintText: 'أدخل عدد الطلاب',
            hintStyle: GoogleFonts.cairo(fontSize: 14.sp, color: Colors.grey),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16.w,
              vertical: 16.h,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNumberOfStudentsField(
    BuildContext context,
    AppLocalizations l10n,
    CreateScheduleState state,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.expectedStudentCount,
          style: GoogleFonts.cairo(
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF64748B),
          ),
        ),
        8.h.ph,
        TextField(
          onChanged: (val) {
            final count = int.tryParse(val);
            if (count != null) {
              context.read<CreateScheduleCubit>().updateNumberOfStudents(count);
            }
          },
          keyboardType: TextInputType.number,
          style: GoogleFonts.cairo(fontSize: 14.sp),
          decoration: InputDecoration(
            hintText: l10n.enterStudentCount,
            hintStyle: GoogleFonts.cairo(fontSize: 14.sp, color: Colors.grey),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16.w,
              vertical: 16.h,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDatePickerField(
    BuildContext context,
    AppLocalizations l10n,
    CreateScheduleState state,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'تاريخ الامتحان',
          style: GoogleFonts.cairo(
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF64748B),
          ),
        ),
        8.h.ph,
        InkWell(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365)),
            );
            if (date != null && context.mounted) {
              context.read<CreateScheduleCubit>().updateCustomDate(
                date.toIso8601String(),
              );
            }
          },
          child: Container(
            height: 56.h,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              color: const Color(0xFFF8FAFC),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  state.customDate != null
                      ? DateFormat(
                        'yyyy-MM-dd',
                      ).format(DateTime.parse(state.customDate!))
                      : 'اختر التاريخ',
                  style: GoogleFonts.cairo(
                    fontSize: 14.sp,
                    color:
                        state.customDate != null
                            ? const Color(0xFF1E293B)
                            : Colors.grey,
                  ),
                ),
                const Icon(
                  Icons.calendar_month_rounded,
                  color: Color(0xFF64748B),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGroupChips(
    BuildContext context,
    AppLocalizations l10n,
    LevelModel? selectedLevel,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.groups,
              style: GoogleFonts.cairo(
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF64748B),
              ),
            ),
            if (selectedLevel != null)
              IconButton(
                onPressed: () => _showQuickAddGroup(context, selectedLevel.id),
                icon: const Icon(
                  Icons.add_circle_outline_rounded,
                  color: Color(0xFF12527F),
                ),
              ),
          ],
        ),
        12.h.ph,
        BlocBuilder<CreateScheduleCubit, CreateScheduleState>(
          builder: (context, state) {
            final groups = selectedLevel?.groups ?? [];
            if (groups.isEmpty) {
              return Container(
                padding: EdgeInsets.all(20.r),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: const Color(0xFFE2E8F0),
                    style: BorderStyle.solid,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: const Color(0xFF64748B),
                      size: 20.sp,
                    ),
                    12.w.pw,
                    Expanded(
                      child: Text(
                        l10n.noGroupsFound,
                        style: GoogleFonts.cairo(
                          color: const Color(0xFF64748B),
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed:
                          selectedLevel != null
                              ? () =>
                                  _showQuickAddGroup(context, selectedLevel.id)
                              : null,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(
                        l10n.add,
                        style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              );
            }
            return Wrap(
              spacing: 12.w,
              runSpacing: 12.h,
              children:
                  groups.map((g) {
                    final isSelected = state.selectedGroupIds.contains(g.id);
                    return FilterChip(
                      label: Text(
                        g.name,
                        style: GoogleFonts.cairo(
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w600,
                        ),
                      ),
                      selected: isSelected,
                      onSelected:
                          (_) => context
                              .read<CreateScheduleCubit>()
                              .toggleGroup(g.id),
                      selectedColor: const Color(0xFF12527F).withOpacity(0.1),
                      checkmarkColor: const Color(0xFF12527F),
                      labelStyle: TextStyle(
                        color:
                            isSelected
                                ? const Color(0xFF12527F)
                                : const Color(0xFF64748B),
                      ),
                      backgroundColor: const Color(0xFFF8FAFC),
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 8.h,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                        side: BorderSide(
                          color:
                              isSelected
                                  ? const Color(0xFF12527F)
                                  : const Color(0xFFE2E8F0),
                        ),
                      ),
                    );
                  }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildTypeDropdown(
    BuildContext context,
    AppLocalizations l10n,
    CreateScheduleState state,
  ) {
    final mode =
        GetStoragePrefs.read<String>(AppConstants.facultyMode) ??
        AppConstants.studyMode;

    final List<Map<String, dynamic>> types;
    if (mode == AppConstants.studyMode) {
      types = [
        {'id': 0, 'label': _reservationTypeLabel(context, l10n, 0)},
        {'id': 1, 'label': _reservationTypeLabel(context, l10n, 1)},
        {'id': 2, 'label': _reservationTypeLabel(context, l10n, 2)},
        {'id': 3, 'label': _reservationTypeLabel(context, l10n, 3)},
        {'id': 4, 'label': _reservationTypeLabel(context, l10n, 4)},
        {'id': 5, 'label': _reservationTypeLabel(context, l10n, 5)},
        {'id': 6, 'label': _reservationTypeLabel(context, l10n, 6)},
      ];
    } else {
      types = [
        {'id': 3, 'label': l10n.midterm},
        {'id': 4, 'label': l10n.finalExam},
      ];
    }

    return _buildModelDropdown<Map<String, dynamic>>(
      label: l10n.type,
      value:
          types.any((t) => t['id'] == state.reservationType)
              ? types.firstWhere((t) => t['id'] == state.reservationType)
              : types.first,
      items: types,
      itemLabel: (t) => t['label'] as String,
      onChanged:
          (val) =>
              context.read<CreateScheduleCubit>().updateType(val!['id'] as int),
      hint: l10n.type,
    );
  }

  Widget _buildDepartmentChips(
    BuildContext context,
    AppLocalizations l10n,
    FacultyManagementState facultyState,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.department,
              style: GoogleFonts.cairo(
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF64748B),
              ),
            ),
            IconButton(
              onPressed: () => _showQuickAddDepartment(context),
              icon: const Icon(
                Icons.add_circle_outline_rounded,
                color: Color(0xFF12527F),
              ),
            ),
          ],
        ),
        12.h.ph,
        BlocBuilder<CreateScheduleCubit, CreateScheduleState>(
          builder: (context, state) {
            return Wrap(
              spacing: 12.w,
              runSpacing: 12.h,
              children:
                  facultyState.departments.map((dept) {
                    final isSelected = state.selectedDepartmentIds.contains(
                      dept.id,
                    );
                    return FilterChip(
                      label: Text(
                        dept.name,
                        style: GoogleFonts.cairo(
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w600,
                        ),
                      ),
                      selected: isSelected,
                      onSelected:
                          (_) => context
                              .read<CreateScheduleCubit>()
                              .toggleDepartment(dept.id),
                      selectedColor: const Color(0xFF12527F).withOpacity(0.1),
                      checkmarkColor: const Color(0xFF12527F),
                      labelStyle: TextStyle(
                        color:
                            isSelected
                                ? const Color(0xFF12527F)
                                : const Color(0xFF64748B),
                      ),
                      backgroundColor: const Color(0xFFF8FAFC),
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 8.h,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                        side: BorderSide(
                          color:
                              isSelected
                                  ? const Color(0xFF12527F)
                                  : const Color(0xFFE2E8F0),
                        ),
                      ),
                    );
                  }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSubmitButton(
    BuildContext context,
    AppLocalizations l10n,
    CreateScheduleState state,
    Color color,
  ) {
    final isLoading = state.status == CreateScheduleStatus.loading;

    return Container(
      width: double.infinity,
      height: 64.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        gradient: const LinearGradient(
          colors: [Color(0xFF12527F), Color(0xFF2C6D9E)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF12527F).withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed:
            isLoading
                ? null
                : () => context.read<CreateScheduleCubit>().createSchedule(),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
        ),
        child:
            isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.save_rounded, color: Colors.white, size: 22.sp),
                    16.w.pw,
                    Text(
                      l10n.createSchedule,
                      style: GoogleFonts.cairo(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
      ),
    );
  }

  Widget _buildEmptyStepPlaceholder(String message) {
    return Center(
      child: Column(
        children: [
          Icon(Icons.touch_app_outlined, size: 48.sp, color: Colors.grey[400]),
          16.h.ph,
          Text(
            message,
            style: GoogleFonts.cairo(
              fontSize: 16.sp,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // --- Dialogs & Quick Adds ---
  void _showAddLevelDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(
              l10n.addLevel,
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            ),
            content: TextField(
              controller: controller,
              decoration: InputDecoration(hintText: l10n.levelName),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.cancel),
              ),
              ElevatedButton(
                onPressed: () {
                  if (controller.text.isNotEmpty) {
                    final facultyId =
                        GetStoragePrefs.read<int>(AppConstants.facultyId) ?? 0;
                    context.read<FacultyManagementCubit>().addLevel(
                      controller.text,
                      facultyId,
                    );
                    Navigator.pop(ctx);
                  }
                },
                child: Text(l10n.add),
              ),
            ],
          ),
    );
  }

  void _showQuickAddDoctor(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController();
    final facultyId = GetStoragePrefs.read<int>(AppConstants.facultyId) ?? 0;

    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(
              l10n.addNewMember,
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            ),
            content: TextField(
              controller: nameController,
              decoration: InputDecoration(hintText: l10n.doctorName),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.cancel),
              ),
              ElevatedButton(
                onPressed: () {
                  if (nameController.text.isNotEmpty) {
                    context.read<FacultyManagementCubit>().addDoctor(
                      nameController.text,
                      facultyId,
                    );
                    Navigator.pop(ctx);
                  }
                },
                child: Text(l10n.add),
              ),
            ],
          ),
    );
  }

  void _showQuickAddSubject(BuildContext context, int levelId) {
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(
              l10n.addSubject,
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            ),
            content: TextField(
              controller: nameController,
              decoration: InputDecoration(hintText: l10n.subjectName),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.cancel),
              ),
              ElevatedButton(
                onPressed: () {
                  if (nameController.text.isNotEmpty) {
                    context.read<FacultyManagementCubit>().addSubject(
                      levelId,
                      nameController.text,
                    );
                    Navigator.pop(ctx);
                  }
                },
                child: Text(l10n.add),
              ),
            ],
          ),
    );
  }

  void _showQuickAddGroup(BuildContext context, int levelId) {
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(
              l10n.addGroups,
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            ),
            content: TextField(
              controller: nameController,
              decoration: InputDecoration(hintText: '${l10n.groupName} (${l10n.section} 1)'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.cancel),
              ),
              ElevatedButton(
                onPressed: () {
                  if (nameController.text.isNotEmpty) {
                    context.read<FacultyManagementCubit>().addGroup(
                      levelId,
                      nameController.text,
                    );
                    Navigator.pop(ctx);
                  }
                },
                child: Text(l10n.add),
              ),
            ],
          ),
    );
  }

  void _showQuickAddDepartment(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<FacultyManagementCubit>();
    final nameController = TextEditingController();
    final facultyId = GetStoragePrefs.read<int>(AppConstants.facultyId) ?? 0;

    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(
              l10n.addDepartment,
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            ),
            content: TextField(
              controller: nameController,
              decoration: InputDecoration(hintText: l10n.departmentName),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.cancel),
              ),
              ElevatedButton(
                onPressed: () {
                  if (nameController.text.isNotEmpty) {
                    cubit.addDepartment(nameController.text, facultyId);
                    Navigator.pop(ctx);
                  }
                },
                child: Text(l10n.add),
              ),
            ],
          ),
    );
  }

  Widget _buildSummarySidebar(
    BuildContext context,
    AppLocalizations l10n,
    CreateScheduleState state,
    FacultyManagementState facultyState,
    LevelModel? selectedLevel,
  ) {
    final doctor =
        facultyState.doctors
            .where((d) => d.id == state.instructorId)
            .firstOrNull;
    final subject =
        selectedLevel?.subjects
            .where((s) => s.id == state.courseId)
            .firstOrNull;
    final day = state.dayId != null ? _getDayName(context, state.dayId!) : '--';
    final slot =
        state.slots.where((s) => s.id == state.startTimeSlotId).firstOrNull;

    return Container(
      height: 700.h,
      padding: EdgeInsets.all(28.r),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(28.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.15),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.r),
                decoration: BoxDecoration(
                  color: Colors.blue[400]!.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.assignment_rounded,
                  color: Colors.blue[400],
                  size: 20.sp,
                ),
              ),
              12.w.pw,
              Text(
                l10n.scheduleSummary,
                style: GoogleFonts.cairo(
                  color: Colors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Divider(color: Colors.white.withOpacity(0.1), height: 40.h),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                if (_requiresFullAcademicFields(state.reservationType) ||
                    _mode != AppConstants.studyMode)
                  _buildSummaryItem(l10n.level, selectedLevel?.name ?? '--'),
                if (_showsInstructorField(state.reservationType) &&
                    _mode == AppConstants.studyMode)
                  _buildSummaryItem(l10n.doctor, doctor?.name ?? '--'),
                if (_requiresFullAcademicFields(state.reservationType) ||
                    _mode != AppConstants.studyMode)
                  _buildSummaryItem(l10n.subject, subject?.name ?? '--'),
                _buildSummaryItem(l10n.day, day),
                if (state.customDate != null)
                  _buildSummaryItem(l10n.date, state.customDate!),
                if (state.registeredStudentsCount != null)
                  _buildSummaryItem(
                    l10n.registeredStudentsCount,
                    state.registeredStudentsCount.toString(),
                  ),
                if (state.numberOfStudents != null)
                  _buildSummaryItem(
                    l10n.expectedStudentCount,
                    state.numberOfStudents.toString(),
                  ),
                _buildSummaryItem(
                  l10n.halls,
                  state.selectedHallNames.isEmpty
                      ? '--'
                      : state.selectedHallNames.join(', '),
                ),
                _buildSummaryItem(
                  l10n.time,
                  state.customStartTime != null && state.customEndTime != null
                      ? '${state.customStartTime} - ${state.customEndTime}'
                      : slot?.startTimeFormatted ?? '--',
                ),
                if (state.customStartTime == null)
                  _buildSummaryItem(
                    l10n.duration,
                    state.duration != null ? '${state.duration} ${l10n.periods}' : '--',
                  ),
                _buildSummaryItem(
                  l10n.sessionType,
                  _mode == AppConstants.examMode
                      ? (state.reservationType == 3
                          ? l10n.midterm
                          : l10n.finalExam)
                      : _reservationTypeLabel(
                          context,
                          l10n,
                          state.reservationType,
                        ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: Colors.blue[200],
                  size: 20.sp,
                ),
                12.w.pw,
                Expanded(
                  child: Text(
                    l10n.reviewDataBeforeSave,
                    style: GoogleFonts.cairo(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 12.sp,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.cairo(
              color: Colors.white.withOpacity(0.5),
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
          4.h.ph,
          Text(
            value,
            style: GoogleFonts.cairo(
              color: Colors.white,
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  String _getDayName(BuildContext context, int id) {
    final l10n = AppLocalizations.of(context)!;
    switch (id) {
      case 1:
        return l10n.saturday;
      case 2:
        return l10n.sunday;
      case 3:
        return l10n.monday;
      case 4:
        return l10n.tuesday;
      case 5:
        return l10n.wednesday;
      case 6:
        return l10n.thursday;
      case 7:
        return l10n.friday;
      default:
        return '--';
    }
  }
}

class _HallSelectionDialog extends StatefulWidget {
  final String mode;
  const _HallSelectionDialog({required this.mode});
  @override
  State<_HallSelectionDialog> createState() => _HallSelectionDialogState();
}

class _HallSelectionDialogState extends State<_HallSelectionDialog> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearch(String val) {
    setState(() => _searchQuery = val);
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      final facultyId = GetStoragePrefs.read<int>(AppConstants.facultyId) ?? 0;
      if (val.isEmpty) {
        context.read<CollegeHallsCubit>().getCollegeHallsWithFilters(
          queryParams: {'Primary': true, 'facultyId': facultyId},
          pageNumber: 1,
          pageSize: 10,
        );
      } else {
        context.read<CollegeHallsCubit>().searchHalls(
          name: val,
          isPrimary: true,
          facultyId: facultyId,
        );
      }
    });
  }

  void _onScroll() {
    if (_searchQuery.isNotEmpty) return; // Don't paginate during search
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.9) {
      final cubit = context.read<CollegeHallsCubit>();
      final state = cubit.state;
      if (state is CollegeHallsPaginationSuccess &&
          state.hasNextPage &&
          !state.isLoadingMore) {
        final facultyId =
            GetStoragePrefs.read<int>(AppConstants.facultyId) ?? 0;
        cubit.getCollegeHallsWithFilters(
          queryParams: {'Primary': true, 'facultyId': facultyId},
          pageNumber: state.pageNumber + 1,
          pageSize: 10,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      child: Container(
        width: 400.w,
        padding: EdgeInsets.all(24.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.selectHall,
              style: GoogleFonts.cairo(
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF12527F),
              ),
            ),
            16.h.ph,
            TextField(
              controller: _searchController,
              onChanged: _onSearch,
              decoration: InputDecoration(
                hintText: l10n.searchByHallNameOrNumber,
                hintStyle: GoogleFonts.cairo(
                  fontSize: 14.sp,
                  color: Colors.grey,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: Color(0xFF12527F),
                ),
                suffixIcon:
                    _searchQuery.isNotEmpty
                        ? IconButton(
                          icon: const Icon(
                            Icons.clear_rounded,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            _onSearch('');
                          },
                        )
                        : null,
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 12.h,
                ),
              ),
            ),
            16.h.ph,
            Flexible(
              child: BlocBuilder<CollegeHallsCubit, CollegeHallsState>(
                builder: (context, state) {
                  List<CollegeHall> halls = [];
                  bool isLoadingMore = false;
                  if (state is CollegeHallsPaginationSuccess) {
                    halls = state.halls;
                    isLoadingMore = state.isLoadingMore;
                  } else if (state is CollegeHallsSuccess) {
                    halls = state.halls;
                  }

                  if (halls.isEmpty)
                    return Center(child: Text(l10n.noHallsFoundWithDot));

                  return ListView.separated(
                    shrinkWrap: true,
                    controller: _scrollController,
                    itemCount: halls.length + (isLoadingMore ? 1 : 0),
                    separatorBuilder: (ctx, i) => 12.h.ph,
                    itemBuilder: (ctx, i) {
                      if (i < halls.length) {
                        final hall = halls[i];
                        return BlocBuilder<
                          CreateScheduleCubit,
                          CreateScheduleState
                        >(
                          builder: (context, scheduleState) {
                            final isSelected = scheduleState.selectedHallIds
                                .contains(hall.id);
                            return Container(
                              decoration: BoxDecoration(
                                color:
                                    isSelected
                                        ? const Color(
                                          0xFF12527F,
                                        ).withOpacity(0.05)
                                        : const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(16.r),
                                border: Border.all(
                                  color:
                                      isSelected
                                          ? const Color(0xFF12527F)
                                          : const Color(0xFFE2E8F0),
                                  width: isSelected ? 1.5 : 1,
                                ),
                              ),
                              child: ListTile(
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 4.h,
                                ),
                                leading: Container(
                                  padding: EdgeInsets.all(10.r),
                                  decoration: BoxDecoration(
                                    color:
                                        isSelected
                                            ? const Color(0xFF12527F)
                                            : const Color(
                                              0xFF12527F,
                                            ).withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  child: Icon(
                                    Icons.room_rounded,
                                    color:
                                        isSelected
                                            ? Colors.white
                                            : const Color(0xFF12527F),
                                    size: 20.sp,
                                  ),
                                ),
                                title: Text(
                                  hall.number,
                                  style: GoogleFonts.cairo(
                                    fontWeight:
                                        isSelected
                                            ? FontWeight.w800
                                            : FontWeight.w700,
                                    color: const Color(0xFF1E293B),
                                  ),
                                ),
                                subtitle: Text(
                                  '${hall.hallTypeName} • سعة: ${widget.mode == AppConstants.examMode ? (hall.capacityOfExam ?? hall.capacityOfStudy) : hall.capacityOfStudy}',
                                  style: GoogleFonts.cairo(
                                    fontSize: 12.sp,
                                    color: const Color(0xFF64748B),
                                  ),
                                ),
                                trailing: Checkbox(
                                  value: isSelected,
                                  activeColor: const Color(0xFF12527F),
                                  onChanged:
                                      (_) => context
                                          .read<CreateScheduleCubit>()
                                          .toggleHallSelection(
                                            hall.id,
                                            hall.number,
                                          ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4.r),
                                  ),
                                ),
                                onTap:
                                    () => context
                                        .read<CreateScheduleCubit>()
                                        .toggleHallSelection(
                                          hall.id,
                                          hall.number,
                                        ),
                              ),
                            );
                          },
                        );
                      }
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(8.0),
                          child: CircularProgressIndicator(
                            color: Color(0xFF12527F),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            24.h.ph,
            SizedBox(
              width: double.infinity,
              height: 50.h,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF12527F),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  'تأكيد الاختيار',
                  style: GoogleFonts.cairo(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
