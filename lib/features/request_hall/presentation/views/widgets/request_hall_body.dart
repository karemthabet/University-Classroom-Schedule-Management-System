import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/core/utils/constants/app_constants.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_cubit.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_state.dart';
import 'package:whatsapp/features/faculty_management/data/models/faculty_structure_models.dart';
import 'package:whatsapp/features/request_hall/data/models/hall_type_model.dart';
import 'package:whatsapp/features/request_hall/data/models/day_model.dart';
import 'package:whatsapp/features/request_hall/data/models/time_slot_model.dart';
import 'package:whatsapp/features/request_hall/data/models/hall_request_model.dart';
import 'package:whatsapp/features/requests/data/services/request_service.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class RequestHallBody extends StatefulWidget {
  const RequestHallBody({super.key});

  @override
  State<RequestHallBody> createState() => _RequestHallBodyState();
}

class _RequestHallBodyState extends State<RequestHallBody> {
  late final RequestsService _service;

  HallTypeModel? _selectedHallType;
  DayModel? _selectedDay;
  TimeSlotModel? _selectedTimeSlot;
  int? _levelId;
  int? _courseId;
  int? _instructorId;
  int _reservationType = 0; // 0 for Lec, 1 for Sec
  int _slotCount = 1;
  final List<int> _selectedGroupIds = [];
  final List<int> _selectedDepartmentIds = [];

  final TextEditingController _capacityController = TextEditingController();

