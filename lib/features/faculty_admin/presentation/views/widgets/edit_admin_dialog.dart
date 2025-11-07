import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class EditAdminDialog extends StatefulWidget {
  final String currentName;
  final String currentUsername;
  final String currentFaculty;
  final bool currentStatus;
  final Function(String, String, String, bool) onSave;
  final VoidCallback onCancel;

  const EditAdminDialog({
    super.key,
    required this.currentName,
    required this.currentUsername,
    required this.currentFaculty,
    required this.currentStatus,
    required this.onSave,
    required this.onCancel,
  });

  @override
  State<EditAdminDialog> createState() => _EditAdminDialogState();
}

class _EditAdminDialogState extends State<EditAdminDialog> {
  late TextEditingController _nameController;
  late TextEditingController _usernameController;
  late String _selectedFaculty;
  late bool _isActive;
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

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
    _usernameController = TextEditingController(text: widget.currentUsername);
    _selectedFaculty = widget.currentFaculty;
    _isActive = widget.currentStatus;
  }

  @override
  Widget build(BuildContext context) {
    final baseTextStyle = GoogleFonts.poppins();

    return Dialog(
      backgroundColor: const Color(0xFFF5F6F7),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Container(
        width: 600,
        height: 492,
        padding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            Positioned(
              right: 16,
              top: 16,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: widget.onCancel,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.close,
                      color: Color(0xFF7E7E7E),
                      size: 18,
                    ),
                  ),
                ),
              ),
            ),

            Positioned(
              left: 16,
              top: 21,
              child: Text(
                'Edit Faculty Admin',
                style: baseTextStyle.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF061023),
                  height: 1.4,
                ),
              ),
            ),

            Positioned(
              left: 24,
              right: 24,
              top: 85,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          label: 'Full Name',
                          controller: _nameController,
                          hintText: 'Enter full name',
                        ),
                      ),
                      const SizedBox(width: 32),

                      Expanded(
                        child: _buildTextField(
                          label: 'User Name',
                          controller: _usernameController,
                          hintText: 'Enter user name',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(child: _buildPasswordField(baseTextStyle)),
                      const SizedBox(width: 32),

                      Expanded(child: _buildFacultyDropdown(baseTextStyle)),
                    ],
                  ),

                  const SizedBox(height: 24),

                  _buildStatusToggle(baseTextStyle),
                ],
              ),
            ),

            Positioned(
              left: 103,
              right: 103,
              bottom: 56,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: 171,
                    height: 56,
                    child: OutlinedButton(
                      onPressed: widget.onCancel,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFCECECE)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: baseTextStyle.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF061023),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(
                    width: 171,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        widget.onSave(
                          _nameController.text,
                          _usernameController.text,
                          _selectedFaculty,
                          _isActive,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF12527F),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'Save Changes',
                        style: baseTextStyle.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFFF5F6F7),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hintText,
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
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFF12527F)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextFormField(
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              hintText: '••••••••',
              hintStyle: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF061023),
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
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
            border: Border.all(color: const Color(0xFF12527F)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonFormField<String>(
            value: _selectedFaculty,
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 16),
            ),
            items: _faculties.map((String faculty) {
              return DropdownMenuItem<String>(
                value: faculty,
                child: Text(
                  faculty,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: const Color(0xFF061023),
                  ),
                ),
              );
            }).toList(),
            onChanged: (String? newValue) {
              setState(() {
                _selectedFaculty = newValue!;
              });
            },
            dropdownColor: Colors.white,
            icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF7E7E7E)),
            isExpanded: true,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusToggle(TextStyle baseTextStyle) {
    return Row(
      children: [
        Text(
          'State',
          style: baseTextStyle.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF061023),
          ),
        ),
        const SizedBox(width: 16),
        GestureDetector(
          onTap: () {
            setState(() {
              _isActive = !_isActive;
            });
          },
          child: Container(
            width: 51,
            height: 31,
            decoration: BoxDecoration(
              color: _isActive ? const Color(0xFF0066FF) : Colors.grey[400],
              borderRadius: BorderRadius.circular(100),
            ),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 200),
              alignment: _isActive
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
              child: Container(
                width: 27,
                height: 27,
                margin: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          _isActive ? 'Active' : 'Inactive',
          style: baseTextStyle.copyWith(
            fontSize: 16,
            color: const Color(0xFF061023),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }
}
