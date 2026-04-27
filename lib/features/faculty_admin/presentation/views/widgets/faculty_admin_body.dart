import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/features/faculty_admin/data/models/create_account_request_model.dart';
import 'package:whatsapp/features/faculty_admin/data/models/update_user_request_model.dart';
import 'package:whatsapp/features/faculty_admin/data/models/user_model.dart';
import 'package:whatsapp/features/faculty_admin/presentation/cubit/create_cubit.dart';
import 'package:whatsapp/features/faculty_admin/presentation/cubit/create_state.dart';
import 'package:whatsapp/features/faculty_admin/presentation/cubit/faculty_admins_cubit.dart';
import 'package:whatsapp/features/faculty_admin/presentation/cubit/faculty_admins_state.dart';
import 'package:whatsapp/features/faculty_admin/presentation/views/widgets/build_action_button.dart';
import 'package:whatsapp/features/faculty_admin/presentation/views/widgets/build_loading_state.dart';
import 'package:whatsapp/features/faculty_admin/presentation/views/widgets/build_status_badge.dart';
import 'package:whatsapp/features/faculty_admin/presentation/views/widgets/no_results_widget.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class FacultyAdminViewBody extends StatefulWidget {
  const FacultyAdminViewBody({super.key});

  @override
  State<FacultyAdminViewBody> createState() => _FacultyAdminViewBodyState();
}

class _FacultyAdminViewBodyState extends State<FacultyAdminViewBody> {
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

