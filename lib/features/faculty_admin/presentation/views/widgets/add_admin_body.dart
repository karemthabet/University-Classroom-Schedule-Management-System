import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/core/widgets/custom_loading_indicator.dart';
import 'package:whatsapp/features/faculty_admin/data/models/create_account_request_model.dart';
import 'package:whatsapp/features/faculty_admin/presentation/cubit/create_cubit.dart';
import 'package:whatsapp/features/faculty_admin/presentation/cubit/create_state.dart';
import 'package:whatsapp/features/faculty_admin/presentation/cubit/faculty_admins_cubit.dart';
import 'package:whatsapp/features/faculty_admin/presentation/views/widgets/build_image_section.dart';
import 'package:whatsapp/features/faculty_admin/presentation/views/widgets/build_text_field.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class AddAdminViewBody extends StatefulWidget {
  const AddAdminViewBody({
    super.key,
    Function(Map<String, dynamic> p1)? onAdminAdded,
  });

  @override
  State<AddAdminViewBody> createState() => _AddAdminViewBodyState();
}

class _AddAdminViewBodyState extends State<AddAdminViewBody> {
  final _formKey = GlobalKey<FormState>();
  final _userNameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocusNode = FocusNode();

  bool _obscurePassword = true;
  String? _selectedFacultyName;
  bool _autoValidate = false;
  bool _showPasswordRequirements = false;

  // Password validation states
  final Map<String, bool> _passwordValidations = {
    'length': false,
    'nonAlphanumeric': false,
    'digit': false,
    'lowercase': false,
    'uppercase': false,
    'uniqueChars': false,
  };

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

  @override
  void initState() {
    super.initState();
    _passwordFocusNode.addListener(() {
      setState(() {
        _showPasswordRequirements = _passwordFocusNode.hasFocus;
      });
    });
    _passwordController.addListener(_validatePasswordRealTime);
  }

