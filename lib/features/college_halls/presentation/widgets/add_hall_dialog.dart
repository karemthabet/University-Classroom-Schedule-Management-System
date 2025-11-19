import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/widgets/app_drop_down_field.dart';
import 'package:whatsapp/core/widgets/custom_text_form_field.dart';
import 'package:whatsapp/core/widgets/general_button.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_cubit.dart';
import 'package:whatsapp/features/request_hall/data/models/hall_type_model.dart';
import 'package:whatsapp/features/requests/data/services/request_service.dart';

class AddHallDialog extends StatefulWidget {
  const AddHallDialog({
    super.key,
    this.facultyId, // ✅ لو عايز تحدد الكلية مسبقاً
    this.allFaculties = const [], // ✅ قائمة الكليات المتاحة
  });

  final int? facultyId;
  final List<Map<String, dynamic>> allFaculties;

  @override
  State<AddHallDialog> createState() => _AddHallDialogState();
}

class _AddHallDialogState extends State<AddHallDialog> {
  final _formKey = GlobalKey<FormState>();
  final _requestsService = getIt<RequestsService>();

  // ✅ Controllers للـ Text Fields
  final _hallNumberController = TextEditingController();
  final _capacityController = TextEditingController();

  // ✅ Selected values للـ Dropdowns
  int? _selectedHallTypeId;
  int? _selectedFacultyId;

