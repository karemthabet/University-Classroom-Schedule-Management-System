// lib/features/request_hall/presentation/pages/request_hall_body.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/features/request_hall/data/models/hall_type_model.dart';
import 'package:whatsapp/features/request_hall/data/models/day_model.dart';
import 'package:whatsapp/features/request_hall/data/models/time_slot_model.dart';
import 'package:whatsapp/features/request_hall/data/models/hall_request_model.dart';
import 'package:whatsapp/features/request_hall/data/service/hall_request_service.dart';

class RequestHallBody extends StatefulWidget {
  const RequestHallBody({super.key});

  @override
  State<RequestHallBody> createState() => _RequestHallBodyState();
}

class _RequestHallBodyState extends State<RequestHallBody> {
  // ========== Controllers ==========
  final TextEditingController _purposeController = TextEditingController();
  final TextEditingController _capacityController = TextEditingController();
  late final HallRequestService _service;

  // ========== Selected Values ==========
  HallTypeModel? _selectedHallType;
  DayModel? _selectedDay;
  TimeSlotModel? _selectedTimeSlot;

  // ========== Lists من الـ API ==========
  List<HallTypeModel> _hallTypes = [];
  List<DayModel> _days = [];
  List<TimeSlotModel> _timeSlots = [];

  // ========== Loading States ==========
  bool _isLoadingTypes = true;
  bool _isLoadingDays = true;
  bool _isLoadingSlots = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _service = HallRequestService(getIt<ApiService>()); 