  void _validatePasswordRealTime() {
    final password = _passwordController.text;
    setState(() {
      _passwordValidations['length'] = password.length >= 6;
      _passwordValidations['nonAlphanumeric'] = password.contains(
        RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\;/`~]'),
      );
      _passwordValidations['digit'] = password.contains(RegExp(r'\d'));
      _passwordValidations['lowercase'] = password.contains(RegExp(r'[a-z]'));
      _passwordValidations['uppercase'] = password.contains(RegExp(r'[A-Z]'));
      _passwordValidations['uniqueChars'] = password
          .split('')
          .toSet()
          .isNotEmpty;
    });
  }

  bool _isPasswordValid() {
    return _passwordValidations.values.every((isValid) => isValid);
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.passwordIsRequired;
    }

    if (!_isPasswordValid()) {
      return AppLocalizations.of(context)!.passwordDoesNotMeetAllRequirements;
    }

    if (value.length > 50) {
      return AppLocalizations.of(context)!.passwordMustNotExceed50Characters;
    }

    return null;
  }

  void _createAdmin() {
    setState(() {
      _autoValidate = true;
    });

    if (!_formKey.currentState!.validate()) {
      AppSnackBar.warning(
        context,
        AppLocalizations.of(context)!.pleaseFillAllRequiredFieldsCorrectly,
      );
      return;
    }

    if (_selectedFacultyName == null) {
      AppSnackBar.error(
        context,
        AppLocalizations.of(context)!.pleaseSelectAFaculty,
      );
      return;
    }

    final facultyId = _faculties[_selectedFacultyName!]!.toString();

    final createAccountRequest = CreateAccountRequestModel(
      userName: _userNameController.text.trim(),
      password: _passwordController.text,
      facultyId: facultyId,
    );

    context.read<CreateCubit>().createAccount(
      createAccount: createAccountRequest,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CreateCubit, CreateStates>(
      listener: (context, state) {
        if (state is CreateSuccess) {
          AppSnackBar.success(
            context,
            AppLocalizations.of(context)!.adminAccountCreatedSuccessfully1,
            duration: const Duration(seconds: 3),
          );

          // Refresh the users list in the main screen
          context.read<FacultyAdminsCubit>().getUsers();

          // Pop with true to indicate success
          if (mounted) {
            Navigator.of(context).pop(true);
          }
        } else if (state is CreateFailure) {
          AppSnackBar.error(
            context,
            state.failure.errMessage,
            duration: const Duration(seconds: 4),
          );
        }
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBreadcrumb(),
            const SizedBox(height: 32),
            _buildMainContent(),
          ],
        ),
      ),
    );
  }

  Widget _buildBreadcrumb() {
    final textStyle = GoogleFonts.poppins(
      fontSize: 20,
      fontWeight: FontWeight.w400,
      color: const Color(0xFF061023),
    );

    return Row(
      children: [
        Text(
          AppLocalizations.of(context)!.facultyAdminAccount,
          style: textStyle,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text('/', style: textStyle),
        ),
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Text(
              AppLocalizations.of(context)!.addNewAdmin,
              style: textStyle.copyWith(
                color: const Color(0xFF12527F),
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMainContent() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 1, child: _buildFormSection()),
        const SizedBox(width: 48),
        Expanded(flex: 1, child: buildImageSection()),
      ],
    );
  }

  Widget _buildFormSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [_buildHeader(), const SizedBox(height: 40), _buildForm()],
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset(
          'assets/images/logo.png',
          width: 40,
          height: 40,
          fit: BoxFit.contain,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            AppLocalizations.of(context)!.createNewFacultyAdmin,
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF061023),
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      autovalidateMode: _autoValidate
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: Column(
        children: [
          _buildUserNameField(),
          const SizedBox(height: 24),
          _buildPasswordField(),
          if (_showPasswordRequirements) ...[
            const SizedBox(height: 16),
            _buildPasswordRequirements(),
          ],
          const SizedBox(height: 24),
          _buildFacultyDropdown(),
          const SizedBox(height: 40),
          _buildCreateButton(),
        ],
      ),
    );
  }

  Widget _buildUserNameField() {
    return buildTextField(
      label: AppLocalizations.of(context)!.userName,
      hintText: AppLocalizations.of(context)!.enterUserName,
      controller: _userNameController,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return AppLocalizations.of(context)!.userNameIsRequired;
        }
        if (value.trim().length < 3) {
          return 'User name must be at least 3 characters';
        }
        if (value.trim().length > 50) {
          return AppLocalizations.of(
            context,
          )!.userNameMustNotExceed50Characters;
        }
        if (value != value.trim()) {
          return AppLocalizations.of(
            context,
          )!.userNameCannotStartOrEndWithSpaces;
        }
        return null;
      },
    );
  }

  Widget _buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.password,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF061023),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _passwordController,
          focusNode: _passwordFocusNode,
          obscureText: _obscurePassword,
          validator: _validatePassword,
          decoration: InputDecoration(
            hintText: AppLocalizations.of(context)!.enterPassword,
            hintStyle: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF7E7E7E),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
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
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.red, width: 2),
            ),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off : Icons.visibility,
                color: const Color(0xFF7E7E7E),
              ),
              onPressed: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordRequirements() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.info_outline,
                size: 18,
                color: Color(0xFF12527F),
              ),
              const SizedBox(width: 8),
              Text(
                AppLocalizations.of(context)!.passwordRequirements,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF061023),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildRequirementItem(
            AppLocalizations.of(context)!.atLeast6Characters,
            _passwordValidations['length']!,
          ),
          _buildRequirementItem(
            'At least one special character (!@#\$%^&*)',
            _passwordValidations['nonAlphanumeric']!,
          ),
          _buildRequirementItem(
            AppLocalizations.of(context)!.atLeastOneDigit09,
            _passwordValidations['digit']!,
          ),
          _buildRequirementItem(
            AppLocalizations.of(context)!.atLeastOneLowercaseLetterAz,
            _passwordValidations['lowercase']!,
          ),
          _buildRequirementItem(
            AppLocalizations.of(context)!.atLeastOneUppercaseLetterAz,
            _passwordValidations['uppercase']!,
          ),
        ],
      ),
    );
  }

  Widget _buildRequirementItem(String text, bool isValid) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: isValid ? const Color(0xFF10B981) : Colors.transparent,
              border: Border.all(
                color: isValid
                    ? const Color(0xFF10B981)
                    : const Color(0xFFCECECE),
                width: 2,
              ),
              borderRadius: BorderRadius.circular(4),
            ),
            child: isValid
                ? const Icon(Icons.check, size: 12, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: isValid
                    ? const Color(0xFF10B981)
                    : const Color(0xFF7E7E7E),
                fontWeight: isValid ? FontWeight.w500 : FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFacultyDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.faculty,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF061023),
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _selectedFacultyName,
          hint: Text(
            AppLocalizations.of(context)!.selectFaculty,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF7E7E7E),
            ),
          ),
          items: _faculties.keys.map((faculty) {
            return DropdownMenuItem<String>(
              value: faculty,
              child: Text(
                faculty,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: const Color(0xFF061023),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedFacultyName = value;
            });
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return AppLocalizations.of(context)!.pleaseSelectAFaculty;
            }
            return null;
          },
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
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
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.red, width: 2),
            ),
          ),
          dropdownColor: Colors.white,
          icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF7E7E7E)),
          isExpanded: true,
        ),
      ],
    );
  }

  Widget _buildCreateButton() {
    return BlocBuilder<CreateCubit, CreateStates>(
      builder: (context, state) {
        final isLoading = state is CreateLoading;

        return SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: isLoading ? null : _createAdmin,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF12527F),
              disabledBackgroundColor: const Color(0xFF12527F).withOpacity(0.6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 0,
            ),
            child: isLoading
                ? const CustomLoadingIndicator(color: Colors.white)
                : Text(
                    AppLocalizations.of(context)!.createAccount,
                    style: GoogleFonts.poppins(
                      color: const Color(0xFFF5F6F7),
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _userNameController.dispose();
    _passwordController.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }
}
