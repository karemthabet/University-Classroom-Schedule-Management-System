import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/widgets/custom_text_form_field.dart';
import 'package:whatsapp/core/widgets/general_button.dart';
import 'package:whatsapp/features/request_hall/data/models/hall_type_model.dart';
import 'package:whatsapp/features/request_hall/data/models/day_model.dart';
import 'package:whatsapp/features/request_hall/data/models/time_slot_model.dart';
import 'package:whatsapp/features/requests/data/services/request_service.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class AdvancedFiltersCardWithFaculty extends StatefulWidget {
  const AdvancedFiltersCardWithFaculty({
    super.key,
    required this.onApplyFilters,
    required this.faculties, // قائمة الكليات من عندك
  });

  final Function({
    int? minCapacity,
    int? maxCapacity,
    int? hallTypeId,
    int? facultyId,
    int? dayId,
    int? timeSlotId,
    bool? isAvailable,
  })
  onApplyFilters;

  final List<Map<String, dynamic>>
  faculties; // [{id: 1, name: AppLocalizations.of(context)!.engineering}, ...]

  @override
  State<AdvancedFiltersCardWithFaculty> createState() =>
      _AdvancedFiltersCardWithFacultyState();
}

class _AdvancedFiltersCardWithFacultyState
    extends State<AdvancedFiltersCardWithFaculty> {
  // Controllers للـ TextFields
  final TextEditingController _minCapacityController = TextEditingController();
  final TextEditingController _maxCapacityController = TextEditingController();

  // Selected values للـ Dropdowns
  int? _selectedHallTypeId;
  int? _selectedFacultyId;
  int? _selectedDayId;
  int? _selectedTimeSlotId;
  bool? _selectedIsAvailable;

  bool _isLoadingData = false;

  // البيانات المبدئية
  List<HallTypeModel> _hallTypes = [];
  List<DayModel> _days = [];
  List<TimeSlotModel> _timeSlots = [];

  late final RequestsService _requestsService;
  @override
  void initState() {
    super.initState();
    _requestsService = getIt<RequestsService>();
    _loadFilterData();
  }

  // ✅ تحميل البيانات من الـ API
  Future<void> _loadFilterData() async {
    setState(() => _isLoadingData = true);

    try {
      final results = await Future.wait<dynamic>([
        _requestsService.getAllTypes(),
        _requestsService.getAllDays(),
        _requestsService.getAllSlots(),
      ]);

      setState(() {
      if (results[0] is List) {
        _hallTypes = List<HallTypeModel>.from(results[0]);
      }
      if (results[1] is List) {
        _days = List<DayModel>.from(results[1]);
      }
      if (results[2] is List) {
        _timeSlots = List<TimeSlotModel>.from(results[2]);
      }
      });
    } catch (e) {
      print('Error loading filter data: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load filter options: $e')),
        );
      }
    } finally {
      setState(() => _isLoadingData = false);
    }
  }

  // ✅ تطبيق الفلترة
  void _applyFilters() {
    final minCapacity = _minCapacityController.text.isEmpty
        ? null
        : int.tryParse(_minCapacityController.text);
    final maxCapacity = _maxCapacityController.text.isEmpty
        ? null
        : int.tryParse(_maxCapacityController.text);

    widget.onApplyFilters(
      minCapacity: minCapacity,
      maxCapacity: maxCapacity,
      hallTypeId: _selectedHallTypeId,
      facultyId: _selectedFacultyId,
      dayId: _selectedDayId,
      timeSlotId: _selectedTimeSlotId,
      isAvailable: _selectedIsAvailable,
    );
  }

  // ✅ مسح كل الفلاتر
  void _clearAllFilters() {
    setState(() {
      _minCapacityController.clear();
      _maxCapacityController.clear();
      _selectedHallTypeId = null;
      _selectedFacultyId = null;
      _selectedDayId = null;
      _selectedTimeSlotId = null;
      _selectedIsAvailable = null;
    });

    // تطبيق الفلترة الفاضية (إعادة تحميل كل البيانات)
    _applyFilters();
  }

  @override
  void dispose() {
    _minCapacityController.dispose();
    _maxCapacityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingData) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ==================== CAPACITY SECTION ====================
        Text(
          AppLocalizations.of(context)!.capacityRange,
          style: AppTextStyles.titleMedium(
            context,
          ).copyWith(fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        12.h.ph,
        Row(
          children: [
            Expanded(
              child: CustomTextFormField(
                onChanged: (value) => _applyFilters(),
                controller: _minCapacityController,
                hintText: AppLocalizations.of(context)!.min,
                keyboardType: TextInputType.number,
                prefixIcon: const Icon(Icons.arrow_upward, size: 18),
              ),
            ),
            16.w.pw,
            Expanded(
              child: CustomTextFormField(
                onChanged: (value) => _applyFilters(),
                controller: _maxCapacityController,
                hintText: AppLocalizations.of(context)!.max,
                keyboardType: TextInputType.number,
                prefixIcon: const Icon(Icons.arrow_downward, size: 18),
              ),
            ),
          ],
        ),

        24.h.ph,

        // ==================== HALL TYPE ====================
        _buildDropdownSection(
          title: AppLocalizations.of(context)!.hallType,
          icon: Icons.category_outlined,
          value: _selectedHallTypeId,
          items: [
            DropdownMenuItem<int?>(
              value: null,
              child: Text(AppLocalizations.of(context)!.allTypes),
            ),
            ..._hallTypes.map(
              (type) => DropdownMenuItem<int?>(
                value: type.typeId,
                child: Text(type.typeName),
              ),
            ),
          ],
          onChanged: (value) => setState(() => _selectedHallTypeId = value),
        ),

        16.h.ph,

        // ==================== FACULTY ====================
        _buildDropdownSection(
          title: AppLocalizations.of(context)!.faculty,
          icon: Icons.school_outlined,
          value: _selectedFacultyId,
          items: [
            DropdownMenuItem<int?>(
              value: null,
              child: Text(AppLocalizations.of(context)!.allFaculties),
            ),
            ...widget.faculties.map(
              (faculty) => DropdownMenuItem<int?>(
                value: faculty['id'] as int,
                child: Text(faculty['name'] as String),
              ),
            ),
          ],
          onChanged: (value) => setState(() => _selectedFacultyId = value),
        ),

        16.h.ph,

        // ==================== DAY & TIME SLOT ROW ====================
        Row(
          children: [
            Expanded(
              child: _buildDropdownSection(
                title: AppLocalizations.of(context)!.day,
                icon: Icons.calendar_today_outlined,
                value: _selectedDayId,
                items: [
                  DropdownMenuItem<int?>(
                    value: null,
                    child: Text(AppLocalizations.of(context)!.allDays),
                  ),
                  ..._days.map(
                    (day) => DropdownMenuItem<int?>(
                      value: day.id,
                      child: Text(day.name),
                    ),
                  ),
                ],
                onChanged: (value) => setState(() => _selectedDayId = value),
              ),
            ),
            16.w.pw,
            Expanded(
              child: _buildDropdownSection(
                title: AppLocalizations.of(context)!.timeSlot,
                icon: Icons.access_time_outlined,
                value: _selectedTimeSlotId,
                items: [
                  DropdownMenuItem<int?>(
                    value: null,
                    child: Text(AppLocalizations.of(context)!.allSlots),
                  ),
                  ..._timeSlots.map(
                    (slot) => DropdownMenuItem<int?>(
                      value: slot.id,
                      child: Text(slot.displayTime),
                    ),
                  ),
                ],
                onChanged: (value) =>
                    setState(() => _selectedTimeSlotId = value),
              ),
            ),
          ],
        ),

        16.h.ph,

        // ==================== AVAILABILITY ====================
        _buildDropdownSection(
          title: AppLocalizations.of(context)!.availability,
          icon: Icons.check_circle_outline,
          value: _selectedIsAvailable,
          items: [
            DropdownMenuItem<bool?>(
              value: null,
              child: Text(AppLocalizations.of(context)!.allStatus),
            ),
            DropdownMenuItem<bool?>(
              value: true,
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 16),
                  const SizedBox(width: 8),
                  Text(AppLocalizations.of(context)!.available),
                ],
              ),
            ),
            DropdownMenuItem<bool?>(
              value: false,
              child: Row(
                children: [
                  const Icon(Icons.cancel, color: Colors.red, size: 16),
                  const SizedBox(width: 8),
                  Text(AppLocalizations.of(context)!.occupied),
                ],
              ),
            ),
          ],
          onChanged: (value) => setState(() => _selectedIsAvailable = value),
        ),

        32.h.ph,

        // ==================== ACTION BUTTONS ====================
        Row(
          children: [
            Expanded(
              child: GeneralButton(
                onPressed: _applyFilters,
                text: AppLocalizations.of(context)!.applyFilters,
                icon: const Icon(Icons.filter_alt, color: Colors.white),
              ),
            ),
            16.w.pw,
            OutlinedButton.icon(
              onPressed: _clearAllFilters,
              icon: const Icon(Icons.clear_all, size: 20),
              label: Text(AppLocalizations.of(context)!.clear),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryBlue,
                side: const BorderSide(color: AppColors.primaryBlue),
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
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

  // ✅ Helper widget للـ Dropdown sections
  Widget _buildDropdownSection<T>({
    required String title,
    required IconData icon,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required Function(T?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18.sp, color: AppColors.primaryBlue),
            8.w.pw,
            Text(
              title,
              style: AppTextStyles.bodyLarge(
                context,
              ).copyWith(fontWeight: FontWeight.w600, color: Colors.black87),
            ),
          ],
        ),
        12.h.ph,
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              isExpanded: true,
              value: value,
              icon: const Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.primaryBlue,
              ),
              style: AppTextStyles.bodyMedium(
                context,
              ).copyWith(color: Colors.black87),
              dropdownColor: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              items: items,
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
