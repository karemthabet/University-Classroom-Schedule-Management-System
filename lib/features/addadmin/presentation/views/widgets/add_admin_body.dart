import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AddAdminBody extends StatefulWidget {
  final Function(Map<String, dynamic>)? onAdminAdded;

  const AddAdminBody({super.key, this.onAdminAdded});

  @override
  State<AddAdminBody> createState() => _AddAdminBodyState();
}

class _AddAdminBodyState extends State<AddAdminBody> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _userNameController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _selectedFaculty;
  bool _obscurePassword = true;

  final List<String> _faculties = [
    'Faculty of Engineering',
    'Faculty of Medicine',
    'Faculty of Pharmacy',
    'Faculty of Dentistry',
    'Faculty of Applied Health',
    'Faculty of Languages & Translation',
    'Faculty of Physical Therapy',
    'Faculty of Information',
    'Faculty of Applied Arts',
    'Faculty of Media & Mass',
    'Faculty of Nursing',
    'Faculty of Tourism',
    'Faculty of Economics',
    'Faculty of Education',
  ];

  void _createAdmin() {
    if (_formKey.currentState!.validate() && _selectedFaculty != null) {
      final newAdmin = {
        'name': _fullNameController.text,
        'username': _userNameController.text,
        'university': _selectedFaculty!,
        'isActive': true,
      };

      Navigator.pop(context, newAdmin);
    }
  }

  @override
  Widget build(BuildContext context) {
    final baseTextStyle = GoogleFonts.poppins();

    return SingleChildScrollView(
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

              Expanded(flex: 1, child: _buildImageSection()),
            ],
          ),
        ],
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
              _buildTextField(
                label: 'Full Name',
                hintText: 'Enter full name',
                controller: _fullNameController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter full name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),

              // User
              _buildTextField(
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

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _createAdmin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF12527F),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Create Account',
                    style: baseTextStyle.copyWith(
                      color: const Color(0xFFF5F6F7),
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required String hintText,
    required TextEditingController controller,
    required String? Function(String?) validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF061023),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          decoration: InputDecoration(
            hintText: hintText,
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
            value: _selectedFaculty,
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              hintText: 'Search for faculty',
              hintStyle: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF7E7E7E),
              ),
            ),
            items: _faculties.map((String faculty) {
              return DropdownMenuItem<String>(
                value: faculty,
                child: Text(
                  faculty,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: const Color(0xFF171616),
                  ),
                ),
              );
            }).toList(),
            onChanged: (String? newValue) {
              setState(() {
                _selectedFaculty = newValue;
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

  Widget _buildImageSection() {
    return Container(
      height: 553,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        image: const DecorationImage(
          image: AssetImage('assets/images/background.jpg'),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _userNameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
