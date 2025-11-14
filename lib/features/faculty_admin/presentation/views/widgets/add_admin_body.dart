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

class AddAdminViewBody extends StatefulWidget {
  const AddAdminViewBody({super.key, Function(Map<String, dynamic> p1)? onAdminAdded});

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

  final Map<String, int> _faculties = {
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
      _passwordValidations['nonAlphanumeric'] = 
          password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\;/`~]'));
      _passwordValidations['digit'] = password.contains(RegExp(r'\d'));
      _passwordValidations['lowercase'] = password.contains(RegExp(r'[a-z]'));
      _passwordValidations['uppercase'] = password.contains(RegExp(r'[A-Z]'));
      _passwordValidations['uniqueChars'] = password.split('').toSet().isNotEmpty;
    });
  }

  bool _isPasswordValid() {
    return _passwordValidations.values.every((isValid) => isValid);
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    
    if (!_isPasswordValid()) {
      return 'Password does not meet all requirements';
    }
    
    if (value.length > 50) {
      return 'Password must not exceed 50 characters';
    }
    
    return null;
  }

  void _createAdmin() {
    setState(() {
      _autoValidate = true;
    });

    if (!_formKey.currentState!.validate()) {
      AppSnackBar.warning(context, 'Please fill all required fields correctly');
      return;
    }

    if (_selectedFacultyName == null) {
      AppSnackBar.error(context, 'Please select a faculty');
      return;
    }

    final facultyId = _faculties[_selectedFacultyName!]!.toString();
    
    final createAccountRequest = CreateAccountRequestModel(
      userName: _userNameController.text.trim(),
      password: _passwordController.text,
      facultyId: facultyId,
    );

    context.read<CreateCubit>().createAccount(createAccount: createAccountRequest);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CreateCubit, CreateStates>(
      listener: (context, state) {
        if (state is CreateSuccess) {
          AppSnackBar.success(
            context, 
            'Admin account created successfully!',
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
        Text('Faculty Admin Account', style: textStyle),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text('/', style: textStyle),
        ),
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Text(
              'Add New Admin',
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
      children: [
        _buildHeader(),
        const SizedBox(height: 40),
        _buildForm(),
      ],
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
            'Create New Faculty Admin',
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
      label: 'User Name',
      hintText: 'Enter user name',
      controller: _userNameController,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'User name is required';
        }
        if (value.trim().length < 3) {
          return 'User name must be at least 3 characters';
        }
        if (value.trim().length > 50) {
          return 'User name must not exceed 50 characters';
        }
        if (value != value.trim()) {
          return 'User name cannot start or end with spaces';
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
          'Password',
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
            hintText: 'Enter password',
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
                'Password Requirements',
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
            'At least 6 characters',
            _passwordValidations['length']!,
          ),
          _buildRequirementItem(
            'At least one special character (!@#\$%^&*)',
            _passwordValidations['nonAlphanumeric']!,
          ),
          _buildRequirementItem(
            'At least one digit (0-9)',
            _passwordValidations['digit']!,
          ),
          _buildRequirementItem(
            'At least one lowercase letter (a-z)',
            _passwordValidations['lowercase']!,
          ),
          _buildRequirementItem(
            'At least one uppercase letter (A-Z)',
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
                color: isValid ? const Color(0xFF10B981) : const Color(0xFFCECECE),
                width: 2,
              ),
              borderRadius: BorderRadius.circular(4),
            ),
            child: isValid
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
                color: isValid ? const Color(0xFF10B981) : const Color(0xFF7E7E7E),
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
          'Faculty',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF061023),
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedFacultyName,
          hint: Text(
            'Select Faculty',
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
              return 'Please select a faculty';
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
                    'Create Account',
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