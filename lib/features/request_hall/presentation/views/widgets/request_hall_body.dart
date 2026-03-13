import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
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
  // ========== Controllers ==========
  final TextEditingController _doctorNameController = TextEditingController();
  final TextEditingController _subjectNameController = TextEditingController();
  final TextEditingController _capacityController = TextEditingController();
  late final RequestsService _service;

  // ========== Purpose Options ==========
  List<String> get _purposeOptions => [
    AppLocalizations.of(context)!.midterm,
    AppLocalizations.of(context)!.finalText,
    AppLocalizations.of(context)!.conference,
    AppLocalizations.of(context)!.studySchedule,
  ];

  // ========== Selected Values ==========
  String? _selectedPurpose;
  HallTypeModel? _selectedHallType;
  DayModel? _selectedDay;
  TimeSlotModel? _selectedTimeSlot;

  // ========== Lists من الـ API ==========
  List<HallTypeModel> _hallTypes = [];
  List<DayModel> _days = [];
  List<TimeSlotModel> _timeSlots = [];

  // ========== Loading States ==========
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  bool _isLoadingTypes = true;
  bool _isLoadingDays = true;
  bool _isLoadingSlots = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _service = RequestsService(getIt<ApiService>());
    _loadAllData();
  }

  @override
  void dispose() {
    _doctorNameController.dispose();
    _subjectNameController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  Future<void> _loadAllData() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _hasError = false;
        _errorMessage = '';
      });
    }

    try {
      await Future.wait([_loadHallTypes(), _loadDays(), _loadTimeSlots()]);
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
          _errorMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    }
  }

  Future<void> _loadHallTypes() async {
    try {
      if (mounted) {
        setState(() => _isLoadingTypes = true);
      }
      final types = await _service.getAllTypes();
      if (mounted) {
        setState(() {
          _hallTypes = types;
          _isLoadingTypes = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingTypes = false);
        _handleError(AppLocalizations.of(context)!.failedToLoadHallTypes, e);
      }
    }
  }

  void _handleError(String message, dynamic error) {
    if (mounted) {
      setState(() {
        _hasError = true;
        _errorMessage = error.toString().replaceAll('Exception: ', '');
      });
      AppSnackBar.error(context, '$message: $_errorMessage');
    }
  }

  Future<void> _loadDays() async {
    try {
      if (mounted) {
        setState(() => _isLoadingDays = true);
      }
      final days = await _service.getAllDays();
      if (mounted) {
        setState(() {
          _days = days;
          _isLoadingDays = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingDays = false);
        _handleError(AppLocalizations.of(context)!.failedToLoadDays, e);
      }
    }
  }

  Future<void> _loadTimeSlots() async {
    try {
      if (mounted) {
        setState(() => _isLoadingSlots = true);
      }
      final slots = await _service.getAllSlots();
      if (mounted) {
        setState(() {
          _timeSlots = slots;
          _isLoadingSlots = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingSlots = false);
        _handleError(AppLocalizations.of(context)!.failedToLoadTimeSlots, e);
      }
    }
  }

  bool _validateForm() {
    if (_selectedPurpose == null || _selectedPurpose!.isEmpty) {
      AppSnackBar.warning(
        context,
        AppLocalizations.of(context)!.pleaseSelectPurpose,
      );
      return false;
    }
    if (_doctorNameController.text.trim().isEmpty) {
      AppSnackBar.warning(
        context,
        AppLocalizations.of(context)!.pleaseEnterDoctorName,
      );
      return false;
    }
    if (_subjectNameController.text.trim().isEmpty) {
      AppSnackBar.warning(
        context,
        AppLocalizations.of(context)!.pleaseEnterSubjectName,
      );
      return false;
    }
    if (_capacityController.text.trim().isEmpty) {
      AppSnackBar.warning(
        context,
        AppLocalizations.of(context)!.pleaseEnterCapacity,
      );
      return false;
    }
    final capacity = int.tryParse(_capacityController.text.trim());
    if (capacity == null || capacity <= 0) {
      AppSnackBar.warning(
        context,
        AppLocalizations.of(context)!.pleaseEnterAValidCapacity,
      );
      return false;
    }
    if (_selectedHallType == null) {
      AppSnackBar.warning(
        context,
        AppLocalizations.of(context)!.pleaseSelectHallType,
      );
      return false;
    }
    if (_selectedDay == null) {
      AppSnackBar.warning(
        context,
        AppLocalizations.of(context)!.pleaseSelectDay,
      );
      return false;
    }
    if (_selectedTimeSlot == null) {
      AppSnackBar.warning(
        context,
        AppLocalizations.of(context)!.pleaseSelectTimeSlot,
      );
      return false;
    }
    return true;
  }

  Future<void> _submitRequest() async {
    if (!_validateForm()) return;

    setState(() => _isSubmitting = true);

    try {
      final request = HallRequestModel(
        purpose: _selectedPurpose!,
        hallTypeId: _selectedHallType!.typeId,
        dayId: _selectedDay!.id,
        timeSlotId: _selectedTimeSlot!.id,
        capacity: int.parse(_capacityController.text.trim()),
        instName: _doctorNameController.text.trim(),
        subjectName: _subjectNameController.text.trim(),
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
      setState(() => _isSubmitting = false);
    }
  }

  void _resetForm() {
    _doctorNameController.clear();
    _subjectNameController.clear();
    _capacityController.clear();
    setState(() {
      _selectedPurpose = null;
      _selectedHallType = null;
      _selectedDay = null;
      _selectedTimeSlot = null;
    });
  }

  // ========== حقل النصوص ==========
  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
    int? maxLength,
    List<TextInputFormatter>? inputFormatters,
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
        SizedBox(height: 8.h),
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
            inputFormatters: inputFormatters,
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
        SizedBox(height: 24.h),
      ],
    );
  }

  // ========== حقل Dropdown للـ String (Purpose) ==========
  Widget _buildPurposeDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.purpose,
          style: AppTextStyles.titleMedium(
            context,
          ).copyWith(color: AppColors.black, fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 8.h),
        Container(
          width: 1060.w,
          height: 56.h,
          decoration: BoxDecoration(
            color: const Color(0xFFF2F1F1),
            border: Border.all(color: const Color(0xFFCECECE)),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: DropdownButtonFormField<String>(
            initialValue: _selectedPurpose,
            onChanged: (value) => setState(() => _selectedPurpose = value),
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
              hintText: AppLocalizations.of(context)!.choosePurpose,
              hintStyle: AppTextStyles.bodyMedium(
                context,
              ).copyWith(color: const Color(0xFF7E7E7E)),
            ),
            items: _purposeOptions.map((String purpose) {
              return DropdownMenuItem<String>(
                value: purpose,
                child: Text(
                  purpose,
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
        SizedBox(height: 24.h),
      ],
    );
  }

  // ========== حقل Dropdown للموديلات ==========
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
        SizedBox(height: 8.h),
        Container(
          width: 1060.w,
          height: 56.h,
          decoration: BoxDecoration(
            color: const Color(0xFFF2F1F1),
            border: Border.all(color: const Color(0xFFCECECE)),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primaryBlue,
                  ),
                )
              : items.isEmpty
              ? Center(
                  child: Text(
                    AppLocalizations.of(context)!.noDataAvailable,
                    style: AppTextStyles.bodyMedium(
                      context,
                    ).copyWith(color: const Color(0xFF7E7E7E)),
                  ),
                )
              : DropdownButtonFormField<T>(
                  initialValue: value,
                  onChanged: onChanged,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
                    hintText: hint,
                    hintStyle: AppTextStyles.bodyMedium(
                      context,
                    ).copyWith(color: const Color(0xFF7E7E7E)),
                  ),
                  items: items.map((T item) {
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
        SizedBox(height: 24.h),
      ],
    );
  }

  Widget _buildLoadingState() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 48),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.failedToLoadData,
            style: AppTextStyles.titleMedium(
              context,
            ).copyWith(color: Colors.red, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            _errorMessage.isNotEmpty
                ? _errorMessage
                : AppLocalizations.of(
                    context,
                  )!.anErrorOccurredWhileLoadingTheData,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium(
              context,
            ).copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _loadAllData,
            icon: const Icon(Icons.refresh),
            label: Text(AppLocalizations.of(context)!.retry),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingState();
    }

    if (_hasError) {
      return _buildErrorState();
    }

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.meeting_room_rounded,
                size: 32.sp,
                color: AppColors.primaryBlue,
              ),
              SizedBox(width: 12.w),
              Text(
                AppLocalizations.of(context)!.newHallRequest,
                style: AppTextStyles.titleLarge(context).copyWith(
                  color: AppColors.black,
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            AppLocalizations.of(
              context,
            )!.fillInTheDetailsBelowToRequestAHallFromA,
            style: AppTextStyles.bodyMedium(
              context,
            ).copyWith(color: const Color(0xFF7E7E7E)),
          ),
          SizedBox(height: 32.h),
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
                // ========== Purpose Dropdown ==========
                _buildPurposeDropdown(),

                // ========== Doctor Name Field ==========
                _buildTextField(
                  label: AppLocalizations.of(context)!.doctorName,
                  controller: _doctorNameController,
                  hint: AppLocalizations.of(context)!.enterDoctorName,
                  maxLength: 100,
                ),

                // ========== Subject Name Field ==========
                _buildTextField(
                  label: AppLocalizations.of(context)!.subjectName,
                  controller: _subjectNameController,
                  hint: AppLocalizations.of(context)!.enterSubjectName,
                  maxLength: 100,
                ),

                // ========== Capacity Field ==========
                _buildTextField(
                  label: AppLocalizations.of(context)!.capacity,
                  controller: _capacityController,
                  hint: AppLocalizations.of(
                    context,
                  )!.enterHallCapacityNumberOfPeople,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),

                // ========== Hall Type Dropdown ==========
                _buildDropdown<HallTypeModel>(
                  label: AppLocalizations.of(context)!.hallType,
                  value: _selectedHallType,
                  items: _hallTypes,
                  itemLabel: (type) => type.typeName,
                  onChanged: (value) =>
                      setState(() => _selectedHallType = value),
                  hint: AppLocalizations.of(context)!.chooseHallType,
                  isLoading: _isLoadingTypes,
                ),

                // ========== Day Dropdown ==========
                _buildDropdown<DayModel>(
                  label: AppLocalizations.of(context)!.day,
                  value: _selectedDay,
                  items: _days,
                  itemLabel: (day) => day.name,
                  onChanged: (value) => setState(() => _selectedDay = value),
                  hint: AppLocalizations.of(context)!.chooseDay,
                  isLoading: _isLoadingDays,
                ),

                // ========== Time Slot Dropdown ==========
                _buildDropdown<TimeSlotModel>(
                  label: AppLocalizations.of(context)!.timePeriod,
                  value: _selectedTimeSlot,
                  items: _timeSlots,
                  itemLabel: (slot) => slot.displayTime,
                  onChanged: (value) =>
                      setState(() => _selectedTimeSlot = value),
                  hint: AppLocalizations.of(context)!.chooseTimeSlot,
                  isLoading: _isLoadingSlots,
                ),
              ],
            ),
          ),
          SizedBox(height: 32.h),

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
                  child: _isSubmitting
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
                            SizedBox(width: 8.w),
                            Text(
                              AppLocalizations.of(context)!.sendRequest,
                              style: AppTextStyles.bodyLarge(context).copyWith(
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
