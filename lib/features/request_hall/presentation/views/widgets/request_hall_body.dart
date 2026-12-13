import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/Cached/secure_storage.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/core/utils/constants/app_constants.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_cubit.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_state.dart';
import 'package:whatsapp/features/faculty_management/data/models/faculty_structure_models.dart';
import 'package:whatsapp/features/request_hall/data/models/hall_request_model.dart';
import 'package:whatsapp/features/request_hall/data/models/hall_type_model.dart';
import 'package:whatsapp/features/request_hall/data/models/day_model.dart';
import 'package:whatsapp/features/request_hall/data/models/time_slot_model.dart';
import 'package:whatsapp/features/requests/data/models/exam_request_model.dart';
import 'package:whatsapp/features/requests/data/services/request_service.dart';
import 'package:whatsapp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

import 'package:dropdown_button2/dropdown_button2.dart';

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
  int _reservationType = 0; // 0: Lecture, 1: Section, 3: Midterm, 4: Final
  int _slotCount = 1;
  final List<int> _selectedGroupIds = [];
  final List<int> _selectedDepartmentIds = [];
  final List<int> _selectedHallIds = [];
  List<Map<String, dynamic>> _availableHalls = [];
  bool _isLoadingHalls = false;

  final TextEditingController _capacityController = TextEditingController();
  final TextEditingController _doctorSearchController = TextEditingController();
  final TextEditingController _studentsCountController =
      TextEditingController();
  DateTime? _selectedDate;
  late String _mode;

  List<HallTypeModel> _hallTypes = [];
  List<DayModel> _days = [];
  List<TimeSlotModel> _timeSlots = [];

  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final storedMode = GetStoragePrefs.read<String>(AppConstants.facultyMode);
    _mode = storedMode ?? AppConstants.studyMode;
    final bool isExam =
        _mode == AppConstants.examMode || _mode.toLowerCase().contains('exam');

    if (isExam) {
      _reservationType = 3; // Default to Mid-term
    }
    _service = RequestsService(getIt<ApiService>());
    _loadAllData();
  }

  @override
  void dispose() {
    _capacityController.dispose();
    _doctorSearchController.dispose();
    _studentsCountController.dispose();
    super.dispose();
  }

  bool get _isExamMode =>
      _mode == AppConstants.examMode || _mode.toLowerCase().contains('exam');

  bool _requiresFullAcademicFields(int reservationType) =>
      reservationType == 0 || reservationType == 1;

  bool _requiresInstructorOnly(int reservationType) =>
      reservationType == 2 || reservationType == 4 || reservationType == 3;

  bool _showsInstructorField(int reservationType) =>
      _requiresFullAcademicFields(reservationType) ||
      _requiresInstructorOnly(reservationType);

  bool _showsClassificationFields(int reservationType) =>
      _requiresFullAcademicFields(reservationType) ||
      _requiresInstructorOnly(reservationType);

  String _purposeForType(int reservationType) {
    switch (reservationType) {
      case 0:
        return 'Lab Session';
      case 1:
        return 'Lecture';
      case 2:
        return 'Academic Advising';
      case 3:
        return 'Quality Task';
      case 4:
        return 'Office Hours';
      case 5:
        return 'Free Slot';
      case 6:
        return 'Other';
      default:
        return 'Other';
    }
  }

  String _reservationTypeLabel(AppLocalizations l10n, int reservationType) {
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

  void _changeReservationType(int type) {
    setState(() {
      _reservationType = type;
      if (!_requiresFullAcademicFields(type)) {
        _levelId = null;
        _courseId = null;
        _selectedGroupIds.clear();
        _capacityController.clear();
      }
      if (!_showsInstructorField(type)) {
        _instructorId = null;
        _selectedDepartmentIds.clear();
      }
    });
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

  Future<void> _fetchAvailableHalls() async {
    if (_selectedDate == null || _selectedTimeSlot == null) return;

    setState(() => _isLoadingHalls = true);
    try {
      // Note: We'll use a generic endpoint or reuse the available halls logic
      // For direct creation, we might need a specific "GetAvailableHalls" by date/time
      // For now, let's assume we can fetch them or show all halls if none found.
      final token = await SecureStorageService.getAccessToken();
      final dateStr = _selectedDate!.toIso8601String();
      final response = await getIt<ApiService>().get(
        'api/Halls/GetAvailableHallsForExamCreation',
        queryParameters: {
          'date': dateStr,
          'startTime': _selectedTimeSlot!.startTime,
          'endTime': _selectedTimeSlot!.endTime,
        },
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response is List) {
        setState(() {
          _availableHalls = List<Map<String, dynamic>>.from(response);
          _isLoadingHalls = false;
        });
      }
    } catch (e) {
      print('Error fetching halls: $e');
      setState(() => _isLoadingHalls = false);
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
        final levels =
            facultyState.levels.where((l) => l.id == _levelId).toList();
        final selectedLevel = levels.isNotEmpty ? levels.first : null;
        final needsLevel =
            _isExamMode || _requiresFullAcademicFields(_reservationType);
        final canContinue = !needsLevel || _levelId != null;

        return Scaffold(
          backgroundColor: backgroundGray,
          body: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 40.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ==================== PREMIUM HEADER ====================
                Container(
                  width: double.infinity,
                  margin: EdgeInsets.only(bottom: 32.h),
                  padding: EdgeInsets.fromLTRB(40.w, 60.h, 40.w, 40.h),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32.r),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF0F172A),
                        Color(0xFF1E293B),
                        Color(0xFF2C6D9E),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0F172A).withOpacity(0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        top: -40.h,
                        right: -30.w,
                        child: Container(
                          width: 180.r,
                          height: 180.r,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.04),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(16.r),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(20.r),
                              border: Border.all(
                                color: Colors.white24,
                                width: 1.5,
                              ),
                            ),
                            child: Icon(
                              Icons.add_task_rounded,
                              color: Colors.white,
                              size: 28.sp,
                            ),
                          ),
                          24.w.pw,
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                (_mode == AppConstants.examMode ||
                                        _mode.toLowerCase().contains('exam'))
                                    ? l10n.examHallRequestTitle
                                    : l10n.newHallRequest,
                                style: GoogleFonts.cairo(
                                  fontSize: 32.sp,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  height: 1.1,
                                ),
                              ),
                              Text(
                                (_mode == AppConstants.examMode ||
                                        _mode.toLowerCase().contains('exam'))
                                    ? l10n.examHallRequestSubtitle
                                    : l10n
                                        .fillInTheDetailsBelowToRequestAHallFromA,
                                style: GoogleFonts.cairo(
                                  fontSize: 15.sp,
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
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        children: [
                          _buildSectionCard(
                            title: l10n.type,
                            icon: Icons.category_outlined,
                            child: _buildTypeDropdown(l10n),
                          ),
                          SizedBox(height: 24.h),
                          if (needsLevel) ...[
                          _buildSectionCard(
                            title: l10n.level,
                            icon: Icons.layers_outlined,
                            child: _buildLevelPicker(facultyState),
                          ),
                          ],
                          SizedBox(height: 24.h),
                          if (canContinue) ...[
                            if (_isExamMode ||
                                _requiresFullAcademicFields(
                                  _reservationType,
                                ) ||
                                _requiresInstructorOnly(
                                  _reservationType,
                                )) ...[
                            _buildSectionCard(
                              title: l10n.courseInformation,
                              icon: Icons.school_outlined,
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      if (!_isExamMode &&
                                          _showsInstructorField(
                                            _reservationType,
                                          ))
                                        Expanded(
                                          child: _buildDropdownWithAdd<
                                            DoctorModel
                                          >(
                                            l10n: l10n,
                                            label: l10n.doctorName,
                                            hint: l10n.enterDoctorName,
                                            value:
                                                facultyState.doctors.any(
                                                      (d) =>
                                                          d.id == _instructorId,
                                                    )
                                                    ? facultyState.doctors
                                                        .firstWhere(
                                                          (d) =>
                                                              d.id ==
                                                              _instructorId,
                                                        )
                                                    : null,
                                            items: facultyState.doctors,
                                            itemLabel: (d) => d.name,
                                            onChanged:
                                                (val) => setState(
                                                  () => _instructorId = val!.id,
                                                ),
                                            onAdd:
                                                () => _showQuickAddDoctor(
                                                  context,
                                                ),
                                            searchController:
                                                _doctorSearchController,
                                          ),
                                        ),
                                      if (!_isExamMode &&
                                          _showsInstructorField(
                                            _reservationType,
                                          ) &&
                                          _requiresFullAcademicFields(
                                            _reservationType,
                                          ))
                                        SizedBox(width: 24.w),
                                      if (_isExamMode ||
                                          _requiresFullAcademicFields(
                                            _reservationType,
                                          ))
                                      Expanded(
                                        child: _buildDropdownWithAdd<
                                          SubjectModel
                                        >(
                                          l10n: l10n,
                                          label: l10n.courseName,
                                          hint: l10n.enterCourseName,
                                          value:
                                              selectedLevel?.subjects.any(
                                                        (s) =>
                                                            s.id == _courseId,
                                                      ) ??
                                                      false
                                                  ? selectedLevel?.subjects
                                                      .firstWhere(
                                                        (s) =>
                                                            s.id == _courseId,
                                                      )
                                                  : null,
                                          items: selectedLevel?.subjects ?? [],
                                          itemLabel: (s) => s.name,
                                          onChanged:
                                              (val) => setState(
                                                () => _courseId = val!.id,
                                              ),
                                          onAdd:
                                              _levelId != null
                                                  ? () => _showQuickAddSubject(
                                                    context,
                                                    _levelId!,
                                                  )
                                                  : () {},
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 24.h),
                            ],
                            _buildSectionCard(
                              title:
                                  _isExamMode
                                      ? l10n.timingAndStudents
                                      : l10n.timingAndLocation,
                              icon: Icons.event_available_outlined,
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child:
                                            _isExamMode
                                                ? _buildHallPicker()
                                                : _buildDropdown<HallTypeModel>(
                                                  label: l10n.hallType,
                                                  hint: l10n.chooseHallType,
                                                  value: _selectedHallType,
                                                  items: _hallTypes,
                                                  itemLabel: (t) => t.typeName,
                                                  onChanged:
                                                      (val) => setState(
                                                        () =>
                                                            _selectedHallType =
                                                                val,
                                                      ),
                                                ),
                                      ),
                                      if (_isExamMode ||
                                          _requiresFullAcademicFields(
                                            _reservationType,
                                          ))
                                        SizedBox(width: 24.w),
                                      if (_isExamMode ||
                                          _requiresFullAcademicFields(
                                            _reservationType,
                                          ))
                                      Expanded(
                                        child:
                                            _isExamMode
                                                ? _buildCustomTextField(
                                                  label:
                                                      l10n.registeredStudentsCount,
                                                  hint: l10n.enterStudentCount,
                                                  controller:
                                                      _studentsCountController,
                                                  keyboardType:
                                                      TextInputType.number,
                                                )
                                                : _buildCapacityField(l10n),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 24.h),
                                  Row(
                                    children: [
                                      Expanded(
                                        child:
                                            (_mode == AppConstants.examMode ||
                                                    _mode
                                                        .toLowerCase()
                                                        .contains('exam'))
                                                ? _buildDatePickerField(
                                                  l10n.examDate,
                                                  l10n,
                                                )
                                                : _buildDropdown<DayModel>(
                                                  label: l10n.day,
                                                  hint: l10n.chooseDay,
                                                  value: _selectedDay,
                                                  items: _days,
                                                  itemLabel: (d) => d.name,
                                                  onChanged:
                                                      (val) => setState(
                                                        () =>
                                                            _selectedDay = val,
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
                                          onChanged: (val) {
                                            setState(
                                              () => _selectedTimeSlot = val,
                                            );
                                            if (_selectedDate != null)
                                              _fetchAvailableHalls();
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (!(_mode == AppConstants.examMode ||
                                      _mode.toLowerCase().contains(
                                        'exam',
                                      ))) ...[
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
                                ],
                              ),
                            ),
                            if (_showsClassificationFields(
                              _reservationType,
                            )) ...[
                              SizedBox(height: 24.h),
                            _buildSectionCard(
                              title:
                                  _isExamMode
                                      ? l10n.examTypeLabel
                                      : l10n.groupsAndClassification,
                              icon:
                                  _isExamMode
                                      ? Icons.assignment_rounded
                                      : Icons.groups_outlined,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (_requiresFullAcademicFields(
                                    _reservationType,
                                  )) ...[
                                    _buildGroupChips(l10n, selectedLevel),
                                    SizedBox(height: 24.h),
                                  ],
                                  _buildDepartmentChips(
                                    l10n,
                                    facultyState,
                                  ),
                                ],
                              ),
                            ),
                            ],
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
      padding: EdgeInsets.all(32.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 20,
            offset: const Offset(0, 8),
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
            fontWeight: FontWeight.w600,
            color: const Color(0xFF64748B),
          ),
        ),
        SizedBox(height: 10.h),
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
        DropdownButtonHideUnderline(
          child: DropdownButton2<int>(
            isExpanded: true,
            items:
                (_mode == AppConstants.examMode ||
                        _mode.toLowerCase().contains('exam'))
                    ? [
                      DropdownMenuItem(
                        value: 3,
                        child: Text(
                          l10n.midterm,
                          style: GoogleFonts.cairo(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF1E293B),
                          ),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 4,
                        child: Text(
                          l10n.finalExam,
                          style: GoogleFonts.cairo(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF1E293B),
                          ),
                        ),
                      ),
                    ]
                    : [
                      for (final type in [0, 1, 2, 3, 4, 5, 6])
                        DropdownMenuItem(
                          value: type,
                          child: Text(
                            _reservationTypeLabel(l10n, type),
                            style: GoogleFonts.cairo(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF1E293B),
                            ),
                          ),
                        ),
                    ],
            value: _reservationType,
            onChanged: (v) {
              if (v != null) _changeReservationType(v);
            },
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
        if (!_isExamMode) ...[
          SizedBox(height: 12.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Icon(Icons.flag_outlined, size: 18.sp, color: Colors.blueGrey),
                SizedBox(width: 10.w),
                Text(
                  '${l10n.purpose}: ${_purposeForType(_reservationType)}',
                  style: GoogleFonts.cairo(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF475569),
                  ),
                ),
              ],
            ),
          ),
        ],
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
                icon: const Icon(
                  Icons.add_circle_outline,
                  color: Color(0xFF2C6D9E),
                ),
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
                    l10n.noGroupsFound,
                    style: GoogleFonts.cairo(
                      color: Colors.blueGrey,
                      fontSize: 13.sp,
                    ),
                  ),
                ),
                if (selectedLevel != null)
                  TextButton.icon(
                    onPressed:
                        () => _showQuickAddGroup(context, selectedLevel.id),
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
            children:
                groups.map((g) {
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
                        color:
                            isSelected
                                ? const Color(0xFF2C6D9E)
                                : const Color(0xFFE2E8F0),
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
              icon: const Icon(
                Icons.add_circle_outline,
                color: Color(0xFF2C6D9E),
              ),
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
                Icon(
                  Icons.account_balance_outlined,
                  color: Colors.blueGrey,
                  size: 20.sp,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    l10n.noDepartment,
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
          )
        else
          Wrap(
            spacing: 12.w,
            runSpacing: 12.h,
            children:
                facultyState.departments.map((d) {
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
                        color:
                            isSelected
                                ? const Color(0xFF2C6D9E)
                                : const Color(0xFFE2E8F0),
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
            hintText: l10n.expectedStudentCount,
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
            l10n.requestSummary,
            style: GoogleFonts.cairo(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 24.h),
          _buildSummaryRow(l10n.purpose, _purposeForType(_reservationType)),
          _buildSummaryRow(
            l10n.type,
            _isExamMode
                ? (_reservationType == 3 ? l10n.midterm : l10n.finalExam)
                : _reservationTypeLabel(l10n, _reservationType),
          ),
          _buildSummaryRow(l10n.dayLabel, _selectedDay?.name ?? '--'),
          _buildSummaryRow(
            l10n.timeLabel,
            _selectedTimeSlot?.displayTime ?? '--',
          ),
          _buildSummaryRow(
            l10n.halls,
            _selectedHallIds.isEmpty
                ? '--'
                : '${_selectedHallIds.length} ${l10n.selectedHalls}',
          ),
          if (_isExamMode || _requiresFullAcademicFields(_reservationType))
            _buildSummaryRow(
              l10n.capacity,
              (_isExamMode
                          ? _studentsCountController.text
                          : _capacityController.text)
                      .isEmpty
                  ? '--'
                  : (_isExamMode
                      ? _studentsCountController.text
                      : _capacityController.text),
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
    _studentsCountController.clear();
    setState(() {
      _selectedHallType = null;
      _selectedDay = null;
      _selectedTimeSlot = null;
      _levelId = null;
      _courseId = null;
      _instructorId = null;
      _selectedDate = null;
      if (_mode == AppConstants.examMode ||
          _mode.toLowerCase().contains('exam')) {
        _reservationType = 3;
      } else {
        _reservationType = 0;
      }
      _slotCount = 1;
      _selectedGroupIds.clear();
      _selectedDepartmentIds.clear();
      _selectedHallIds.clear();
      _availableHalls.clear();
    });
  }

  Future<void> _submitRequest() async {
    final bool isExam =
        _mode == AppConstants.examMode || _mode.toLowerCase().contains('exam');

    if (isExam) {
      if (_levelId == null ||
          _courseId == null ||
          _selectedDate == null ||
          _selectedTimeSlot == null ||
          _studentsCountController.text.trim().isEmpty) {
        AppSnackBar.warning(
          context,
          AppLocalizations.of(context)!.pleaseCompleteExamFields,
        );
        return;
      }
    } else {
      final baseInvalid =
          _selectedHallType == null ||
          _selectedDay == null ||
          _selectedTimeSlot == null;
      final fullAcademicValid =
          !_requiresFullAcademicFields(_reservationType) ||
          (_levelId != null &&
              _courseId != null &&
              _instructorId != null &&
              (int.tryParse(_capacityController.text.trim()) ?? 0) > 0 &&
              _selectedGroupIds.isNotEmpty &&
              _selectedDepartmentIds.isNotEmpty);
      final instructorOnlyValid =
          !_requiresInstructorOnly(_reservationType) || _instructorId != null;

      if (baseInvalid || !fullAcademicValid || !instructorOnlyValid) {
        AppSnackBar.warning(
          context,
          AppLocalizations.of(context)!.pleaseCompleteAllFieldsWithGroupsDepts,
        );
        return;
      }
    }

    setState(() => _isSubmitting = true);
    try {
      if (isExam) {
        final examRequest = ExamRequestModel(
          courseId: _courseId!,
          levelId: _levelId!,
          examType:
              _reservationType == 3 ? 0 : 1, // 3 -> Midterm(0), 4 -> Final(1)
          examDate: _selectedDate!,
          dayName: DateFormat('EEEE').format(_selectedDate!),
          startTime: _selectedTimeSlot!.startTime,
          endTime: _selectedTimeSlot!.endTime,
          registeredStudentsCount:
              int.tryParse(_studentsCountController.text.trim()) ?? 0,
        );

        final success = await _service.createExamRequest(examRequest);

        if (success) {
          AppSnackBar.success(
            context,
            AppLocalizations.of(context)!.examHallRequestSentSuccessfully,
          );
          _resetForm();
        } else {
          AppSnackBar.error(
            context,
            AppLocalizations.of(context)!.failedToSendExamRequest,
          );
        }
      } else {
        final request = HallRequestModel(
          purpose: _purposeForType(_reservationType),
          hallTypeId: _selectedHallType?.typeId,
          dayId: _selectedDay?.id,
          startTimeSlotId: _selectedTimeSlot?.id,
          slotCount: _slotCount,
          reservationType: _reservationType,
          capacity: int.tryParse(_capacityController.text.trim()),
          departmentIds: _selectedDepartmentIds,
          courseId: _courseId,
          instructorId: _instructorId,
          levelId: _levelId,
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
      }
    } catch (e) {
      AppSnackBar.error(context, 'Error: $e');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  // ── Dropdown with + button ──────────────────────────────────────────────
  Widget _buildDropdownWithAdd<T>({
    required AppLocalizations l10n,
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
            fontWeight: FontWeight.w600,
            color: const Color(0xFF64748B),
          ),
        ),
        SizedBox(height: 8.h),
        Row(
          children: [
            Expanded(
              child: DropdownButtonHideUnderline(
                child: DropdownButton2<T>(
                  isExpanded: true,
                  hint: Text(
                    items.isEmpty ? l10n.noAvailableItems : hint,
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
                                  hintText: l10n.searchHint,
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
      builder:
          (ctx) => AlertDialog(
            title: Text(
              l10n.addNewMember,
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            ),
            content: TextField(
              controller: ctrl,
              decoration: InputDecoration(hintText: l10n.doctorName),
              autofocus: true,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.cancel),
              ),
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
      builder:
          (ctx) => AlertDialog(
            title: Text(
              l10n.addSubject,
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            ),
            content: TextField(
              controller: ctrl,
              decoration: InputDecoration(hintText: l10n.subjectName),
              autofocus: true,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.cancel),
              ),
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
      builder:
          (ctx) => AlertDialog(
            title: Text(
              l10n.addGroups,
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            ),
            content: TextField(
              controller: ctrl,
              decoration: InputDecoration(hintText: '${l10n.groupName} (${l10n.section} 1)'),
              autofocus: true,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.cancel),
              ),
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
      builder:
          (ctx) => AlertDialog(
            title: Text(
              l10n.addDepartment,
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            ),
            content: TextField(
              controller: ctrl,
              decoration: InputDecoration(hintText: l10n.departmentName),
              autofocus: true,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.cancel),
              ),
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

  Widget _buildDatePickerField(String label, AppLocalizations l10n) {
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
        InkWell(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365)),
            );
            if (date != null) {
              setState(() {
                _selectedDate = date;
              });
              if (_selectedTimeSlot != null) _fetchAvailableHalls();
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
                  _selectedDate == null
                      ? l10n.chooseDate
                      : '${_selectedDate!.year}/${_selectedDate!.month}/${_selectedDate!.day}',
                  style: GoogleFonts.cairo(
                    fontSize: 14.sp,
                    color: _selectedDate == null ? Colors.grey : Colors.black,
                  ),
                ),
                const Icon(Icons.calendar_today, color: Color(0xFF64748B)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCustomTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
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
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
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
          ),
        ),
      ],
    );
  }

  Widget _buildHallPicker() {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.chooseAvailableHalls,
          style: GoogleFonts.cairo(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF64748B),
          ),
        ),
        SizedBox(height: 10.h),
        InkWell(
          onTap: () {
            if (_selectedDate == null || _selectedTimeSlot == null) {
              AppSnackBar.warning(
                context,
                AppLocalizations.of(context)!.pleaseSelectDateAndTimeFirst,
              );
              return;
            }
            _showMultiSelectHallDialog();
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
                Expanded(
                  child: Text(
                    _selectedHallIds.isEmpty
                        ? l10n.selectHall
                        : l10n.hallsSelectedCount(_selectedHallIds.length),
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.cairo(
                      fontSize: 14.sp,
                      color:
                          _selectedHallIds.isEmpty ? Colors.grey : Colors.black,
                    ),
                  ),
                ),
                Icon(
                  Icons.meeting_room_outlined,
                  color: const Color(0xFF64748B),
                  size: 20.sp,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showMultiSelectHallDialog() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                l10n.chooseAvailableHalls,
                style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
              ),
              content: SizedBox(
                width: 500,
                child:
                    _isLoadingHalls
                        ? const Center(child: CircularProgressIndicator())
                        : _availableHalls.isEmpty
                        ? Center(
                          child: Text(
                            l10n.noAvailableHallsForRequest,
                            style: GoogleFonts.cairo(),
                          ),
                        )
                        : ListView.builder(
                          shrinkWrap: true,
                          itemCount: _availableHalls.length,
                          itemBuilder: (context, index) {
                            final hall = _availableHalls[index];
                            final id = hall['hallId'] as int;
                            final isSelected = _selectedHallIds.contains(id);
                            return CheckboxListTile(
                              title: Text(
                                l10n.hallNumber(hall['hallName']),
                                style: GoogleFonts.cairo(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                '${l10n.capacity}: ${hall['hallCapacity']} | ${l10n.effective}: ${hall['effectiveCapacity']}',
                              ),
                              value: isSelected,
                              onChanged: (val) {
                                setDialogState(() {
                                  if (val == true) {
                                    _selectedHallIds.add(id);
                                  } else {
                                    _selectedHallIds.remove(id);
                                  }
                                });
                                setState(() {}); // Update main UI
                              },
                            );
                          },
                        ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(l10n.close, style: GoogleFonts.cairo()),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