    _loadAllData();
  }

  @override
  void dispose() {
    _purposeController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  // ========== تحميل كل البيانات من الـ API ==========
  Future<void> _loadAllData() async {
    await Future.wait([_loadHallTypes(), _loadDays(), _loadTimeSlots()]);
  }

  // ========== جلب أنواع القاعات ==========
  Future<void> _loadHallTypes() async {
    try {
      setState(() => _isLoadingTypes = true);
      final types = await _service.getAllTypes();
      setState(() {
        _hallTypes = types;
        _isLoadingTypes = false;
      });
    } catch (e) {
      setState(() => _isLoadingTypes = false);
      AppSnackBar.error(context, 'failed to load hall Types');
    }
  }

  // ========== جلب الأيام ==========
  Future<void> _loadDays() async {
    try {
      setState(() => _isLoadingDays = true);
      final days = await _service.getAllDays();
      setState(() {
        _days = days;
        _isLoadingDays = false;
      });
    } catch (e) {
      setState(() => _isLoadingDays = false);
      AppSnackBar.error(context, 'failed to load days');
    }
  }

  // ========== جلب الفترات الزمنية ==========
  Future<void> _loadTimeSlots() async {
    try {
      setState(() => _isLoadingSlots = true);
      final slots = await _service.getAllSlots();
      setState(() {
        _timeSlots = slots;
        _isLoadingSlots = false;
      });
    } catch (e) {
      setState(() => _isLoadingSlots = false);
      AppSnackBar.error(context, 'failed to load time slots');
    }
  }

  // ========== التحقق من صحة البيانات ==========
  bool _validateForm() {
    if (_purposeController.text.trim().isEmpty) {
      AppSnackBar.warning(context, 'please enter purpose ');
      return false;
    }
    if (_capacityController.text.trim().isEmpty) {
     AppSnackBar.warning(context, 'please enter capacity ');
      return false;
    }
    final capacity = int.tryParse(_capacityController.text.trim());
    if (capacity == null || capacity <= 0) {
      AppSnackBar.warning(context, 'please enter valid capacity ');
      return false;
    }
    if (_selectedHallType == null) {
     AppSnackBar.warning(context, 'please select hall Type');
      return false;
    }
    if (_selectedDay == null) {
      AppSnackBar.warning(context, 'Please select day');
      return false;
    }
    if (_selectedTimeSlot == null) {
      AppSnackBar.warning(context, 'Please select time slot');
      return false;
    }
    return true;
  }

  // ========== إرسال الطلب ==========
  Future<void> _submitRequest() async {
    if (!_validateForm()) return;

    setState(() => _isSubmitting = true);

    try {
      final request = HallRequestModel(
        purpose: _purposeController.text.trim(),
        hallTypeId: _selectedHallType!.typeId,
        dayId: _selectedDay!.id,
        timeSlotId: _selectedTimeSlot!.id,
        capacity: int.parse(_capacityController.text.trim()),
      );

      final success = await _service.createHallRequest(request);

      if (success) {
      AppSnackBar.success(context, 'Request submitted successfully!');
        _resetForm();
      } else {
        AppSnackBar.error(context, 'Failed to Submit Request');
      }
    } catch (e) {
      AppSnackBar.error(context, 'Error: $e');
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  void _resetForm() {
    _purposeController.clear();
    _capacityController.clear();
    setState(() {
      _selectedHallType = null;
      _selectedDay = null;
      _selectedTimeSlot = null;
    });
  }





  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
    int? maxLength,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.titleMedium(
            context,
          ).copyWith(color: AppColors.black, fontWeight: FontWeight.w600),
        ),
        8.ph,
        Container(
          width: 1060.w,
          decoration: BoxDecoration(
            color: const Color(0xFFF2F1F1),
            border: Border.all(color: const Color(0xFFCECECE)),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLength: maxLength,
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 16.h,
              ),
              hintText: hint,
              hintStyle: AppTextStyles.bodyMedium(
                context,
              ).copyWith(color: const Color(0xFF7E7E7E)),
              counterText: '',
            ),
            style: AppTextStyles.bodyMedium(
              context,
            ).copyWith(color: AppColors.black),
          ),
        ),
        24.ph,
      ],
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T? value,
    required List<T> items,
    required String Function(T) itemLabel,
    required Function(T?) onChanged,
    required String hint,
    required bool isLoading,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.titleMedium(
            context,
          ).copyWith(color: AppColors.black, fontWeight: FontWeight.w600),
        ),
        8.ph,
        Container(
          width: 1060.w,
          height: 56.h,
          decoration: BoxDecoration(
            color: const Color(0xFFF2F1F1),
            border: Border.all(color: const Color(0xFFCECECE)),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child:
              isLoading
                  ? Center(
                    child: SizedBox(
                      width: 20.w,
                      height: 20.h,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  )
                  : items.isEmpty
                  ? Center(
                    child: Text(
                      'No data available',
                      style: AppTextStyles.bodyMedium(
                        context,
                      ).copyWith(color: const Color(0xFF7E7E7E)),
                    ),
                  )
                  : DropdownButtonFormField<T>(
                    value: value,
                    onChanged: onChanged,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
                      hintText: hint,
                      hintStyle: AppTextStyles.bodyMedium(
                        context,
                      ).copyWith(color: const Color(0xFF7E7E7E)),
                    ),
                    items:
                        items.map((T item) {
                          return DropdownMenuItem<T>(
                            value: item,
                            child: Text(
                              itemLabel(item),
                              style: AppTextStyles.bodyMedium(
                                context,
                              ).copyWith(color: AppColors.black),
                            ),
                          );
                        }).toList(),
                    icon: Padding(
                      padding: EdgeInsets.only(right: 16.w),
                      child: const Icon(
                        Icons.arrow_drop_down,
                        color: Color(0xFF7E7E7E),
                      ),
                    ),
                  ),
        ),
        24.ph,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.meeting_room_rounded,
                    size: 32.sp,
                    color: AppColors.primaryBlue,
                  ),
                  12.pw,
                  Text(
                    'New Hall Request',
                    style: AppTextStyles.titleLarge(context).copyWith(
                      color: AppColors.black,
                      fontSize: 24.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              12.ph,
              Text(
                'Fill in the details below to request a hall from administration',
                style: AppTextStyles.bodyMedium(
                  context,
                ).copyWith(color: const Color(0xFF7E7E7E)),
              ),
            ],
          ),
          32.ph,

          Container(
            width: double.infinity,
            padding: EdgeInsets.all(32.w),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFE0E0E0)),
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                // ========== Purpose Field ==========
                _buildTextField(
                  label: 'Purpose ',
                  controller: _purposeController,
                  hint: 'Enter the purpose of the hall request',
                  maxLength: 200,
                ),

                // ========== Capacity Field ==========
                _buildTextField(
                  label: 'Capacity ',
                  controller: _capacityController,
                  hint: 'Enter hall capacity (number of people)',
                  keyboardType: TextInputType.number,
                ),

                // ========== Hall Type Dropdown ==========
                _buildDropdown<HallTypeModel>(
                  label: 'Hall Type ',
                  value: _selectedHallType,
                  items: _hallTypes,
                  itemLabel: (type) => type.typeName,
                  onChanged:
                      (value) => setState(() => _selectedHallType = value),
                  hint: 'Choose Hall Type',
                  isLoading: _isLoadingTypes,
                ),

                // ========== Day Dropdown ==========
                _buildDropdown<DayModel>(
                  label: 'Day ',
                  value: _selectedDay,
                  items: _days,
                  itemLabel: (day) => day.name,
                  onChanged: (value) => setState(() => _selectedDay = value),
                  hint: 'Choose Day',
                  isLoading: _isLoadingDays,
                ),

                // ========== Time Slot Dropdown ==========
                _buildDropdown<TimeSlotModel>(
                  label: 'Time Period ',
                  value: _selectedTimeSlot,
                  items: _timeSlots,
                  itemLabel: (slot) => slot.displayTime,
                  onChanged:
                      (value) => setState(() => _selectedTimeSlot = value),
                  hint: 'Choose Time Slot',
                  isLoading: _isLoadingSlots,
                ),
              ],
            ),
          ),
          32.ph,

          // ========== Submit Button ==========
          Center(
            child: Container(
              width: 1060.w,
              padding: EdgeInsets.symmetric(horizontal: 32.w),
              child: SizedBox(
                width: double.infinity,
                height: 56.h,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitRequest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    disabledBackgroundColor: Colors.grey,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    elevation: 2,
                  ),
                  child:
                      _isSubmitting
                          ? SizedBox(
                            width: 24.w,
                            height: 24.h,
                            child: const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                          : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.send, color: Colors.white),
                              8.pw,
                              Text(
                                'Send Request',
                                style: AppTextStyles.bodyLarge(
                                  context,
                                ).copyWith(
                                  color: AppColors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
