import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/widgets/custom_text_form_field.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_cubit.dart';
import 'package:whatsapp/features/hall_details/data/models/hall_info.dart';
import 'package:whatsapp/features/request_hall/data/models/hall_type_model.dart';
import 'package:whatsapp/features/requests/data/services/request_service.dart';

class EditHallDialog extends StatefulWidget {
  const EditHallDialog({super.key, required this.hallInfo, this.facultyId});

  final HallInfo hallInfo;
  final int? facultyId;

  @override
  State<EditHallDialog> createState() => _EditHallDialogState();
}

class _EditHallDialogState extends State<EditHallDialog> {
  final _formKey = GlobalKey<FormState>();
  final _requestsService = getIt<RequestsService>();

  late final TextEditingController _hallNumberController =
      TextEditingController(text: widget.hallInfo.hallNumber);
  late final TextEditingController _capacityController = TextEditingController(
    text: widget.hallInfo.capacity,
  );

  int? _selectedHallTypeId;
  String? _selectedFacultyName;

  late String _originalHallNumber;
  late String _originalCapacity;
  late int? _originalHallTypeId;
  late String? _originalFacultyName;

  List<HallTypeModel> _hallTypes = [];
  bool _isLoadingTypes = false;
  bool _isSubmitting = false;

  static const Map<String, int> _faculties = {
    'Faculty of Medicine and Surgery': 1,
    'Faculty of Dentistry': 2,
    'Faculty of Pharmacy': 3,
    'Faculty of Physical Therapy': 4,
    'Faculty of Applied Health Sciences Technology': 5,
    'Faculty of Nursing': 6,
    'Faculty of Engineering': 7,
    'Faculty of Information Systems and Computer Science': 8,
    'Faculty of Applied Arts': 9,
    'Faculty of Economics': 10,
    'Faculty of Languages and Translation': 11,
    'Faculty of Media and Communication Arts': 12,
    'Faculty of Education': 13,
    'Faculty of Tourism and Hotels': 14,
  };

  @override
  void initState() {
    super.initState();

    // ✅ حفظ القيم الأصلية
    _originalHallNumber = widget.hallInfo.hallNumber;
    _originalCapacity = widget.hallInfo.capacity;

    // ✅ تهيئة القيم الأصلية للـ nullable fields
    _originalHallTypeId = null;
    _originalFacultyName = null;

    // ✅ تهيئة Faculty Name من widget.facultyId
    if (widget.facultyId != null) {
      _selectedFacultyName =
          _faculties.entries
              .firstWhere(
                (entry) => entry.value == widget.facultyId,
                orElse: () => _faculties.entries.first,
              )
              .key;
      _originalFacultyName = _selectedFacultyName;
    }

    _loadHallTypes();
  }