  String _getLocalizedFacultyName(String name) {
    if (_faculties.containsKey(name)) return name;

    final Map<String, String> nameMapping = {
      'Faculty of Medicine and Surgery': AppLocalizations.of(context)!.facultyOfMedicineAndSurgery,
      'Faculty of Dentistry': AppLocalizations.of(context)!.facultyOfDentistry,
      'Faculty of Pharmacy': AppLocalizations.of(context)!.facultyOfPharmacy,
      'Faculty of Physical Therapy': AppLocalizations.of(context)!.facultyOfPhysicalTherapy,
      'Faculty of Applied Health Sciences Technology': AppLocalizations.of(context)!.facultyOfAppliedHealthSciencesTechnology,
      'Faculty of Nursing': AppLocalizations.of(context)!.facultyOfNursing,
      'Faculty of Engineering': AppLocalizations.of(context)!.facultyOfEngineering,
      'Faculty of Information Systems and Computer Science': AppLocalizations.of(context)!.facultyOfInformationSystemsAndComputerSc,
      'Faculty of Applied Arts': AppLocalizations.of(context)!.facultyOfAppliedArts,
      'Faculty of Economics': AppLocalizations.of(context)!.facultyOfEconomics,
      'Faculty of Languages and Translation': AppLocalizations.of(context)!.facultyOfLanguagesAndTranslation,
      'Faculty of Media and Communication Arts': AppLocalizations.of(context)!.facultyOfMediaAndCommunicationArts,
      'Faculty of Education': AppLocalizations.of(context)!.facultyOfEducation,
      'Faculty of Tourism and Hotels': AppLocalizations.of(context)!.facultyOfTourismAndHotels,
    };

    return nameMapping[name] ?? (_faculties.keys.isNotEmpty ? _faculties.keys.first : name);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FacultyAdminsCubit>().getUsers();
    });
  }

  Future<void> _showEditDialog(BuildContext context, UserModel user) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: user.userName);
    final passwordController = TextEditingController();
    String selectedFacultyName = _getLocalizedFacultyName(user.facultyName);
    bool obscurePassword = true;
    bool showPasswordRequirements = false;

    final Map<String, bool> passwordValidations = {
      'length': false,
      'nonAlphanumeric': false,
      'digit': false,
      'lowercase': false,
      'uppercase': false,
    };

    void validatePassword(String password) {
      passwordValidations['length'] = password.length >= 6;
      passwordValidations['nonAlphanumeric'] = password.contains(
        RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\;/`~]'),
      );
      passwordValidations['digit'] = password.contains(RegExp(r'\d'));
      passwordValidations['lowercase'] = password.contains(RegExp(r'[a-z]'));
      passwordValidations['uppercase'] = password.contains(RegExp(r'[A-Z]'));
    }

    // ✅ Function to check if there are any changes
    bool checkForChanges() {
      final nameChanged = nameController.text.trim() != user.userName;
      final passwordChanged = passwordController.text.isNotEmpty;
      final facultyChanged = selectedFacultyName != user.facultyName;

      return nameChanged || passwordChanged || facultyChanged;
    }

    // ✅ Function to check if password is valid (if entered)
    bool isPasswordValid() {
      if (passwordController.text.isEmpty) {
        return true; // No password change = valid
      }
      return passwordValidations.values.every((isValid) => isValid);
    }

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final canSave =
              checkForChanges() &&
              isPasswordValid() &&
              (formKey.currentState?.validate() ?? false);

          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF12527F).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.edit,
                    color: Color(0xFF12527F),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  AppLocalizations.of(context)!.editAdmin,
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                    color: const Color(0xFF111827),
                  ),
                ),
              ],
            ),
            content: Form(
              key: formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: SingleChildScrollView(
                child: SizedBox(
                  width: 450,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDialogTextField(
                        label: AppLocalizations.of(context)!.userName,
                        controller: nameController,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return AppLocalizations.of(context)!.userNameIsRequired;
                          }
                          if (value.trim().length < 3) {
                            return 'User name must be at least 3 characters';
                          }
                          return null;
                        },
                        onChanged: (value) {
                          setDialogState(() {});
                        },
                      ),
                      const SizedBox(height: 20),
                      Text(
                        AppLocalizations.of(context)!.password,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF061023),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: passwordController,
                        obscureText: obscurePassword,
                        decoration: InputDecoration(
                          hintText: AppLocalizations.of(
                            context,
                          )!.enterNewPasswordLeaveEmptyToKeepCurrent,
                          hintStyle: GoogleFonts.poppins(
                            color: const Color(0xFF7E7E7E),
                            fontSize: 14,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color(0xFFCECECE),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color(0xFFCECECE),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color(0xFF12527F),
                              width: 2,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Colors.red),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: const Color(0xFF7E7E7E),
                            ),
                            onPressed: () {
                              setDialogState(() {
                                obscurePassword = !obscurePassword;
                              });
                            },
                          ),
                        ),
                        validator: (value) {
                          // ✅ Only validate if password is entered
                          if (value != null && value.isNotEmpty) {
                            if (!isPasswordValid()) {
                              return AppLocalizations.of(context)!.passwordDoesNotMeetRequirements;
                            }
                          }
                          return null;
                        },
                        onTap: () => setDialogState(() {
                          showPasswordRequirements = true;
                        }),
                        onChanged: (value) => setDialogState(() {
                          validatePassword(value);
                        }),
                      ),
                      if (showPasswordRequirements) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8F9FA),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE0E0E0)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: passwordValidations.entries.map((entry) {
                              String text = '';
                              switch (entry.key) {
                                case 'length':
                                  text = AppLocalizations.of(context)!.atLeast6Characters;
                                  break;
                                case 'nonAlphanumeric':
                                  text =
                                      'At least one special character (!@#\$%^&*)';
                                  break;
                                case 'digit':
                                  text = AppLocalizations.of(context)!.atLeastOneDigit09;
                                  break;
                                case 'lowercase':
                                  text = AppLocalizations.of(context)!.atLeastOneLowercaseLetterAz;
                                  break;
                                case 'uppercase':
                                  text = AppLocalizations.of(context)!.atLeastOneUppercaseLetterAz;
                                  break;
                              }
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  children: [
                                    AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      width: 18,
                                      height: 18,
                                      decoration: BoxDecoration(
                                        color: entry.value
                                            ? const Color(0xFF10B981)
                                            : Colors.transparent,
                                        border: Border.all(
                                          color: entry.value
                                              ? const Color(0xFF10B981)
                                              : const Color(0xFFCECECE),
                                          width: 2,
                                        ),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: entry.value
                                          ? const Icon(
                                              Icons.check,
                                              size: 12,
                                              color: Colors.white,
                                            )
                                          : null,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        text,
                                        style: GoogleFonts.poppins(
                                          fontSize: 13,
                                          color: entry.value
                                              ? const Color(0xFF10B981)
                                              : const Color(0xFF7E7E7E),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      Text(
                        AppLocalizations.of(context)!.faculty,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF061023),
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: selectedFacultyName,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return AppLocalizations.of(context)!.pleaseSelectAFaculty;
                          }
                          return null;
                        },
                        items: _faculties.keys.map((faculty) {
                          return DropdownMenuItem<String>(
                            value: faculty,
                            child: Text(
                              faculty,
                              style: GoogleFonts.poppins(fontSize: 14),
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                          onChanged: (value) {
                            setDialogState(() {
                              selectedFacultyName = value!;
                            });
                          },
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFE5E7EB),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFE5E7EB),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFF12527F),
                                width: 2,
                              ),
                            ),
                          ),
                          isExpanded: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(
                  AppLocalizations.of(context)!.cancel,
                  style: GoogleFonts.poppins(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: checkForChanges() && isPasswordValid()
                    ? () {
                        if (!formKey.currentState!.validate()) {
                          return;
                        }
                        Navigator.of(dialogContext).pop(true);
                      }
                    : null, // ✅ Disabled if no changes or invalid password
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF12527F),
                  disabledBackgroundColor:
                      Colors.grey[300], // ✅ Gray when disabled
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  AppLocalizations.of(context)!.saveChanges,
                  style: GoogleFonts.cairo(
                    color: checkForChanges() && isPasswordValid()
                        ? Colors.white
                        : Colors.grey[500], // ✅ Gray text when disabled
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    if (result == true && mounted) {
      final updateRequest = UpdateUserRequestModel(
        userName: nameController.text.trim(),
        password: passwordController.text,
        facultyId: _faculties[selectedFacultyName]!,
      );

      context.read<FacultyAdminsCubit>().updateUser(
        userId: user.userId,
        updateUser: updateRequest,
      );
    }
  }

  // ✅ Don't forget to add onChanged to _buildDialogTextField
  Widget _buildDialogTextField({
    required String label,
    required TextEditingController controller,
    String? Function(String?)? validator,
    void Function(String)? onChanged, // ✅ Add this parameter
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF061023),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          onChanged: onChanged, // ✅ Add this
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFCECECE)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFCECECE)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF12527F), width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.red),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showAddDialog(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final passwordController = TextEditingController();
    String? selectedFacultyName;
    bool obscurePassword = true;
    bool showPasswordRequirements = false;

    final Map<String, bool> passwordValidations = {
      'length': false,
      'nonAlphanumeric': false,
      'digit': false,
      'lowercase': false,
      'uppercase': false,
    };

    void validatePassword(String password) {
      passwordValidations['length'] = password.length >= 6;
      passwordValidations['nonAlphanumeric'] = password.contains(
        RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\;/`~]'),
      );
      passwordValidations['digit'] = password.contains(RegExp(r'\d'));
      passwordValidations['lowercase'] = password.contains(RegExp(r'[a-z]'));
      passwordValidations['uppercase'] = password.contains(RegExp(r'[A-Z]'));
    }

    bool isPasswordValid() {
      return passwordValidations.values.every((valid) => valid);
    }

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF12527F).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.person_add,
                  color: Color(0xFF12527F),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                AppLocalizations.of(context)!.addNewAdmin,
                style: GoogleFonts.cairo(
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                  color: const Color(0xFF111827),
                ),
              ),
            ],
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: SizedBox(
                width: 450,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDialogTextField(
                      label: AppLocalizations.of(context)!.userName,
                      controller: nameController,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return AppLocalizations.of(context)!.userNameIsRequired;
                        }
                        if (value.trim().length < 3) {
                          return 'User name must be at least 3 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    Text(
                      AppLocalizations.of(context)!.password,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF061023),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: passwordController,
                      obscureText: obscurePassword,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return AppLocalizations.of(context)!.passwordIsRequired;
                        }
                        if (!isPasswordValid()) {
                          return AppLocalizations.of(context)!.passwordDoesNotMeetRequirements;
                        }
                        return null;
                      },
                        decoration: InputDecoration(
                          hintText: AppLocalizations.of(context)!.enterPassword,
                          hintStyle: GoogleFonts.cairo(
                            color: const Color(0xFF9CA3AF),
                            fontSize: 14,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color(0xFFE5E7EB),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color(0xFFE5E7EB),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color(0xFF12527F),
                              width: 2,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Colors.red),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: const Color(0xFF6B7280),
                            ),
                            onPressed: () {
                              setDialogState(() {
                                obscurePassword = !obscurePassword;
                              });
                            },
                          ),
                        ),
                      onTap: () => setDialogState(() {
                        showPasswordRequirements = true;
                      }),
                      onChanged: (value) => setDialogState(() {
                        validatePassword(value);
                      }),
                    ),
                    if (showPasswordRequirements) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F9FA),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE0E0E0)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: passwordValidations.entries.map((entry) {
                            String text = '';
                            switch (entry.key) {
                              case 'length':
                                text = AppLocalizations.of(context)!.atLeast6Characters;
                                break;
                              case 'nonAlphanumeric':
                                text =
                                    'At least one special character (!@#\$%^&*)';
                                break;
                              case 'digit':
                                text = AppLocalizations.of(context)!.atLeastOneDigit09;
                                break;
                              case 'lowercase':
                                text = AppLocalizations.of(context)!.atLeastOneLowercaseLetterAz;
                                break;
                              case 'uppercase':
                                text = AppLocalizations.of(context)!.atLeastOneUppercaseLetterAz;
                                break;
                            }
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    width: 18,
                                    height: 18,
                                    decoration: BoxDecoration(
                                      color: entry.value
                                          ? const Color(0xFF10B981)
                                          : Colors.transparent,
                                      border: Border.all(
                                        color: entry.value
                                            ? const Color(0xFF10B981)
                                            : const Color(0xFFCECECE),
                                        width: 2,
                                      ),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: entry.value
                                        ? const Icon(
                                            Icons.check,
                                            size: 12,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        text,
                                        style: GoogleFonts.cairo(
                                          fontSize: 13,
                                          color: entry.value
                                              ? const Color(0xFF10B981)
                                              : const Color(0xFF6B7280),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Text(
                      AppLocalizations.of(context)!.faculty,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF061023),
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: selectedFacultyName,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return AppLocalizations.of(context)!.pleaseSelectAFaculty;
                        }
                        return null;
                      },
                      items: _faculties.keys.map((faculty) {
                        return DropdownMenuItem<String>(
                          value: faculty,
                          child: Text(
                            faculty,
                            style: GoogleFonts.poppins(fontSize: 14),
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          selectedFacultyName = value;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: AppLocalizations.of(context)!.selectFaculty,
                        hintStyle: GoogleFonts.cairo(
                          color: const Color(0xFF9CA3AF),
                          fontSize: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFE5E7EB),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFE5E7EB),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF12527F),
                            width: 2,
                          ),
                        ),
                      ),
                      isExpanded: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                AppLocalizations.of(context)!.cancel,
                style: GoogleFonts.cairo(
                  color: const Color(0xFF6B7280),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) {
                  return;
                }
                Navigator.of(dialogContext).pop(true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF12527F),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                AppLocalizations.of(context)!.createAccount,
                style: GoogleFonts.cairo(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (result == true && mounted) {
      final createAccountRequest = CreateAccountRequestModel(
        userName: nameController.text.trim(),
        password: passwordController.text,
        facultyId: _faculties[selectedFacultyName]!.toString(),
      );

      context.read<CreateCubit>().createAccount(
        createAccount: createAccountRequest,
      );
    }
  }

  Future<void> _showDeleteConfirmation(
    BuildContext context,
    UserModel user,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.delete_outline,
                color: Colors.red,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              AppLocalizations.of(context)!.deleteAdmin,
              style: GoogleFonts.cairo(
                fontWeight: FontWeight.w800,
                fontSize: 22,
                color: const Color(0xFF111827),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.areYouSureYouWantToDeleteThisAdmin,
              style: GoogleFonts.cairo(fontSize: 15, color: const Color(0xFF4B5563)),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.person_rounded, size: 16, color: Color(0xFF6B7280)),
                      const SizedBox(width: 8),
                      Text(
                        user.userName,
                        style: GoogleFonts.cairo(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: const Color(0xFF111827),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.school_rounded, size: 16, color: Color(0xFF6B7280)),
                      const SizedBox(width: 8),
                      Text(
                        user.facultyName,
                        style: GoogleFonts.cairo(
                          fontSize: 14,
                          color: const Color(0xFF4B5563),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)!.thisActionCannotBeUndone,
              style: GoogleFonts.cairo(
                fontSize: 13,
                color: Colors.red,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              AppLocalizations.of(context)!.cancel,
              style: GoogleFonts.poppins(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              AppLocalizations.of(context)!.delete,
              style: GoogleFonts.cairo(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      context.read<FacultyAdminsCubit>().deleteUser(user.userId);
    }
  }

  Future<void> _showLockConfirmation(
    BuildContext context,
    UserModel user,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (user.isActive ? Colors.orange : Colors.green)
                    .withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                user.isActive ? Icons.lock_outline : Icons.lock_open_outlined,
                color: user.isActive ? Colors.orange : Colors.green,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              user.isActive ? AppLocalizations.of(context)!.lockAccount : AppLocalizations.of(context)!.unlockAccount,
              style: GoogleFonts.cairo(
                fontWeight: FontWeight.w800,
                fontSize: 22,
                color: const Color(0xFF111827),
              ),
            ),
          ],
        ),
        content: Text(
          user.isActive
              ? 'Are you sure you want to lock ${user.userName}\'s account? They will not be able to access the system.'
              : 'Are you sure you want to unlock ${user.userName}\'s account? They will regain access to the system.',
          style: GoogleFonts.cairo(fontSize: 15, color: const Color(0xFF4B5563)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              AppLocalizations.of(context)!.cancel,
              style: GoogleFonts.poppins(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: user.isActive ? Colors.orange : Colors.green,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              user.isActive ? AppLocalizations.of(context)!.lock : AppLocalizations.of(context)!.unlock,
              style: GoogleFonts.cairo(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      context.read<FacultyAdminsCubit>().lockAccount(
        user.userId,
        user.isActive,
      );
    }
  }

  Widget buildDialogTextField({
    required String label,
    required TextEditingController controller,
    required String? Function(String?) validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF061023),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          decoration: InputDecoration(
            hintText: 'Enter $label',
            hintStyle: GoogleFonts.poppins(
              color: const Color(0xFF7E7E7E),
              fontSize: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFCECECE)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFCECECE)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF12527F), width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.red),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 32),
              Expanded(
                child: MultiBlocListener(
                  listeners: [
                    BlocListener<FacultyAdminsCubit, FacultyAdminsState>(
                      listener: (context, state) {
                        if (state is UsersListError) {
                          AppSnackBar.error(context, state.message);
                        } else if (state is UsersListOperationSuccess) {
                          AppSnackBar.success(context, state.message);
                        } else if (state is UsersListOperationFailure) {
                          AppSnackBar.error(context, state.message);
                        }
                      },
                    ),
                    BlocListener<CreateCubit, CreateStates>(
                      listener: (context, state) {
                        if (state is CreateSuccess) {
                          AppSnackBar.success(
                            context,
                            AppLocalizations.of(context)!.adminAccountCreatedSuccessfully,
                          );
                          // Force reload with delay
                          Future.delayed(const Duration(milliseconds: 500), () {
                            if (mounted) {
                              context.read<FacultyAdminsCubit>().getUsers();
                            }
                          });
                        } else if (state is CreateFailure) {
                          AppSnackBar.error(context, state.failure.errMessage);
                        }
                      },
                    ),
                  ],
                  child: BlocBuilder<FacultyAdminsCubit, FacultyAdminsState>(
                    builder: (context, state) {
                      if (state is UsersListLoading) {
                        return buildLoadingState(context);
                      } else if (state is UsersListError) {
                        return _buildErrorState(state.message);
                      } else if (state is UsersListLoaded) {
                        if (state.isEmpty) {
                          return const NoResulstWidget();
                        }
                        return buildAdminsList(state.users);
                      }
                      return const NoResulstWidget();
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        BlocBuilder<FacultyAdminsCubit, FacultyAdminsState>(
          builder: (context, state) {
            if (state is UsersListProcessing) {
              return Container(
                color: Colors.black.withOpacity(0.3),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(
                          color: Color(0xFF12527F),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          AppLocalizations.of(context)!.processing,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return BlocBuilder<FacultyAdminsCubit, FacultyAdminsState>(
      builder: (context, state) {
        int adminCount = 0;
        if (state is UsersListLoaded) adminCount = state.users.length;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 32),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(
              colors: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF12527F)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF12527F).withOpacity(0.30),
                blurRadius: 32,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -50, right: -50,
                child: Container(
                  width: 180, height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.04),
                  ),
                ),
              ),
              Positioned(
                bottom: -30, right: 90,
                child: Container(
                  width: 100, height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.03),
                  ),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Icon
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white.withOpacity(0.2)),
                    ),
                    child: const Icon(Icons.manage_accounts_rounded, color: Colors.white, size: 30),
                  ),
                  const SizedBox(width: 20),
                  // Title & subtitle
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.facultyAdminAccounts,
                          style: GoogleFonts.cairo(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppLocalizations.of(context)!.createAndManageFacultyAdministratorAccou,
                          style: GoogleFonts.cairo(
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: Colors.white60,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Count badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white.withOpacity(0.2)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '$adminCount',
                          style: GoogleFonts.cairo(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1,
                          ),
                        ),
                        Text(
                          AppLocalizations.of(context)!.admins,
                          style: GoogleFonts.cairo(
                            fontSize: 11,
                            color: Colors.white60,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Add Admin Button
                  GestureDetector(
                    onTap: () => _showAddDialog(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.person_add_rounded, color: Color(0xFF12527F), size: 20),
                          const SizedBox(width: 10),
                          Text(
                            AppLocalizations.of(context)!.addAdmin,
                            style: GoogleFonts.cairo(
                              color: const Color(0xFF12527F),
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.error_outline, size: 64, color: Colors.red),
          ),
          const SizedBox(height: 24),
          Text(
            AppLocalizations.of(context)!.errorLoadingAdmins,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.red,
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () {
              context.read<FacultyAdminsCubit>().getUsers();
            },
            icon: const Icon(Icons.refresh),
            label: Text(AppLocalizations.of(context)!.retry),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF12527F),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildUserCard(UserModel user) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF12527F)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                user.userName.isNotEmpty ? user.userName[0].toUpperCase() : '?',
                style: GoogleFonts.cairo(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.userName,
                  style: GoogleFonts.cairo(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF12527F).withOpacity(0.07),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.school_rounded, size: 13, color: Color(0xFF12527F)),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          user.facultyName,
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            color: const Color(0xFF12527F),
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          buildStatusBadge(context, user.isActive),
          const SizedBox(width: 12),
          buildActionButtons(user),
        ],
      ),
    );
  }

  Widget buildAdminsList(List<UserModel> users) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Results header
        Row(
          children: [
            Container(
              width: 4,
              height: 24,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF12527F), Color(0xFF1A6B9A)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 14),
            Text(
              AppLocalizations.of(context)!.admins,
              style: GoogleFonts.cairo(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF111827),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFF12527F).withOpacity(0.08),
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: const Color(0xFF12527F).withOpacity(0.2)),
              ),
              child: Text(
                '${users.length}',
                style: GoogleFonts.cairo(
                  color: const Color(0xFF12527F),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.only(bottom: 20),
            itemCount: users.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final user = users[index];
              return buildUserCard(user);
            },
          ),
        ),
      ],
    );
  }

  Widget buildActionButtons(UserModel user) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        buildActionButton(
          icon: Icons.edit_outlined,
          color: const Color(0xFF12527F),
          tooltip: AppLocalizations.of(context)!.edit,
          onPressed: () => _showEditDialog(context, user),
        ),
        const SizedBox(width: 4),
        buildActionButton(
          icon: user.isActive ? Icons.lock_outline : Icons.lock_open_outlined,
          color: user.isActive ? Colors.orange : Colors.green,
          tooltip: user.isActive ? AppLocalizations.of(context)!.lockAccount : AppLocalizations.of(context)!.unlockAccount,
          onPressed: () => _showLockConfirmation(context, user),
        ),
        const SizedBox(width: 4),
        buildActionButton(
          icon: Icons.delete_outline,
          color: Colors.red,
          tooltip: AppLocalizations.of(context)!.delete,
          onPressed: () => _showDeleteConfirmation(context, user),
        ),
      ],
    );
  }
}