  // ✅ Data من الـ API
  List<HallTypeModel> _hallTypes = [];
  bool _isLoadingTypes = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _selectedFacultyId = widget.facultyId; // ✅ لو في facultyId محدد مسبقاً
    _loadHallTypes();
  }

  @override
  void dispose() {
    _hallNumberController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  // ✅ جلب أنواع القاعات من الـ API
  Future<void> _loadHallTypes() async {
    setState(() => _isLoadingTypes = true);
    try {
      final types = await _requestsService.getAllTypes();
      if (mounted) {
        setState(() {
          _hallTypes = types;
          _isLoadingTypes = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingTypes = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load hall types: $e'),
            backgroundColor: Colors.red[400],
          ),
        );
      }
    }
  }

  // ✅ حفظ القاعة
  Future<void> _saveHall() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedHallTypeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a hall type'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_selectedFacultyId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a faculty'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await context.read<CollegeHallsCubit>().createHall(
        number: _hallNumberController.text.trim(),
        capacityOfStudy: int.parse(_capacityController.text.trim()),
        hallTypeId: _selectedHallTypeId!,
        primaryFacultyId: _selectedFacultyId!,
      );

      if (mounted) {
        Navigator.pop(context, true); // ✅ نرجع true عشان نعرف إن العملية نجحت
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Hall added successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to add hall: $e'),
            backgroundColor: Colors.red[400],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
      backgroundColor: Colors.white,
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 600.w),
        child: Padding(
          padding: EdgeInsets.all(24.h),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ==================== HEADER ====================
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Add New Hall',
                        style: AppTextStyles.titleLarge(context).copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.grey),
                        onPressed: _isSubmitting 
                            ? null 
                            : () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  32.h.ph,

                  // ==================== ROW 1: Hall Number & Capacity ====================
                  Row(
                    children: [
                      Expanded(
                        child: _buildLabeledField(
                          label: 'Hall Number',
                          isRequired: true,
                          child: CustomTextFormField(
                            onChanged: (value) {
                              setState(() {
                                _hallNumberController.text = value;
                              });
                            },
                            controller: _hallNumberController,
                            hintText: 'e.g., 102',
                            keyboardType: TextInputType.text,
                            enabled: !_isSubmitting,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter hall number';
                              }
                              return null;
                            },
                          ),
                        ),
                      ),
                      32.w.pw,
                      Expanded(
                        child: _buildLabeledField(
                          label: 'Capacity',
                          isRequired: true,
                          child: CustomTextFormField(
                            onChanged: (value) {
                              setState(() {
                                _capacityController.text = value;
                              });
                            },
                            controller: _capacityController,
                            hintText: 'e.g., 50',
                            keyboardType: TextInputType.number,
                            enabled: !_isSubmitting,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter capacity';
                              }
                              final capacity = int.tryParse(value.trim());
                              if (capacity == null || capacity <= 0) {
                                return 'Enter valid capacity';
                              }
                              return null;
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  24.h.ph,

                  // ==================== ROW 2: Hall Type & Faculty ====================
                  Row(
                    children: [
                      Expanded(
                        child: _buildLabeledField(
                          label: 'Hall Type',
                          isRequired: true,
                          child: _isLoadingTypes
                              ? Container(
                                  height: 56.h,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[100],
                                    borderRadius: BorderRadius.circular(12.r),
                                    border: Border.all(
                                      color: Colors.grey[300]!,
                                    ),
                                  ),
                                  child: const Center(
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                )
                              : AppDropdownField<int>(
                                  backgroundColor: AppColors.white,
                                  value: _selectedHallTypeId,
                                  hintText: 'Select Type',
                                  enabled: !_isSubmitting,
                                  items: _hallTypes
                                      .map(
                                        (type) => DropdownMenuItem<int>(
                                          value: type.typeId,
                                          child: Text(type.typeName),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (value) {
                                    setState(() => _selectedHallTypeId = value);
                                  },
                                ),
                        ),
                      ),
                      32.w.pw,
                      Expanded(
                        child: _buildLabeledField(
                          label: 'Faculty',
                          isRequired: true,
                          child: widget.facultyId != null
                              ? Container(
                                  height: 56.h,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16.w,
                                    vertical: 16.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[100],
                                    borderRadius: BorderRadius.circular(12.r),
                                    border: Border.all(
                                      color: Colors.grey[300]!,
                                    ),
                                  ),
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      _getFacultyName(widget.facultyId!),
                                      style: AppTextStyles.bodyLarge(context),
                                    ),
                                  ),
                                )
                              : AppDropdownField<int>(
                                  backgroundColor: AppColors.white,
                                  value: _selectedFacultyId,
                                  hintText: 'Select Faculty',
                                  enabled: !_isSubmitting,
                                  items: widget.allFaculties
                                      .map(
                                        (faculty) => DropdownMenuItem<int>(
                                          value: faculty['id'] as int,
                                          child: Text(
                                            faculty['name'] as String,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (value) {
                                    setState(() => _selectedFacultyId = value);
                                  },
                                ),
                        ),
                      ),
                    ],
                  ),
                  32.h.ph,

                  // ==================== ACTION BUTTONS ====================
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // ✅ Cancel Button
                      SizedBox(
                        width: 170.w,
                        height: 56.h,
                        child: OutlinedButton(
                          onPressed: _isSubmitting 
                              ? null 
                              : () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.outlineInputBorder,
                            side: const  BorderSide(
                              color: AppColors.outlineInputBorder,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            disabledForegroundColor: Colors.grey,
                          ),
                          child: Text(
                            'Cancel',
                            style: AppTextStyles.bodyLarge(context).copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      32.w.pw,
                      // ✅ Add Hall Button
                      SizedBox(
                        width: 170.w,
                        height: 56.h,
                        child: ElevatedButton.icon(
                          onPressed: _isSubmitting ? null : _saveHall,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryBlue,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: Colors.grey[400],
                            disabledForegroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                          ),
                          icon: _isSubmitting
                              ? SizedBox(
                                  width: 20.w,
                                  height: 20.h,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : Icon(Icons.add, size: 20.sp),
                          label: Text(
                            _isSubmitting ? 'Adding...' : 'Add Hall',
                            style: AppTextStyles.bodyLarge(context).copyWith(
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ✅ Helper method لبناء الـ labeled fields
  Widget _buildLabeledField({
    required String label,
    required Widget child,
    bool isRequired = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: AppTextStyles.titleLarge(context).copyWith(
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
            if (isRequired) ...[
              4.w.pw,
              Text(
                '*',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
        8.h.ph,
        child,
      ],
    );
  }

  // ✅ Helper method للحصول على اسم الكلية
  String _getFacultyName(int facultyId) {
    try {
      final faculty = widget.allFaculties.firstWhere(
        (f) => f['id'] == facultyId,
      );
      return faculty['name'] as String;
    } catch (e) {
      return 'Unknown Faculty';
    }
  }
}

// ==================== استخدام الـ Dialog ====================
// في CollegeHallsView:

/*
GeneralButton(
  onPressed: () async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<CollegeHallsCubit>(),
        child: AddHallDialog(
          facultyId: widget.facultyId, // ✅ لو عايز تحدد الكلية
          allFaculties: widget.allFaculties, // ✅ قائمة الكليات
        ),
      ),
    );

    // ✅ لو العملية نجحت، نعيد تحميل القاعات
    if (result == true && mounted) {
      context.read<CollegeHallsCubit>().fetchHallsByCollege(
        facultyId: widget.facultyId,
      );
    }
  },
  text: 'Add New Hall',
  icon: const Icon(Icons.add, color: AppColors.white),
  isFullWidth: false,
  width: 180.w,
),
*/