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

class CreateScheduleBody extends StatefulWidget {
  const CreateScheduleBody({super.key});

  @override
  State<CreateScheduleBody> createState() => _CreateScheduleBodyState();
}

class _CreateScheduleBodyState extends State<CreateScheduleBody> {
  @override
  void initState() {
    super.initState();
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
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF12527F);
    const backgroundGray = Color(0xFFF5F6F7);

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

            return Scaffold(
              backgroundColor: backgroundGray,
              body: BlocListener<CreateScheduleCubit, CreateScheduleState>(
                listener: (context, state) {
                  final l10n = AppLocalizations.of(context)!;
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
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: 24.w,
                    vertical: 16.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(l10n, primaryBlue),
                      SizedBox(height: 32.h),

                      _buildSectionCard(
                        title: l10n.level,
                        icon: Icons.layers_outlined,
                        child: _buildLevelPicker(
                          context,
                          facultyState,
                          state,
                          primaryBlue,
                        ),
                      ),

                      if (facultyState.isLoading &&
                          facultyState.levels.isEmpty) ...[
                        SizedBox(height: 40.h),
                        const Center(child: CircularProgressIndicator()),
                      ] else if (facultyState.levels.isEmpty) ...[
                        SizedBox(height: 24.h),
                        EmptyStateWidget(
                          title: l10n.noLevelsAddedYet,
                          description: l10n.startByAddingFirstLevel,
                          icon: Icons.layers_clear_outlined,
                          onRetry: () => _showAddLevelDialog(context),
                          retryText: l10n.addLevel,
                        ),
                      ] else if (state.levelId != null) ...[
                        SizedBox(height: 24.h),
                        _buildSectionCard(
                          title: l10n.courseInformation,
                          icon: Icons.school_outlined,
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildDropdownWithAdd<DoctorModel>(
                                      label: l10n.doctorName,
                                      hint: l10n.enterDoctorName,
                                      value:
                                          facultyState.doctors.any(
                                                (d) =>
                                                    d.id == state.instructorId,
                                              )
                                              ? facultyState.doctors.firstWhere(
                                                (d) =>
                                                    d.id == state.instructorId,
                                              )
                                              : null,
                                      items: facultyState.doctors,
                                      itemLabel: (d) => d.name,
                                      onChanged:
                                          (val) => context
                                              .read<CreateScheduleCubit>()
                                              .updateInstructorId(val!.id),
                                      onAdd: () => _showQuickAddDoctor(context),
                                    ),
                                  ),
                                  SizedBox(width: 24.w),
                                  Expanded(
                                    child: _buildDropdownWithAdd<SubjectModel>(
                                      label: l10n.courseName,
                                      hint: l10n.enterCourseName,
                                      value:
                                          selectedLevel?.subjects.any(
                                                    (s) =>
                                                        s.id == state.courseId,
                                                  ) ??
                                                  false
                                              ? selectedLevel?.subjects
                                                  .firstWhere(
                                                    (s) =>
                                                        s.id == state.courseId,
                                                  )
                                              : null,
                                      items: selectedLevel?.subjects ?? [],
                                      itemLabel: (s) => s.name,
                                      onChanged:
                                          (val) => context
                                              .read<CreateScheduleCubit>()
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
                            ],
                          ),
                        ),

                        SizedBox(height: 24.h),
                        _buildSectionCard(
                          title: l10n.logisticsDetails,
                          icon: Icons.location_on_outlined,
                          child: Column(
                            children: [
                              _buildHallSelector(context, l10n, state),
                              SizedBox(height: 24.h),
                              _buildDayChips(context, primaryBlue),
                              SizedBox(height: 24.h),
                              _buildTimeSlotPickers(
                                context,
                                l10n,
                                state,
                                primaryBlue,
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: 24.h),
                        // Step 4: Groups & Type
                        _buildSectionCard(
                          title: l10n.groupsAndClassification,
                          icon: Icons.groups_outlined,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildGroupChips(
                                context,
                                l10n,
                                selectedLevel,
                                primaryBlue,
                              ),
                              SizedBox(height: 24.h),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildTypeDropdown(
                                      context,
                                      l10n,
                                      state,
                                    ),
                                  ),
                                  SizedBox(width: 24.w),
                                  Expanded(
                                    child: _buildDepartmentChips(
                                      context,
                                      l10n,
                                      facultyState,
                                      primaryBlue,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: 48.h),
                        _buildSubmitButton(context, l10n, state, primaryBlue),
                      ] else ...[
                        _buildEmptyStepPlaceholder(l10n.chooseLevelToContinue),
                      ],
                      SizedBox(height: 40.h),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildHeader(AppLocalizations l10n, Color color) {
    return Row(
      children: [
        Text(
          l10n.createSchedule,
          style: GoogleFonts.poppins(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(28.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF2C6D9E), size: 22.sp),
              SizedBox(width: 12.w),
              Text(
                title,
                style: GoogleFonts.cairo(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          Divider(height: 40.h, color: const Color(0xFFF1F5F9)),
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
                style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
              ),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  context.read<CreateScheduleCubit>().updateLevel(level.id);
                  context.read<FacultyManagementCubit>().fetchCourses(level.id);
                  context.read<FacultyManagementCubit>().fetchGroups(level.id);
                }
              },
              selectedColor: const Color(0xFF2C6D9E),
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF64748B),
              ),
              backgroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
                side: BorderSide(
                  color:
                      isSelected
                          ? const Color(0xFF2C6D9E)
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
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF64748B),
          ),
        ),
        SizedBox(height: 8.h),
        Row(
          children: [
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<T>(
                    value: value,
                    hint: Text(
                      items.isEmpty ? 'No items available' : hint,
                      style: GoogleFonts.cairo(fontSize: 14.sp),
                    ),
                    isExpanded: true,
                    items:
                        items
                            .map(
                              (i) => DropdownMenuItem(
                                value: i,
                                child: Text(
                                  itemLabel(i),
                                  style: GoogleFonts.cairo(),
                                ),
                              ),
                            )
                            .toList(),
                    onChanged: items.isEmpty ? null : onChanged,
                  ),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            IconButton.filled(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xFF2C6D9E).withOpacity(0.1),
                foregroundColor: const Color(0xFF2C6D9E),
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
            fontWeight: FontWeight.w600,
            color: const Color(0xFF64748B),
          ),
        ),
        SizedBox(height: 12.h),
        BlocBuilder<CollegeHallsCubit, CollegeHallsState>(
          builder: (context, hallState) {
            String hallText = l10n.selectHall;
            if (scheduleState.hallId != null &&
                hallState is CollegeHallsPaginationSuccess) {
              try {
                hallText =
                    hallState.halls
                        .firstWhere((h) => h.id == scheduleState.hallId)
                        .number;
              } catch (_) {}
            }
            return GestureDetector(
              onTap: () async {
                final selectedHall = await showDialog<CollegeHall>(
                  context: context,
                  builder:
                      (ctx) => BlocProvider.value(
                        value: context.read<CollegeHallsCubit>(),
                        child: const _HallSelectionDialog(),
                      ),
                );
                if (selectedHall != null && mounted)
                  context.read<CreateScheduleCubit>().updateHallId(
                    selectedHall.id,
                  );
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      hallText,
                      style: GoogleFonts.cairo(
                        color:
                            scheduleState.hallId != null
                                ? Colors.black
                                : Colors.grey,
                        fontSize: 16.sp,
                      ),
                    ),
                    const Icon(Icons.arrow_drop_down, color: Colors.grey),
                  ],
                ),
              ),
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
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.selectDay,
          style: GoogleFonts.cairo(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF64748B),
          ),
        ),
        SizedBox(height: 12.h),
        BlocBuilder<CreateScheduleCubit, CreateScheduleState>(
          builder: (context, state) {
            return Wrap(
              spacing: 10.w,
              runSpacing: 10.h,
              children:
                  days.map((day) {
                    final isSelected = state.dayId == day.id;
                    return ChoiceChip(
                      label: Text(day.name),
                      selected: isSelected,
                      onSelected:
                          (_) => context
                              .read<CreateScheduleCubit>()
                              .updateDayId(day.id),
                      selectedColor: const Color(0xFF2C6D9E),
                      labelStyle: TextStyle(
                        color:
                            isSelected ? Colors.white : const Color(0xFF64748B),
                      ),
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                        side: BorderSide(
                          color:
                              isSelected
                                  ? const Color(0xFF2C6D9E)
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
        SizedBox(width: 20.w),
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
        Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF64748B),
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isExpanded: true,
              hint: Text(hint, style: GoogleFonts.cairo(fontSize: 14.sp)),
              items:
                  items
                      .map(
                        (i) => DropdownMenuItem(
                          value: i,
                          child: Text(itemLabel(i), style: GoogleFonts.cairo()),
                        ),
                      )
                      .toList(),
              onChanged: onChanged,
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
            fontWeight: FontWeight.w600,
            color: const Color(0xFF64748B),
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              items:
                  items
                      .map((i) => DropdownMenuItem(value: i, child: Text(i)))
                      .toList(),
              onChanged: onChanged,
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
                fontWeight: FontWeight.w600,
                color: const Color(0xFF64748B),
              ),
            ),
            if (selectedLevel != null)
              IconButton(
                onPressed: () => _showQuickAddGroup(context, selectedLevel.id),
                icon: const Icon(
                  Icons.add_circle_outline,
                  color: Color(0xFF2C6D9E),
                ),
              ),
          ],
        ),
        SizedBox(height: 12.h),
        BlocBuilder<CreateScheduleCubit, CreateScheduleState>(
          builder: (context, state) {
            final groups = selectedLevel?.groups ?? [];
            if (groups.isEmpty) {
              return Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: const Color(0xFFE2E8F0),
                    style: BorderStyle.solid,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.blueGrey,
                      size: 20.sp,
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Text(
                        'No groups found for this level.',
                        style: GoogleFonts.cairo(
                          color: Colors.blueGrey,
                          fontSize: 13.sp,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed:
                          selectedLevel != null
                              ? () =>
                                  _showQuickAddGroup(context, selectedLevel.id)
                              : null,
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(l10n.add),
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
                      label: Text(g.name),
                      selected: isSelected,
                      onSelected:
                          (_) => context
                              .read<CreateScheduleCubit>()
                              .toggleGroup(g.id),
                      selectedColor: const Color(0xFF2C6D9E).withOpacity(0.1),
                      checkmarkColor: const Color(0xFF2C6D9E),
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                        side: BorderSide(
                          color:
                              isSelected
                                  ? const Color(0xFF2C6D9E)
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
    final types = [
      {'id': 0, 'label': l10n.lecture},
      {'id': 1, 'label': l10n.section},
    ];
    return _buildModelDropdown<Map<String, dynamic>>(
      label: l10n.selectType,
      value: types.firstWhere((t) => t['id'] == state.reservationType),
      items: types,
      itemLabel: (t) => t['label'] as String,
      onChanged:
          (val) =>
              context.read<CreateScheduleCubit>().updateType(val!['id'] as int),
      hint: l10n.selectType,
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
                fontWeight: FontWeight.w600,
                color: const Color(0xFF64748B),
              ),
            ),
            IconButton(
              onPressed: () => _showQuickAddDepartment(context),
              icon: const Icon(
                Icons.add_circle_outline,
                color: Color(0xFF2C6D9E),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        BlocBuilder<CreateScheduleCubit, CreateScheduleState>(
          builder: (context, state) {
            if (facultyState.departments.isEmpty) {
              return Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: const Color(0xFFE2E8F0),
                    style: BorderStyle.solid,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.account_balance_outlined,
                      color: Colors.blueGrey,
                      size: 20.sp,
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Text(
                        'No departments found.',
                        style: GoogleFonts.cairo(
                          color: Colors.blueGrey,
                          fontSize: 13.sp,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _showQuickAddDepartment(context),
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(l10n.add),
                    ),
                  ],
                ),
              );
            }
            return Wrap(
              spacing: 10.w,
              runSpacing: 10.h,
              children:
                  facultyState.departments.map((dept) {
                    final isSelected = state.selectedDepartmentIds.contains(
                      dept.id,
                    );
                    return FilterChip(
                      label: Text(dept.name),
                      selected: isSelected,
                      onSelected:
                          (_) => context
                              .read<CreateScheduleCubit>()
                              .toggleDepartment(dept.id),
                      selectedColor: const Color(0xFF2C6D9E).withOpacity(0.1),
                      checkmarkColor: const Color(0xFF2C6D9E),
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                        side: BorderSide(
                          color:
                              isSelected
                                  ? const Color(0xFF2C6D9E)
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
    return SizedBox(
      width: double.infinity,
      height: 60.h,
      child: ElevatedButton(
        onPressed:
            state.status == CreateScheduleStatus.loading
                ? null
                : () => context.read<CreateScheduleCubit>().createSchedule(),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2C6D9E),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          elevation: 0,
        ),
        child:
            state.status == CreateScheduleStatus.loading
                ? const CircularProgressIndicator(color: Colors.white)
                : Text(
                  l10n.create,
                  style: GoogleFonts.cairo(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
      ),
    );
  }

  Widget _buildEmptyStepPlaceholder(String message) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(40.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.lock_person_outlined,
            size: 60.sp,
            color: Colors.grey[300],
          ),
          SizedBox(height: 20.h),
          Text(
            message,
            style: GoogleFonts.cairo(color: Colors.grey[500], fontSize: 16.sp),
          ),
        ],
      ),
    );
  }

  void _showQuickAddDoctor(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Reusing logic from FacultyResourcesView if possible, or simple implementation
    final cubit = context.read<FacultyManagementCubit>();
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
                    cubit.addDoctor(nameController.text, facultyId);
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
    final cubit = context.read<FacultyManagementCubit>();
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
                    cubit.addSubject(levelId, nameController.text);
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
    final cubit = context.read<FacultyManagementCubit>();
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
              decoration: InputDecoration(hintText: l10n.groupName),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.cancel),
              ),
              ElevatedButton(
                onPressed: () {
                  if (nameController.text.isNotEmpty) {
                    cubit.addGroup(levelId, nameController.text);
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

  void _showAddLevelDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: Text(
              l10n.addLevel,
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            ),
            content: TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: l10n.levelName,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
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
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2C6D9E),
                  foregroundColor: Colors.white,
                ),
                child: Text(l10n.saveChanges),
              ),
            ],
          ),
    );
  }
}

class _HallSelectionDialog extends StatefulWidget {
  const _HallSelectionDialog();
  @override
  State<_HallSelectionDialog> createState() => _HallSelectionDialogState();
}

class _HallSelectionDialogState extends State<_HallSelectionDialog> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Container(
        width: 400.w,
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.selectHall,
              style: GoogleFonts.poppins(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF12527F),
              ),
            ),
            SizedBox(height: 16.h),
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
                    separatorBuilder: (ctx, i) => const Divider(),
                    itemBuilder: (ctx, i) {
                      if (i < halls.length) {
                        return ListTile(
                          title: Text(
                            l10n.hallNumber(halls[i].number),
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(halls[i].hallTypeName),
                          onTap: () => Navigator.pop(context, halls[i]),
                        );
                      }
                      return const Center(child: CircularProgressIndicator());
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
}
