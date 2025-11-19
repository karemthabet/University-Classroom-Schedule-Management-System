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

class AdvancedFiltersCard extends StatefulWidget {
  const AdvancedFiltersCard({
    super.key,
    required this.onApplyFilters,
    required this.facultyId, // ✅ إضافة facultyId
  });

  final Function({
    int? minCapacity,
    int? maxCapacity,
    int? hallTypeId,
    int? dayId,
    int? timeSlotId,
    bool? isAvailable,
  }) onApplyFilters;

  final int facultyId;

  @override
  State<AdvancedFiltersCard> createState() => _AdvancedFiltersCardState();
}

class _AdvancedFiltersCardState extends State<AdvancedFiltersCard> {
  final TextEditingController _minCapacityController = TextEditingController();
  final TextEditingController _maxCapacityController = TextEditingController();

  int? _selectedHallTypeId;
  int? _selectedDayId;
  int? _selectedTimeSlotId;
  bool? _selectedIsAvailable;

  bool _isLoadingData = false;
  bool _isExpanded = false; // ✅ عشان نتحكم في فتح وإغلاق الفلاتر

  List<HallTypeModel> _hallTypes = [];
  List<DayModel> _days = [];
  List<TimeSlotModel> _timeSlots = [];

  late final RequestsService _requestsService;

  @override
  void initState() {
    super.initState();
    _requestsService = getIt<RequestsService>();
    // ✅ هنا الحل: مش هنحمل البيانات في initState
    // هنحملها أول ما المستخدم يفتح الفلاتر
  }

  // ✅ تحميل البيانات بشكل lazy
  Future<void> _loadFilterData() async {
    // لو البيانات محملة قبل كده، مش هنحملها تاني
    if (_hallTypes.isNotEmpty || _isLoadingData) return;

    setState(() => _isLoadingData = true);

    try {
      final results = await Future.wait<dynamic>([
        _requestsService.getAllTypes(),
        _requestsService.getAllDays(),
        _requestsService.getAllSlots(),
      ]);

      if (mounted) {
        setState(() {
          _hallTypes = (results[0] as List).cast<HallTypeModel>().toList();
          _days = (results[1] as List).cast<DayModel>().toList();
          _timeSlots = (results[2] as List).cast<TimeSlotModel>().toList();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load filter options: $e'),
            backgroundColor: Colors.red[400],
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingData = false);
      }
    }
  }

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
      dayId: _selectedDayId,
      timeSlotId: _selectedTimeSlotId,
      isAvailable: _selectedIsAvailable,
    );
  }

  void _clearAllFilters() {
    setState(() {
      _minCapacityController.clear();
      _maxCapacityController.clear();
      _selectedHallTypeId = null;
      _selectedDayId = null;
      _selectedTimeSlotId = null;
      _selectedIsAvailable = null;
    });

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ✅ زر لفتح/إغلاق الفلاتر
        InkWell(
          onTap: () {
            setState(() => _isExpanded = !_isExpanded);
            // لما المستخدم يفتح الفلاتر، نحمل البيانات
            if (_isExpanded && _hallTypes.isEmpty) {
              _loadFilterData();
            }
          },
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      _isExpanded ? Icons.expand_less : Icons.expand_more,
                      color: AppColors.primaryBlue,
                    ),
                    8.w.pw,
                    Text(
                      _isExpanded ? 'Hide Filters' : 'Show Filters',
                      style: AppTextStyles.bodyLarge(context).copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ],
                ),
                if (_isLoadingData)
                  SizedBox(
                    width: 20.w,
                    height: 20.h,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
          ),
        ),

        // ✅ الفلاتر بتظهر بس لما المستخدم يفتحها
        if (_isExpanded) ...[
          24.h.ph,

          if (_isLoadingData)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: CircularProgressIndicator(),
              ),
            )
          else ...[
            // ==================== CAPACITY SECTION ====================
            Text(
              'Capacity Range',
              style: AppTextStyles.titleMedium(context).copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            12.h.ph,
            Row(
              children: [
                Expanded(
                  child: CustomTextFormField(
                    controller: _minCapacityController,
                    hintText: 'Min',
                    keyboardType: TextInputType.number,
                    prefixIcon: const Icon(Icons.arrow_upward, size: 18),
                  ),
                ),
                16.w.pw,
                Expanded(
                  child: CustomTextFormField(
                    controller: _maxCapacityController,
                    hintText: 'Max',
                    keyboardType: TextInputType.number,
                    prefixIcon: const Icon(Icons.arrow_downward, size: 18),
                  ),
                ),
              ],
            ),

            24.h.ph,

            // ==================== HALL TYPE ====================
            _buildDropdownSection(
              title: 'Hall Type',
              icon: Icons.category_outlined,
              value: _selectedHallTypeId,
              items: [
                const DropdownMenuItem<int?>(
                    value: null, child: Text('All Types')),
                ..._hallTypes.map((type) => DropdownMenuItem<int?>(
                      value: type.typeId,
                      child: Text(type.typeName),
                    )),
              ],
              onChanged: (value) => setState(() => _selectedHallTypeId = value),
            ),

            16.h.ph,

            // ==================== DAY & TIME SLOT ROW ====================
            Row(
              children: [
                Expanded(
                  child: _buildDropdownSection(
                    title: 'Day',
                    icon: Icons.calendar_today_outlined,
                    value: _selectedDayId,
                    items: [
                      const DropdownMenuItem<int?>(
                          value: null, child: Text('All Days')),
                      ..._days.map((day) => DropdownMenuItem<int?>(
                            value: day.id,
                            child: Text(day.name),
                          )),
                    ],
                    onChanged: (value) => setState(() => _selectedDayId = value),
                  ),
                ),
                16.w.pw,
                Expanded(
                  child: _buildDropdownSection(
                    title: 'Time Slot',
                    icon: Icons.access_time_outlined,
                    value: _selectedTimeSlotId,
                    items: [
                      const DropdownMenuItem<int?>(
                          value: null, child: Text('All Slots')),
                      ..._timeSlots.map((slot) => DropdownMenuItem<int?>(
                            value: slot.id,
                            child: Text(slot.displayTime),
                          )),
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
              title: 'Availability',
              icon: Icons.check_circle_outline,
              value: _selectedIsAvailable,
              items: [
                const DropdownMenuItem<bool?>(
                    value: null, child: Text('All Status')),
                const DropdownMenuItem<bool?>(
                  value: true,
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green, size: 16),
                      SizedBox(width: 8),
                      Text('Available'),
                    ],
                  ),
                ),
                const DropdownMenuItem<bool?>(
                  value: false,
                  child: Row(
                    children: [
                      Icon(Icons.cancel, color: Colors.red, size: 16),
                      SizedBox(width: 8),
                      Text('Occupied'),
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
                    text: 'Apply Filters',
                    icon: const Icon(Icons.filter_alt, color: Colors.white),
                  ),
                ),
                16.w.pw,
                OutlinedButton.icon(
                  onPressed: _clearAllFilters,
                  icon: const Icon(Icons.clear_all, size: 20),
                  label: const Text('Clear'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryBlue,
                    side: const BorderSide(color: AppColors.primaryBlue),
                    padding:
                        EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ],
    );
  }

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
              style: AppTextStyles.bodyLarge(context).copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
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
              style: AppTextStyles.bodyMedium(context).copyWith(
                color: Colors.black87,
              ),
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