  List<HallTypeModel> _hallTypes = [];
  List<DayModel> _days = [];
  List<TimeSlotModel> _timeSlots = [];

  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _service = RequestsService(getIt<ApiService>());
    _loadAllData();
  }

  @override
  void dispose() {
    _capacityController.dispose();
    super.dispose();
  }

  Future<void> _loadAllData() async {
    try {
      final types = await _service.getAllTypes();
      final days = await _service.getAllDays();
      final slots = await _service.getAllSlots();
      if (mounted) {
        setState(() {
          _hallTypes = types;
          _days =
              days
                  .where(
                    (d) =>
                        d.id != 7 &&
                        d.name != 'الجمعة' &&
                        d.name.toLowerCase() != 'friday',
                  )
                  .toList();
          _timeSlots = slots;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const primaryBlue = Color(0xFF2C6D9E);
    const backgroundGray = Color(0xFFF8FAFC);

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: primaryBlue));
    }

    return BlocBuilder<FacultyManagementCubit, FacultyManagementState>(
      builder: (context, facultyState) {
        final selectedLevel = _levelId != null
            ? facultyState.levels.where((l) => l.id == _levelId).firstOrNull
            : null;

        return Scaffold(
          backgroundColor: backgroundGray,
          body: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 32.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.newHallRequest,
                  style: GoogleFonts.cairo(
                    fontSize: 32.sp,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                Text(
                  l10n.fillInTheDetailsBelowToRequestAHallFromA,
                  style: GoogleFonts.cairo(
                    fontSize: 16.sp,
                    color: const Color(0xFF64748B),
                  ),
                ),
                SizedBox(height: 32.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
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
                                                    (d) => d.id == _instructorId,
                                                  )
                                                  ? facultyState.doctors.firstWhere(
                                                      (d) => d.id == _instructorId,
                                                    )
                                                  : null,
                                          items: facultyState.doctors,
                                          itemLabel: (d) => d.name,
                                          onChanged: (val) => setState(() => _instructorId = val!.id),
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
                                                    (s) => s.id == _courseId,
                                                  ) ??
                                                  false
                                              ? selectedLevel?.subjects.firstWhere(
                                                  (s) => s.id == _courseId,
                                                )
                                              : null,
                                          items: selectedLevel?.subjects ?? [],
                                          itemLabel: (s) => s.name,
                                          onChanged: (val) => setState(() => _courseId = val!.id),
                                          onAdd: _levelId != null
                                              ? () => _showQuickAddSubject(context, _levelId!)
                                              : () {},
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 24.h),
                            _buildSectionCard(
                              title: 'التوقيت والمقر',
                              icon: Icons.event_available_outlined,
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildDropdown<HallTypeModel>(
                                          label: l10n.hallType,
                                          hint: l10n.chooseHallType,
                                          value: _selectedHallType,
                                          items: _hallTypes,
                                          itemLabel: (t) => t.typeName,
                                          onChanged:
                                              (val) => setState(
                                                () => _selectedHallType = val,
                                              ),
                                        ),
                                      ),
                                      SizedBox(width: 24.w),
                                      Expanded(
                                        child: _buildCapacityField(l10n),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 24.h),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildDropdown<DayModel>(
                                          label: l10n.day,
                                          hint: l10n.chooseDay,
                                          value: _selectedDay,
                                          items: _days,
                                          itemLabel: (d) => d.name,
                                          onChanged:
                                              (val) => setState(
                                                () => _selectedDay = val,
                                              ),
                                        ),
                                      ),
                                      SizedBox(width: 24.w),
                                      Expanded(
                                        child: _buildDropdown<TimeSlotModel>(
                                          label: l10n.startSlot,
                                          hint: l10n.chooseTimeSlot,
                                          value: _selectedTimeSlot,
                                          items: _timeSlots,
                                          itemLabel:
                                              (s) => s.startTimeFormatted,
                                          onChanged:
                                              (val) => setState(
                                                () => _selectedTimeSlot = val,
                                              ),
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
                                          items: List.generate(
                                            8,
                                            (i) => (i + 1).toString(),
                                          ),
                                          onChanged:
                                              (val) => setState(
                                                () =>
                                                    _slotCount = int.parse(
                                                      val!,
                                                    ),
                                              ),
                                        ),
                                      ),
                                      SizedBox(width: 24.w),
                                      const Expanded(
                                        child: SizedBox(),
                                      ), // Placeholder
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
                                      Expanded(
                                        child: _buildDepartmentChips(
                                          l10n,
                                          facultyState,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(width: 32.w),
                    Expanded(flex: 1, child: _buildSummaryCard(l10n)),
                  ],
                ),
              ],
            ),
          ),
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
      padding: EdgeInsets.all(32.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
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
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: const Color(0xFF2C6D9E).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(icon, color: const Color(0xFF2C6D9E), size: 24.sp),
              ),
              SizedBox(width: 16.w),
              Text(
                title,
                style: GoogleFonts.cairo(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          SizedBox(height: 32.h),
          child,
        ],
      ),
    );
  }

  Widget _buildLevelPicker(FacultyManagementState facultyState) {
    return Wrap(
      spacing: 12.w,
      runSpacing: 12.h,
      children:
          facultyState.levels.map((level) {
            final isSelected = _levelId == level.id;
            return ChoiceChip(
              label: Text(
                level.name,
                style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
              ),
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
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF64748B),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required String hint,
    required T? value,
    required List<T> items,
    required String Function(T) itemLabel,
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
        SizedBox(height: 10.h),
        DropdownButtonFormField<T>(
          value: value,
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
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: const BorderSide(color: Color(0xFF2C6D9E), width: 2),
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
        SizedBox(height: 10.h),
        DropdownButtonFormField<String>(
          value: value,
          items:
              items
                  .map(
                    (i) => DropdownMenuItem(
                      value: i,
                      child: Text(i, style: GoogleFonts.cairo()),
                    ),
                  )
                  .toList(),
          onChanged: onChanged,
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: const BorderSide(color: Color(0xFF2C6D9E), width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTypeDropdown(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.type,
          style: GoogleFonts.cairo(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF64748B),
          ),
        ),
        SizedBox(height: 10.h),
        DropdownButtonFormField<int>(
          value: _reservationType,
          items: [
            DropdownMenuItem(
              value: 0,
              child: Text(l10n.lecture, style: GoogleFonts.cairo()),
            ),
            DropdownMenuItem(
              value: 1,
              child: Text(l10n.section, style: GoogleFonts.cairo()),
            ),
          ],
          onChanged: (v) => setState(() => _reservationType = v!),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: const BorderSide(color: Color(0xFF2C6D9E), width: 2),
            ),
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
                icon: const Icon(Icons.add_circle_outline, color: Color(0xFF2C6D9E)),
                tooltip: l10n.addGroups,
              ),
          ],
        ),
        SizedBox(height: 12.h),
        if (groups.isEmpty)
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blueGrey, size: 20.sp),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    'لا توجد مجموعات لهذا المستوى.',
                    style: GoogleFonts.cairo(color: Colors.blueGrey, fontSize: 13.sp),
                  ),
                ),
                if (selectedLevel != null)
                  TextButton.icon(
                    onPressed: () => _showQuickAddGroup(context, selectedLevel.id),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(l10n.add),
                  ),
              ],
            ),
          )
        else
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
                    if (val) {
                      _selectedGroupIds.add(g.id);
                    } else {
                      _selectedGroupIds.remove(g.id);
                    }
                  });
                },
                selectedColor: const Color(0xFF2C6D9E).withOpacity(0.1),
                checkmarkColor: const Color(0xFF2C6D9E),
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  side: BorderSide(
                    color: isSelected ? const Color(0xFF2C6D9E) : const Color(0xFFE2E8F0),
                  ),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildDepartmentChips(
    AppLocalizations l10n,
    FacultyManagementState facultyState,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.departments,
              style: GoogleFonts.cairo(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF64748B),
              ),
            ),
            IconButton(
              onPressed: () => _showQuickAddDepartment(context),
              icon: const Icon(Icons.add_circle_outline, color: Color(0xFF2C6D9E)),
              tooltip: l10n.addDepartment,
            ),
          ],
        ),
        SizedBox(height: 12.h),
        if (facultyState.departments.isEmpty)
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Icon(Icons.account_balance_outlined, color: Colors.blueGrey, size: 20.sp),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    'لا توجد أقسام.',
                    style: GoogleFonts.cairo(color: Colors.blueGrey, fontSize: 13.sp),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _showQuickAddDepartment(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(l10n.add),
                ),
              ],
            ),
          )
        else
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
                    if (val) {
                      _selectedDepartmentIds.add(d.id);
                    } else {
                      _selectedDepartmentIds.remove(d.id);
                    }
                  });
                },
                selectedColor: const Color(0xFF2C6D9E).withOpacity(0.1),
                checkmarkColor: const Color(0xFF2C6D9E),
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  side: BorderSide(
                    color: isSelected ? const Color(0xFF2C6D9E) : const Color(0xFFE2E8F0),
                  ),
                ),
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
        Text(
          l10n.capacity,
          style: GoogleFonts.cairo(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF64748B),
          ),
        ),
        SizedBox(height: 10.h),
        TextField(
          controller: _capacityController,
          keyboardType: TextInputType.number,
          style: GoogleFonts.cairo(),
          decoration: InputDecoration(
            prefixIcon: Icon(Icons.people_outline, size: 20.sp),
            hintText: 'عدد الطلاب المتوقع',
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: const BorderSide(color: Color(0xFF2C6D9E), width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(AppLocalizations l10n) {
    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ملخص الطلب',
            style: GoogleFonts.cairo(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 24.h),
          _buildSummaryRow('الغرض', 'جدول دراسي '),
          _buildSummaryRow('اليوم', _selectedDay?.name ?? '--'),
          _buildSummaryRow('الوقت', _selectedTimeSlot?.displayTime ?? '--'),
          _buildSummaryRow(
            'السعة',
            _capacityController.text.isEmpty ? '--' : _capacityController.text,
          ),
          SizedBox(height: 32.h),
          SizedBox(
            width: double.infinity,
            height: 56.h,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submitRequest,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2C6D9E),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                elevation: 0,
              ),
              child:
                  _isSubmitting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                        l10n.sendRequest,
                        style: GoogleFonts.cairo(
                          fontWeight: FontWeight.bold,
                          fontSize: 16.sp,
                        ),
                      ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.cairo(
              color: const Color(0xFF94A3B8),
              fontSize: 13.sp,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.cairo(
              color: Colors.white,
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _resetForm() {
    _capacityController.clear();
    setState(() {
      _selectedHallType = null;
      _selectedDay = null;
      _selectedTimeSlot = null;
      _levelId = null;
      _courseId = null;
      _instructorId = null;
      _reservationType = 0;
      _slotCount = 1;
      _selectedGroupIds.clear();
      _selectedDepartmentIds.clear();
    });
  }

  Future<void> _submitRequest() async {
    if (_levelId == null ||
        _courseId == null ||
        _instructorId == null ||
        _selectedHallType == null ||
        _selectedDay == null ||
        _selectedTimeSlot == null ||
        _capacityController.text.trim().isEmpty ||
        _selectedGroupIds.isEmpty ||
        _selectedDepartmentIds.isEmpty) {
      AppSnackBar.warning(
        context,
        'يرجى إكمال جميع الحقول المطلوبة واختيار مجموعات وأقسام',
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final request = HallRequestModel(
        purpose: 'جدول دراسي ',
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

      final success = await _service.createHallRequest(request);
      if (success) {
        AppSnackBar.success(
          context,
          AppLocalizations.of(context)!.requestSubmittedSuccessfully,
        );
        _resetForm();
      } else {
        AppSnackBar.error(
          context,
          AppLocalizations.of(context)!.failedToSubmitRequest,
        );
      }
    } catch (e) {
      AppSnackBar.error(context, 'Error: $e');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  // ── Dropdown with + button ──────────────────────────────────────────────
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
                      items.isEmpty ? 'لا يوجد عناصر' : hint,
                      style: GoogleFonts.cairo(fontSize: 14.sp),
                    ),
                    isExpanded: true,
                    items: items
                        .map(
                          (i) => DropdownMenuItem(
                            value: i,
                            child: Text(itemLabel(i), style: GoogleFonts.cairo()),
                          ),
                        )
                        .toList(),
                    onChanged: items.isEmpty ? null : onChanged,
                  ),
                ),
              ),
            ),
            SizedBox(width: 10.w),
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

  // ── Quick-add dialogs ───────────────────────────────────────────────────
  void _showQuickAddDoctor(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<FacultyManagementCubit>();
    final ctrl = TextEditingController();
    final facultyId = GetStoragePrefs.read<int>(AppConstants.facultyId) ?? 0;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.addNewMember, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: ctrl,
          decoration: InputDecoration(hintText: l10n.doctorName),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
          ElevatedButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                cubit.addDoctor(ctrl.text.trim(), facultyId);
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
    final ctrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.addSubject, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: ctrl,
          decoration: InputDecoration(hintText: l10n.subjectName),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
          ElevatedButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                cubit.addSubject(levelId, ctrl.text.trim());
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
    final ctrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.addGroups, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: ctrl,
          decoration: InputDecoration(hintText: l10n.groupName),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
          ElevatedButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                cubit.addGroup(levelId, ctrl.text.trim());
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
    final ctrl = TextEditingController();
    final facultyId = GetStoragePrefs.read<int>(AppConstants.facultyId) ?? 0;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.addDepartment, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: ctrl,
          decoration: InputDecoration(hintText: l10n.departmentName),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
          ElevatedButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                cubit.addDepartment(ctrl.text.trim(), facultyId);
                Navigator.pop(ctx);
              }
            },
            child: Text(l10n.add),
          ),
        ],
      ),
    );
  }
}
