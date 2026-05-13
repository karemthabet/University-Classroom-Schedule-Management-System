import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_cubit.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_state.dart';
import 'package:whatsapp/features/faculty_management/data/models/faculty_structure_models.dart';
import 'package:whatsapp/features/request_hall/data/models/hall_type_model.dart';
import 'package:whatsapp/features/request_hall/data/models/day_model.dart';
import 'package:whatsapp/features/request_hall/data/models/time_slot_model.dart';
import 'package:whatsapp/features/request_hall/data/models/hall_request_model.dart';
import 'package:whatsapp/features/requests/data/models/requeste_model.dart';
import 'package:whatsapp/l10n/app_localizations.dart';
import 'package:dropdown_button2/dropdown_button2.dart';

class EditRequestDialog extends StatefulWidget {
  final RequestModel request;
  final List<HallTypeModel> hallTypes;
  final List<DayModel> days;
  final List<TimeSlotModel> timeSlots;
  final Function(HallRequestModel) onUpdate;

  const EditRequestDialog({
    super.key,
    required this.request,
    required this.hallTypes,
    required this.days,
    required this.timeSlots,
    required this.onUpdate,
  });

  @override
  State<EditRequestDialog> createState() => _EditRequestDialogState();
}

class _EditRequestDialogState extends State<EditRequestDialog> {
  HallTypeModel? _selectedHallType;
  DayModel? _selectedDay;
  TimeSlotModel? _selectedTimeSlot;
  int? _levelId;
  int? _courseId;
  int? _instructorId;
  int _reservationType = 0;
  int _slotCount = 1;
  final List<int> _selectedGroupIds = [];
  final List<int> _selectedDepartmentIds = [];

  late TextEditingController _capacityController;
  final TextEditingController _doctorSearchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _capacityController = TextEditingController(text: widget.request.capacity.toString());

    _selectedHallType = widget.hallTypes.where((t) => t.typeName == widget.request.hallTypeName).firstOrNull;
    _selectedDay = widget.days.where((d) => d.name == widget.request.dayName).firstOrNull;
    
    if (widget.request.timeSlots.isNotEmpty) {
      _selectedTimeSlot = widget.timeSlots.where((s) => s.id == widget.request.timeSlots.first.id).firstOrNull;
    }

    _levelId = widget.request.levelId;
    _courseId = widget.request.courseId;
    _instructorId = widget.request.instructorId;
    _reservationType = widget.request.reservationType;
    _slotCount = widget.request.slotCount;
    _selectedGroupIds.addAll(widget.request.groupIds);
    _selectedDepartmentIds.addAll(widget.request.departmentIds);