  @override
  void dispose() {
    _hallNumberController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  // ✅ التحقق من وجود تغييرات
  bool get _hasChanges {
    return _hallNumberController.text.trim() != _originalHallNumber ||
        _capacityController.text.trim() != _originalCapacity ||
        _selectedHallTypeId != _originalHallTypeId ||
        _selectedFacultyName != _originalFacultyName;
  }

  Future<void> _loadHallTypes() async {
    setState(() => _isLoadingTypes = true);
    try {
      final types = await _requestsService.getAllTypes();
      if (mounted) {
        setState(() {
          _hallTypes = types;
          // Match the current type name to typeId
          final currentType = types.firstWhere(
            (type) => type.typeName == widget.hallInfo.type,
            orElse: () => types.first,
          );
          _selectedHallTypeId = currentType.typeId;
          _originalHallTypeId = currentType.typeId; // ✅ حفظ القيمة الأصلية
          _isLoadingTypes = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingTypes = false);
        AppSnackBar.error(context, 'Failed to load hall types: $e');
      }
    }
  }

  Future<void> _updateHall() async {
    if (!_formKey.currentState!.validate()) return;

    // ✅ التحقق من وجود تغييرات قبل الإرسال
    if (!_hasChanges) {
      AppSnackBar.warning(context, 'No changes detected');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // ✅ بناء الـ parameters بناءً على التغييرات فقط
      final Map<String, dynamic> updates = {};

      // التحقق من كل حقل وإضافته فقط إذا تغير
      if (_hallNumberController.text.trim() != _originalHallNumber) {
        updates['number'] = _hallNumberController.text.trim();
      }

      if (_capacityController.text.trim() != _originalCapacity) {
        updates['capacityOfStudy'] = int.parse(_capacityController.text.trim());
      }

      if (_selectedHallTypeId != _originalHallTypeId) {
        updates['hallTypeId'] = _selectedHallTypeId;
      }

      if (_selectedFacultyName != _originalFacultyName) {
        final facultyId = _faculties[_selectedFacultyName]!;
        updates['primaryFacultyId'] = facultyId;
      }

      // ✅ استدعاء الـ update مع الحقول المتغيرة فقط
      await context.read<HallsCubit>().updateHall(
        id: widget.hallInfo.id,
        number: updates['number'],
        capacityOfStudy: updates['capacityOfStudy'],
        hallTypeId: updates['hallTypeId'],
        primaryFacultyId: updates['primaryFacultyId'],
      );

      if (mounted) {
        Navigator.pop(context, true);
        AppSnackBar.success(context, 'Hall Updated Successfully');

        if (widget.facultyId != null) {
          context.read<HallsCubit>().getHallsByPrimaryFacultyIdAsync(
            facultyId: widget.facultyId!,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        AppSnackBar.error(context, 'Failed to update hall: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      backgroundColor: Colors.white,
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 600.w, maxHeight: 700.h),
        child: Padding(
          padding: EdgeInsets.all(32.h),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ==================== HEADER ====================
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(12.h),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        Icons.edit,
                        color: Colors.orange[600],
                        size: 28.sp,
                      ),
                    ),
                    16.w.pw,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Edit Hall ${widget.hallInfo.hallNumber}',
                            style: AppTextStyles.bodySmall(context).copyWith(
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF061023),
                            ),
                          ),
                          4.h.ph,
                          Text(
                            'Update hall information',
                            style: AppTextStyles.bodyMedium(
                              context,
                            ).copyWith(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.grey),
                      onPressed:
                          _isSubmitting
                              ? null
                              : () => Navigator.pop(context, null),
                    ),
                  ],
                ),

                32.h.ph,
                Divider(color: Colors.grey.shade200, thickness: 1),
                24.h.ph,

                // ==================== FORM CONTENT ====================
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _buildLabeledField(
                                label: 'Hall Number',
                                isRequired: true,
                                child: CustomTextFormField(
                                  onChanged: (value) {
                                    setState(() {}); // ✅ Update UI عند التغيير
                                  },
                                  controller: _hallNumberController,
                                  hintText: 'e.g., 102',
                                  keyboardType: TextInputType.text,
                                  enabled: !_isSubmitting,
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Required';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ),
                            24.w.pw,
                            Expanded(
                              child: _buildLabeledField(
                                label: 'Capacity',
                                isRequired: true,
                                child: CustomTextFormField(
                                  onChanged: (value) {
                                    setState(() {}); // ✅ Update UI عند التغيير
                                  },
                                  controller: _capacityController,
                                  hintText: 'e.g., 50',
                                  keyboardType: TextInputType.number,
                                  enabled: !_isSubmitting,
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Required';
                                    }
                                    final capacity = int.tryParse(value.trim());
                                    if (capacity == null || capacity <= 0) {
                                      return 'Invalid';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                        24.h.ph,

                        Row(
                          children: [
                            Expanded(
                              child: _buildLabeledField(
                                label: 'Hall Type',
                                isRequired: true,
                                child:
                                    _isLoadingTypes
                                        ? Container(
                                          height: 56.h,
                                          decoration: BoxDecoration(
                                            color: Colors.grey[100],
                                            borderRadius: BorderRadius.circular(
                                              12.r,
                                            ),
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
                                        : DropdownButtonFormField<int>(
                                          value: _selectedHallTypeId,
                                          isExpanded: true,
                                          decoration: _dropdownDecoration(
                                            'Select Hall Type',
                                          ),
                                          items:
                                              _hallTypes.map((type) {
                                                return DropdownMenuItem<int>(
                                                  value: type.typeId,
                                                  child: Text(
                                                    type.typeName,
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                );
                                              }).toList(),
                                          onChanged:
                                              _isSubmitting
                                                  ? null
                                                  : (value) {
                                                    setState(() {
                                                      _selectedHallTypeId =
                                                          value;
                                                    });
                                                  },
                                          validator: (value) {
                                            if (value == null)
                                              return 'Required';
                                            return null;
                                          },
                                        ),
                              ),
                            ),
                            24.w.pw,
                            Expanded(
                              child: _buildLabeledField(
                                label: 'Faculty',
                                isRequired: true,
                                child: DropdownButtonFormField<String>(
                                  value: _selectedFacultyName,
                                  isExpanded: true,
                                  decoration: _dropdownDecoration(
                                    'Select Faculty',
                                  ),
                                  items:
                                      _faculties.keys.map((faculty) {
                                        return DropdownMenuItem<String>(
                                          value: faculty,
                                          child: Text(
                                            faculty,
                                            style: GoogleFonts.poppins(
                                              fontSize: 14,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        );
                                      }).toList(),
                                  onChanged:
                                      _isSubmitting
                                          ? null
                                          : (value) {
                                            setState(() {
                                              _selectedFacultyName = value;
                                            });
                                          },
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Required';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                24.h.ph,
                Divider(color: Colors.grey.shade200, thickness: 1),
                24.h.ph,

                // ==================== ACTION BUTTONS ====================
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed:
                            _isSubmitting
                                ? null
                                : () => Navigator.pop(context, null),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.grey.shade700,
                          side: BorderSide(
                            color: Colors.grey.shade300,
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                        ),
                        child: Text(
                          'Cancel',
                          style: AppTextStyles.bodyLarge(
                            context,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    16.w.pw,
                    Expanded(
                      child: ElevatedButton.icon(
                        // ✅ Disable الزرار لو مفيش تغييرات
                        onPressed:
                            (_isSubmitting || !_hasChanges)
                                ? null
                                : _updateHall,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange[600],
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey[300],
                          disabledForegroundColor: Colors.grey[500],
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                        ),
                        icon:
                            _isSubmitting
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
                                : Icon(Icons.check, size: 20.sp),
                        label: Text(
                          _isSubmitting ? 'Updating...' : 'Update Hall',
                          style: AppTextStyles.bodyLarge(context).copyWith(
                            fontWeight: FontWeight.w600,
                            color:
                                (_isSubmitting || !_hasChanges)
                                    ? Colors.grey[500]
                                    : Colors.white,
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
    );
  }

  InputDecoration _dropdownDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(
        color: const Color(0xFF7E7E7E),
        fontSize: 14,
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: Color(0xFFCECECE)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: Color(0xFFCECECE)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: Color(0xFF12527F), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
    );
  }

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
              style: AppTextStyles.bodyLarge(context).copyWith(
                fontWeight: FontWeight.w600,
                color: const Color(0xFF061023),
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
}
