import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/utils/constants/app_colors.dart';
import 'package:whatsapp/core/widgets/custom_loading_indicator.dart';
import 'package:whatsapp/features/faculty_admin/data/models/create_account_request_model.dart';
import 'package:whatsapp/features/faculty_admin/presentation/cubit/create_cubit.dart';
import 'package:whatsapp/features/faculty_admin/presentation/cubit/create_state.dart';
import 'package:whatsapp/features/faculty_admin/presentation/views/widgets/build_image_section.dart';
import 'package:whatsapp/features/faculty_admin/presentation/views/widgets/build_text_field.dart';


class AddAdminViewBody extends StatefulWidget {
  final Function(Map<String, dynamic>)? onAdminAdded;

  const AddAdminViewBody({super.key, this.onAdminAdded});

  @override
  State<AddAdminViewBody> createState() => _AddAdminViewBodyState();
}

class _AddAdminViewBodyState extends State<AddAdminViewBody> {
  final _formKey = GlobalKey<FormState>();
  final _userNameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;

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
  
  String? _selectedFacultyName;

  void _createAdmin() {
    if (_formKey.currentState!.validate() && _selectedFacultyName != null) {
      final facultyId = _faculties[_selectedFacultyName!]!.toString();
      
      final createAccountRequest = CreateAccountRequestModel(
        userName: _userNameController.text,
        password: _passwordController.text,
        facultyId: facultyId,
      );

      // Trigger the create account API call
      context.read<CreateCubit>().createAccount(createAccount: createAccountRequest);
    } else if (_selectedFacultyName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a faculty')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final baseTextStyle = GoogleFonts.poppins();

    return BlocListener<CreateCubit, CreateStates>(
      listener: (context, state) {
        if (state is CreateSuccess) {
          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Admin created successfully')),
          );
          
          // Return the new admin data to the previous screen
          if (widget.onAdminAdded != null) {
            widget.onAdminAdded!({
              'userName': _userNameController.text,
              'facultyId': _faculties[_selectedFacultyName!],
              'facultyName': _selectedFacultyName,
            });
          }
          
          // Close the current screen
          if (mounted) {
            Navigator.of(context).pop();
          }
        } else if (state is CreateFailure) {
          // Show error message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.failure.errMessage),
              backgroundColor: AppColors.errorColor,
            ),
          );
        }
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBreadcrumb(baseTextStyle),

            const SizedBox(height: 32),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 1, child: _buildFormSection(baseTextStyle)),

                const SizedBox(width: 48),

                Expanded(flex: 1, child: buildImageSection()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBreadcrumb(TextStyle baseTextStyle) {
    return Row(
      children: [
        Text(
          'Faculty Admin Account',
          style: baseTextStyle.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF061023),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '/',
          style: baseTextStyle.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF061023),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Text(
            'Add New Admin',
            style: baseTextStyle.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF12527F),
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFormSection(TextStyle baseTextStyle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Logo
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/logo.png',
              width: 40,
              height: 40,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 12),
            Text(
              'Create New Faculty Admin',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF061023),
                height: 1.5,
              ),
            ),
          ],
        ),

        const SizedBox(height: 40),

        Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 24),

              // User
              buildTextField(
                label: 'User Name',
                hintText: 'Enter user name',
                controller: _userNameController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter user name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),

              _buildPasswordField(baseTextStyle),

              const SizedBox(height: 24),

              _buildFacultyDropdown(baseTextStyle),

              const SizedBox(height: 40),

              BlocBuilder<CreateCubit, CreateStates>(
                builder: (context, state) {
                  return SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: state is CreateLoading ? null : _createAdmin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF12527F),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: state is CreateLoading
                          ? const CustomLoadingIndicator(color: Colors.white)
                          : Text(
                              'Create Account',
                              style: baseTextStyle.copyWith(
                                color: const Color(0xFFF5F6F7),
                                fontWeight: FontWeight.w500,
                                fontSize: 16,
                              ),
                            ),
                    ),
                  );
                },
              ),
              if (_selectedFacultyName == null)
                const Text(
                  'Please select a faculty',
                  style: TextStyle(color: Colors.red, fontSize: 12),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField(TextStyle baseTextStyle) {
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
          obscureText: _obscurePassword,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter password';
            }
            if (value.length < 6) {
              return 'Password must be at least 6 characters';
            }
            return null;
          },
          decoration: InputDecoration(
            hintText: 'Enter password',
            hintStyle: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF7E7E7E),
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
              borderSide: const BorderSide(color: Color(0xFF12527F)),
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

  Widget _buildFacultyDropdown(TextStyle baseTextStyle) {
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
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF3F3F3),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFCECECE)),
          ),
          child: DropdownButtonFormField<String>(
            value: _selectedFacultyName,
            hint: const Text('Select Faculty'),
            items: _faculties.keys.map((faculty) {
              return DropdownMenuItem<String>(
                value: faculty,
                child: Text(faculty),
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
            dropdownColor: Colors.white,
            icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF7E7E7E)),
            isExpanded: true,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _userNameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