    if (_levelId != null) {
      context.read<FacultyManagementCubit>().fetchCourses(_levelId!);
      context.read<FacultyManagementCubit>().fetchGroups(_levelId!);
    }
  }

  @override
  void dispose() {
    _capacityController.dispose();
    _doctorSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const primaryBlue = Color(0xFF2C6D9E);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      child: Container(
        constraints: BoxConstraints(maxWidth: 800.w, maxHeight: 800.h),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24.r),
                  topRight: Radius.circular(24.r),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.edit_note, color: Colors.white, size: 28.sp),
                  SizedBox(width: 12.w),
                  Text(l10n.editRequest,
                      style: GoogleFonts.cairo(
                          color: Colors.white,
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold)),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<FacultyManagementCubit, FacultyManagementState>(
                builder: (context, facultyState) {
                  final selectedLevel = _levelId != null
                      ? facultyState.levels.where((l) => l.id == _levelId).firstOrNull
                      : null;

                  return SingleChildScrollView(
                    padding: EdgeInsets.all(32.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionCard(
                          title: l10n.level,
                          icon: Icons.layers_outlined,
                          child: _buildLevelPicker(facultyState),
                        ),
                        SizedBox(height: 24.h),
                        if (_levelId != null) ...[
                          _buildSectionCard(
                            title: l10n.courseInformation,
                            icon: Icons.school_outlined,
                            child: Row(
                              children: [
                                Expanded(
                                  child: _buildDropdown<DoctorModel>(
                                    l10n: l10n,
                                    label: l10n.doctorName,
                                    hint: l10n.enterDoctorName,
                                    value: facultyState.doctors.any((d) => d.id == _instructorId)
                                        ? facultyState.doctors.firstWhere((d) => d.id == _instructorId)
                                        : null,
                                    items: facultyState.doctors,
                                    itemLabel: (d) => d.name,
                                    onChanged: (val) => setState(() => _instructorId = val!.id),
                                    searchController: _doctorSearchController,
                                  ),
                                ),
                                SizedBox(width: 24.w),
                                Expanded(
                                  child: _buildDropdown<SubjectModel>(
                                    l10n: l10n,
                                    label: l10n.courseName,
                                    hint: l10n.enterCourseName,
                                    value: selectedLevel?.subjects.any((s) => s.id == _courseId) ?? false
                                        ? selectedLevel?.subjects.firstWhere((s) => s.id == _courseId)
                                        : null,
                                    items: selectedLevel?.subjects ?? [],
                                    itemLabel: (s) => s.name,
                                    onChanged: (val) => setState(() => _courseId = val!.id),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 24.h),
                          _buildSectionCard(
                            title: l10n.timingAndLocation,
                            icon: Icons.event_available_outlined,
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildDropdown<HallTypeModel>(
                                        l10n: l10n,
                                        label: l10n.hallType,
                                        hint: l10n.chooseHallType,
                                        value: _selectedHallType,
                                        items: widget.hallTypes,
                                        itemLabel: (t) => t.typeName,
                                        onChanged: (val) => setState(() => _selectedHallType = val),
                                      ),
                                    ),
                                    SizedBox(width: 24.w),
                                    Expanded(child: _buildCapacityField(l10n)),
                                  ],
                                ),
                                SizedBox(height: 24.h),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildDropdown<DayModel>(
                                        l10n: l10n,
                                        label: l10n.day,
                                        hint: l10n.chooseDay,
                                        value: _selectedDay,
                                        items: widget.days.where((d) => d.id != 7 && d.name != l10n.friday && d.name.toLowerCase() != 'friday').toList(),
                                        itemLabel: (d) => d.name,
                                        onChanged: (val) => setState(() => _selectedDay = val),
                                      ),
                                    ),
                                    SizedBox(width: 24.w),
                                    Expanded(
                                      child: _buildDropdown<TimeSlotModel>(
                                        l10n: l10n,
                                        label: l10n.startSlot,
                                        hint: l10n.chooseTimeSlot,
                                        value: _selectedTimeSlot,
                                        items: widget.timeSlots,
                                        itemLabel: (s) => s.startTimeFormatted,
                                        onChanged: (val) => setState(() => _selectedTimeSlot = val),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 24.h),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildSimpleDropdown(
                                        label: l10n.durationSlots,
                                        value: _slotCount.toString(),
                                        items: List.generate(8, (i) => (i + 1).toString()),
                                        onChanged: (val) => setState(() => _slotCount = int.parse(val!)),
                                      ),
                                    ),
                                    SizedBox(width: 24.w),
                                    const Expanded(child: SizedBox()),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 24.h),
                          _buildSectionCard(
                            title: l10n.groupsAndClassification,
                            icon: Icons.groups_outlined,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildGroupChips(l10n, selectedLevel),
                                SizedBox(height: 24.h),
                                Row(
                                  children: [
                                    Expanded(child: _buildTypeDropdown(l10n)),
                                    SizedBox(width: 24.w),
                                    Expanded(child: _buildDepartmentChips(l10n, facultyState)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: const Color(0xFFE2E8F0))),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24.r),
                  bottomRight: Radius.circular(24.r),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                      ),
                      child: Text(l10n.cancel, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryBlue,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                        elevation: 0,
                      ),
                      child: Text(l10n.update, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({required String title, required IconData icon, required Widget child}) {
    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF2C6D9E), size: 24.sp),
              SizedBox(width: 12.w),
              Text(title, style: GoogleFonts.cairo(fontSize: 18.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
            ],
          ),
          SizedBox(height: 24.h),
          child,
        ],
      ),
    );
  }

  Widget _buildLevelPicker(FacultyManagementState facultyState) {
    return Wrap(
      spacing: 12.w,
      runSpacing: 12.h,
      children: facultyState.levels.map((level) {
        final isSelected = _levelId == level.id;
        return ChoiceChip(
          label: Text(level.name, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
          selected: isSelected,
          onSelected: (selected) {
            if (selected) {
              setState(() {
                _levelId = level.id;
                _courseId = null;
                _selectedGroupIds.clear();
              });
              context.read<FacultyManagementCubit>().fetchCourses(level.id);
              context.read<FacultyManagementCubit>().fetchGroups(level.id);
            }
          },
          selectedColor: const Color(0xFF2C6D9E),
          labelStyle: TextStyle(color: isSelected ? Colors.white : const Color(0xFF64748B)),
        );
      }).toList(),
    );
  }

  Widget _buildDropdown<T>({
    required AppLocalizations l10n,
    required String label,
    required String hint,
    required T? value,
    required List<T> items,
    required String Function(T) itemLabel,
    required ValueChanged<T?> onChanged,
    TextEditingController? searchController,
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
        DropdownButtonHideUnderline(
          child: DropdownButton2<T>(
            isExpanded: true,
            hint: Text(
              hint,
              style: GoogleFonts.cairo(fontSize: 14.sp, color: Colors.grey),
            ),
            items: items
                .map((T item) => DropdownMenuItem<T>(
                      value: item,
                      child: Text(
                        itemLabel(item),
                        style: GoogleFonts.cairo(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                    ))
                .toList(),
            value: value,
            onChanged: onChanged,
            buttonStyleData: ButtonStyleData(
              height: 56.h,
              padding: EdgeInsets.only(left: 14.w, right: 14.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                color: Colors.white,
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
            dropdownSearchData: searchController != null
                ? DropdownSearchData<T>(
                    searchController: searchController,
                    searchInnerWidgetHeight: 64.h,
                    searchInnerWidget: Container(
                      height: 64.h,
                      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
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
                          hintText: l10n.searchHint,
                          hintStyle: GoogleFonts.cairo(fontSize: 12.sp),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          prefixIcon: const Icon(Icons.search, size: 18),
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
      ],
    );
  }

  Widget _buildSimpleDropdown({required String label, required String? value, required List<String> items, required ValueChanged<String?> onChanged}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.cairo(fontSize: 14.sp, fontWeight: FontWeight.w600, color: const Color(0xFF64748B))),
        SizedBox(height: 8.h),
        DropdownButtonFormField<String>(
          value: value,
          items: items.map((i) => DropdownMenuItem(value: i, child: Text(i, style: GoogleFonts.cairo()))).toList(),
          onChanged: onChanged,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: const BorderSide(color: Color(0xFF2C6D9E), width: 2)),
          ),
        ),
      ],
    );
  }

  Widget _buildTypeDropdown(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.type, style: GoogleFonts.cairo(fontSize: 14.sp, fontWeight: FontWeight.w600, color: const Color(0xFF64748B))),
        SizedBox(height: 8.h),
        DropdownButtonFormField<int>(
          value: _reservationType,
          items: [
            DropdownMenuItem(value: 0, child: Text(l10n.lecture, style: GoogleFonts.cairo())),
            DropdownMenuItem(value: 1, child: Text(l10n.section, style: GoogleFonts.cairo())),
          ],
          onChanged: (v) => setState(() => _reservationType = v!),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: const BorderSide(color: Color(0xFF2C6D9E), width: 2)),
          ),
        ),
      ],
    );
  }

  Widget _buildGroupChips(AppLocalizations l10n, LevelModel? selectedLevel) {
    final groups = selectedLevel?.groups ?? [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.groups, style: GoogleFonts.cairo(fontSize: 14.sp, fontWeight: FontWeight.w600, color: const Color(0xFF64748B))),
        SizedBox(height: 12.h),
        Wrap(
          spacing: 12.w,
          runSpacing: 12.h,
          children: groups.map((g) {
            final isSelected = _selectedGroupIds.contains(g.id);
            return FilterChip(
              label: Text(g.name, style: GoogleFonts.cairo()),
              selected: isSelected,
              onSelected: (val) {
                setState(() {
                  if (val) _selectedGroupIds.add(g.id);
                  else _selectedGroupIds.remove(g.id);
                });
              },
              selectedColor: const Color(0xFF2C6D9E).withOpacity(0.1),
              checkmarkColor: const Color(0xFF2C6D9E),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDepartmentChips(AppLocalizations l10n, FacultyManagementState facultyState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.departments, style: GoogleFonts.cairo(fontSize: 14.sp, fontWeight: FontWeight.w600, color: const Color(0xFF64748B))),
        SizedBox(height: 12.h),
        Wrap(
          spacing: 12.w,
          runSpacing: 12.h,
          children: facultyState.departments.map((d) {
            final isSelected = _selectedDepartmentIds.contains(d.id);
            return FilterChip(
              label: Text(d.name, style: GoogleFonts.cairo()),
              selected: isSelected,
              onSelected: (val) {
                setState(() {
                  if (val) _selectedDepartmentIds.add(d.id);
                  else _selectedDepartmentIds.remove(d.id);
                });
              },
              selectedColor: const Color(0xFF2C6D9E).withOpacity(0.1),
              checkmarkColor: const Color(0xFF2C6D9E),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildCapacityField(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.capacity, style: GoogleFonts.cairo(fontSize: 14.sp, fontWeight: FontWeight.w600, color: const Color(0xFF64748B))),
        SizedBox(height: 8.h),
        TextField(
          controller: _capacityController,
          keyboardType: TextInputType.number,
          style: GoogleFonts.cairo(),
          decoration: InputDecoration(
            prefixIcon: Icon(Icons.people_outline, size: 20.sp),
            hintText: l10n.expectedStudentCount,
            filled: true,
            fillColor: Colors.white,
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: const BorderSide(color: Color(0xFF2C6D9E), width: 2)),
          ),
        ),
      ],
    );
  }

  void _submitForm() {
    final l10n = AppLocalizations.of(context)!;
    if (_levelId == null ||
        _courseId == null ||
        _instructorId == null ||
        _selectedHallType == null ||
        _selectedDay == null ||
        _selectedTimeSlot == null ||
        _capacityController.text.trim().isEmpty ||
        _selectedGroupIds.isEmpty ||
        _selectedDepartmentIds.isEmpty) {
      AppSnackBar.warning(context, l10n.pleaseCompleteAllFieldsWithGroupsDepts);
      return;
    }

    final request = HallRequestModel(
      purpose: l10n.academicSchedule,
      hallTypeId: _selectedHallType!.typeId,
      dayId: _selectedDay!.id,
      startTimeSlotId: _selectedTimeSlot!.id,
      slotCount: _slotCount,
      capacity: int.tryParse(_capacityController.text.trim()) ?? 0,
      reservationType: _reservationType,
      departmentIds: _selectedDepartmentIds,
      courseId: _courseId!,
      instructorId: _instructorId!,
      levelId: _levelId!,
      groupIds: _selectedGroupIds,
    );

    widget.onUpdate(request);
  }
}
