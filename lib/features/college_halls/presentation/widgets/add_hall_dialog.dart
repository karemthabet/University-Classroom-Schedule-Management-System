import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/widgets/custom_text_form_field.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_cubit.dart';
import 'package:whatsapp/features/request_hall/data/models/hall_type_model.dart';
import 'package:whatsapp/features/requests/data/services/request_service.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class AddHallDialog extends StatefulWidget {
  const AddHallDialog({
    super.key,
    this.facultyId,
    this.allFaculties = const [],
  });

  final int? facultyId;
  final List<Map<String, dynamic>> allFaculties;

  @override
  State<AddHallDialog> createState() => _AddHallDialogState();
}

class _AddHallDialogState extends State<AddHallDialog> {
  final _formKey = GlobalKey<FormState>();
  final _requestsService = getIt<RequestsService>();

  final _hallNumberController = TextEditingController();
  final _capacityController = TextEditingController();

  int? _selectedHallTypeId;
  String? _selectedFacultyName;

  List<HallTypeModel> _hallTypes = [];
  bool _isLoadingTypes = false;
  bool _isSubmitting = false;

  Map<String, int> get _faculties => {
    AppLocalizations.of(context)!.facultyOfMedicineAndSurgery: 1,
    AppLocalizations.of(context)!.facultyOfDentistry: 2,
    AppLocalizations.of(context)!.facultyOfPharmacy: 3,
    AppLocalizations.of(context)!.facultyOfPhysicalTherapy: 4,
    AppLocalizations.of(context)!.facultyOfAppliedHealthSciencesTechnology: 5,
    AppLocalizations.of(context)!.facultyOfNursing: 6,
    AppLocalizations.of(context)!.facultyOfEngineering: 7,
    AppLocalizations.of(context)!.facultyOfInformationSystemsAndComputerSc: 8,
    AppLocalizations.of(context)!.facultyOfAppliedArts: 9,
    AppLocalizations.of(context)!.facultyOfEconomics: 10,
    AppLocalizations.of(context)!.facultyOfLanguagesAndTranslation: 11,
    AppLocalizations.of(context)!.facultyOfMediaAndCommunicationArts: 12,
    AppLocalizations.of(context)!.facultyOfEducation: 13,
    AppLocalizations.of(context)!.facultyOfTourismAndHotels: 14,
  };

  bool _isInit = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInit) {
      if (widget.facultyId != null) {
        _selectedFacultyName = _faculties.entries
            .firstWhere(
              (entry) => entry.value == widget.facultyId,
              orElse: () => const MapEntry('', 0),
            )
            .key;
        if (_selectedFacultyName!.isEmpty) _selectedFacultyName = null;
      }
      _isInit = true;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadHallTypes();
  }

  @override
  void dispose() {
    _hallNumberController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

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
        AppSnackBar.error(context, 'Failed to load hall types: $e');
      }
    }
  }

  Future<void> _saveHall() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedHallTypeId == null) {
      AppSnackBar.warning(
        context,
        AppLocalizations.of(context)!.pleaseSelectAHallType,
      );
      return;
    }

    if (_selectedFacultyName == null) {
      AppSnackBar.warning(
        context,
        AppLocalizations.of(context)!.pleaseSelectAFaculty,
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final facultyId = _faculties[_selectedFacultyName]!;

      await context.read<CollegeHallsCubit>().createHall(
        number: _hallNumberController.text.trim(),
        capacityOfStudy: int.parse(_capacityController.text.trim()),
        hallTypeId: _selectedHallTypeId!,
        primaryFacultyId: facultyId,
      );

      if (mounted) {
        // ✅ نرجع true عشان نعرف إن العملية نجحت
        Navigator.pop(context, true);
        AppSnackBar.success(
          context,
          AppLocalizations.of(context)!.hallAddedSuccessfully,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        AppSnackBar.error(context, 'Failed to add hall: $e');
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
                        color: AppColors.primaryBlue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        Icons.add_business,
                        color: AppColors.primaryBlue,
                        size: 28.sp,
                      ),
                    ),
                    16.w.pw,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppLocalizations.of(context)!.addNewHall,
                            style: AppTextStyles.bodySmall(context).copyWith(
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF061023),
                            ),
                          ),
                          4.h.ph,
                          Text(
                            AppLocalizations.of(context)!.fillInTheDetailsBelow,
                            style: AppTextStyles.bodyMedium(
                              context,
                            ).copyWith(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.grey),
                      onPressed: _isSubmitting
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
                                label: AppLocalizations.of(context)!.hallNumber,
                                isRequired: true,
                                child: CustomTextFormField(
                                  controller: _hallNumberController,
                                  hintText: 'e.g., 102',
                                  keyboardType: TextInputType.text,
                                  enabled: !_isSubmitting,
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return AppLocalizations.of(
                                        context,
                                      )!.required;
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ),
                            24.w.pw,
                            Expanded(
                              child: _buildLabeledField(
                                label: AppLocalizations.of(context)!.capacity,
                                isRequired: true,
                                child: CustomTextFormField(
                                  controller: _capacityController,
                                  hintText: 'e.g., 50',
                                  keyboardType: TextInputType.number,
                                  enabled: !_isSubmitting,
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return AppLocalizations.of(
                                        context,
                                      )!.required;
                                    }
                                    final capacity = int.tryParse(value.trim());
                                    if (capacity == null || capacity <= 0) {
                                      return AppLocalizations.of(
                                        context,
                                      )!.invalid;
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
                                label: AppLocalizations.of(context)!.hallType,
                                isRequired: true,
                                child: _isLoadingTypes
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
                                        initialValue: _selectedHallTypeId,
                                        isExpanded: true,
                                        decoration: _dropdownDecoration(
                                          AppLocalizations.of(
                                            context,
                                          )!.selectHallType,
                                        ),
                                        items: _hallTypes.map((type) {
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
                                        onChanged: _isSubmitting
                                            ? null
                                            : (value) {
                                                setState(() {
                                                  _selectedHallTypeId = value;
                                                });
                                              },
                                        validator: (value) {
                                          if (value == null) {
                                            return AppLocalizations.of(
                                              context,
                                            )!.required;
                                          }
                                          return null;
                                        },
                                      ),
                              ),
                            ),
                            24.w.pw,
                            Expanded(
                              child: _buildLabeledField(
                                label: AppLocalizations.of(context)!.faculty,
                                isRequired: true,
                                child: DropdownButtonFormField<String>(
                                  initialValue: _selectedFacultyName,
                                  isExpanded: true,
                                  decoration: _dropdownDecoration(
                                    AppLocalizations.of(context)!.selectFaculty,
                                  ),
                                  items: _faculties.keys.map((faculty) {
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
                                  onChanged: _isSubmitting
                                      ? null
                                      : (value) {
                                          setState(() {
                                            _selectedFacultyName = value;
                                          });
                                        },
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return AppLocalizations.of(
                                        context,
                                      )!.required;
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
                        onPressed: _isSubmitting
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
                          AppLocalizations.of(context)!.cancel,
                          style: AppTextStyles.bodyLarge(
                            context,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    16.w.pw,
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isSubmitting ? null : _saveHall,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey[400],
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 16.h),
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
                            : Icon(Icons.check, size: 20.sp),
                        label: Text(
                          _isSubmitting
                              ? AppLocalizations.of(context)!.adding
                              : AppLocalizations.of(context)!.addHall,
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
