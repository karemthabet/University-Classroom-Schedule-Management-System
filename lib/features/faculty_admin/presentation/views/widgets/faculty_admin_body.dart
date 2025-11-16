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

class FacultyAdminViewBody extends StatefulWidget {
  const FacultyAdminViewBody({super.key});

  @override
  State<FacultyAdminViewBody> createState() => _FacultyAdminViewBodyState();
}

class _FacultyAdminViewBodyState extends State<FacultyAdminViewBody> {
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FacultyAdminsCubit>().getUsers();
    });
  }

  Future<void> _showEditDialog(BuildContext context, UserModel user) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: user.userName);
    final passwordController = TextEditingController();
    String? selectedFacultyName = user.facultyName;
    bool obscurePassword = true;
    bool showPasswordRequirements = false;

<<<<<<< HEAD
    // Auto-refresh handled by cubit now
  }

  Future<void> _showEditDialog(BuildContext context, UserModel user) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: user.userName);
    final passwordController = TextEditingController();
    String? selectedFacultyName = user.facultyName;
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
                  Icons.edit,
                  color: Color(0xFF12527F),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Edit Admin',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 20,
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
                      label: 'User Name',
                      controller: nameController,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'User name is required';
                        }
                        if (value.trim().length < 3) {
                          return 'User name must be at least 3 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Password
                    Text(
                      'Password',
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
                        hintText:
                            'Enter new password (leave empty to keep current)',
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
                                text = 'At least 6 characters';
                                break;
                              case 'nonAlphanumeric':
                                text =
                                    'At least one special character (!@#\$%^&*)';
                                break;
                              case 'digit':
                                text = 'At least one digit (0-9)';
                                break;
                              case 'lowercase':
                                text = 'At least one lowercase letter (a-z)';
                                break;
                              case 'uppercase':
                                text = 'At least one uppercase letter (A-Z)';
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
                    // Faculty Dropdown
                    Text(
                      'Faculty',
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
                          return 'Please select a faculty';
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
                'Cancel',
                style: GoogleFonts.poppins(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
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
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Save Changes',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
=======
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

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder:
          (dialogContext) => StatefulBuilder(
            builder:
                (context, setDialogState) => AlertDialog(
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
                        'Edit Admin',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 20,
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
                              label: 'User Name',
                              controller: nameController,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'User name is required';
                                }
                                if (value.trim().length < 3) {
                                  return 'User name must be at least 3 characters';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'Password',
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
                                hintText:
                                    'Enter new password (leave empty to keep current)',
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
                                  borderSide: const BorderSide(
                                    color: Colors.red,
                                  ),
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
                              onTap:
                                  () => setDialogState(() {
                                    showPasswordRequirements = true;
                                  }),
                              onChanged:
                                  (value) => setDialogState(() {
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
                                  border: Border.all(
                                    color: const Color(0xFFE0E0E0),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children:
                                      passwordValidations.entries.map((entry) {
                                        String text = '';
                                        switch (entry.key) {
                                          case 'length':
                                            text = 'At least 6 characters';
                                            break;
                                          case 'nonAlphanumeric':
                                            text =
                                                'At least one special character (!@#\$%^&*)';
                                            break;
                                          case 'digit':
                                            text = 'At least one digit (0-9)';
                                            break;
                                          case 'lowercase':
                                            text =
                                                'At least one lowercase letter (a-z)';
                                            break;
                                          case 'uppercase':
                                            text =
                                                'At least one uppercase letter (A-Z)';
                                            break;
                                        }
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 8,
                                          ),
                                          child: Row(
                                            children: [
                                              AnimatedContainer(
                                                duration: const Duration(
                                                  milliseconds: 300,
                                                ),
                                                width: 18,
                                                height: 18,
                                                decoration: BoxDecoration(
                                                  color:
                                                      entry.value
                                                          ? const Color(
                                                            0xFF10B981,
                                                          )
                                                          : Colors.transparent,
                                                  border: Border.all(
                                                    color:
                                                        entry.value
                                                            ? const Color(
                                                              0xFF10B981,
                                                            )
                                                            : const Color(
                                                              0xFFCECECE,
                                                            ),
                                                    width: 2,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                ),
                                                child:
                                                    entry.value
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
                                                    color:
                                                        entry.value
                                                            ? const Color(
                                                              0xFF10B981,
                                                            )
                                                            : const Color(
                                                              0xFF7E7E7E,
                                                            ),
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
                              'Faculty',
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
                                  return 'Please select a faculty';
                                }
                                return null;
                              },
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
                              onChanged: (value) {
                                setDialogState(() {
                                  selectedFacultyName = value;
                                });
                              },
                              decoration: InputDecoration(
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
                        'Cancel',
                        style: GoogleFonts.poppins(
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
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
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'Save Changes',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
          ),
>>>>>>> 11e21a3a879868ca8cadc43689a4112dbd9432bf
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

<<<<<<< HEAD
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
              'Delete Admin',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 20,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to delete this admin?',
              style: GoogleFonts.poppins(fontSize: 15),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'User: ${user.userName}',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
=======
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
      builder:
          (dialogContext) => StatefulBuilder(
            builder:
                (context, setDialogState) => AlertDialog(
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
                        'Add New Admin',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 20,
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
                              label: 'User Name',
                              controller: nameController,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'User name is required';
                                }
                                if (value.trim().length < 3) {
                                  return 'User name must be at least 3 characters';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'Password',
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
                                  return 'Password is required';
                                }
                                if (!isPasswordValid()) {
                                  return 'Password does not meet requirements';
                                }
                                return null;
                              },
                              decoration: InputDecoration(
                                hintText: 'Enter password',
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
                                  borderSide: const BorderSide(
                                    color: Colors.red,
                                  ),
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
                              onTap:
                                  () => setDialogState(() {
                                    showPasswordRequirements = true;
                                  }),
                              onChanged:
                                  (value) => setDialogState(() {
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
                                  border: Border.all(
                                    color: const Color(0xFFE0E0E0),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children:
                                      passwordValidations.entries.map((entry) {
                                        String text = '';
                                        switch (entry.key) {
                                          case 'length':
                                            text = 'At least 6 characters';
                                            break;
                                          case 'nonAlphanumeric':
                                            text =
                                                'At least one special character (!@#\$%^&*)';
                                            break;
                                          case 'digit':
                                            text = 'At least one digit (0-9)';
                                            break;
                                          case 'lowercase':
                                            text =
                                                'At least one lowercase letter (a-z)';
                                            break;
                                          case 'uppercase':
                                            text =
                                                'At least one uppercase letter (A-Z)';
                                            break;
                                        }
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 8,
                                          ),
                                          child: Row(
                                            children: [
                                              AnimatedContainer(
                                                duration: const Duration(
                                                  milliseconds: 300,
                                                ),
                                                width: 18,
                                                height: 18,
                                                decoration: BoxDecoration(
                                                  color:
                                                      entry.value
                                                          ? const Color(
                                                            0xFF10B981,
                                                          )
                                                          : Colors.transparent,
                                                  border: Border.all(
                                                    color:
                                                        entry.value
                                                            ? const Color(
                                                              0xFF10B981,
                                                            )
                                                            : const Color(
                                                              0xFFCECECE,
                                                            ),
                                                    width: 2,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                ),
                                                child:
                                                    entry.value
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
                                                    color:
                                                        entry.value
                                                            ? const Color(
                                                              0xFF10B981,
                                                            )
                                                            : const Color(
                                                              0xFF7E7E7E,
                                                            ),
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
                              'Faculty',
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
                                  return 'Please select a faculty';
                                }
                                return null;
                              },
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
                              onChanged: (value) {
                                setDialogState(() {
                                  selectedFacultyName = value;
                                });
                              },
                              decoration: InputDecoration(
                                hintText: 'Select Faculty',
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
                              ),
                              isExpanded: true,
                            ),
                          ],
                        ),
                      ),
>>>>>>> 11e21a3a879868ca8cadc43689a4112dbd9432bf
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.poppins(
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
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
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'Create Account',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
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
      builder:
          (dialogContext) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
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
                  'Delete Admin',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Are you sure you want to delete this admin?',
                  style: GoogleFonts.poppins(fontSize: 15),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'User: ${user.userName}',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Faculty: ${user.facultyName}',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'This action cannot be undone.',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: Colors.red,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(
                  'Cancel',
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Delete',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
<<<<<<< HEAD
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
              'Delete',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
=======
>>>>>>> 11e21a3a879868ca8cadc43689a4112dbd9432bf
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
<<<<<<< HEAD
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
=======
      builder:
          (dialogContext) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
>>>>>>> 11e21a3a879868ca8cadc43689a4112dbd9432bf
            ),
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
                    user.isActive
                        ? Icons.lock_outline
                        : Icons.lock_open_outlined,
                    color: user.isActive ? Colors.orange : Colors.green,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  user.isActive ? 'Lock Account' : 'Unlock Account',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
            content: Text(
              user.isActive
                  ? 'Are you sure you want to lock ${user.userName}\'s account? They will not be able to access the system.'
                  : 'Are you sure you want to unlock ${user.userName}\'s account? They will regain access to the system.',
              style: GoogleFonts.poppins(fontSize: 15),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(
                  'Cancel',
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  user.isActive ? 'Lock' : 'Unlock',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
<<<<<<< HEAD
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
              user.isActive ? 'Lock' : 'Unlock',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
=======
>>>>>>> 11e21a3a879868ca8cadc43689a4112dbd9432bf
    );

    if (result == true && mounted) {
      context.read<FacultyAdminsCubit>().lockAccount(
        user.userId,
        user.isActive,
      );
    }
  }

  Widget _buildDialogTextField({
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
              const SizedBox(height: 40),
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
                            'Admin account created successfully',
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
                        return buildLoadingState();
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
                          'Processing...',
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
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Faculty Admin Accounts',
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF061023),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Create and manage faculty administrator accounts',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF7E7E7E),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 20),
        ElevatedButton.icon(
          onPressed: () => _showAddDialog(context),
          icon: const Icon(Icons.add, size: 20),
          label: Text(
            'Add Admin',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF12527F),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 2,
          ),
        ),
      ],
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
            'Error Loading Admins',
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
            label: const Text('Retry'),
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
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            spreadRadius: 0,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF12527F),
                  const Color(0xFF12527F).withOpacity(0.7),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                user.userName.isNotEmpty ? user.userName[0].toUpperCase() : '?',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 24,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.userName,
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF061023),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.school_outlined,
                      size: 16,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        user.facultyName,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          buildStatusBadge(user.isActive),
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
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF12527F).withOpacity(0.05),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.people_outline,
                color: Color(0xFF12527F),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                '${users.length} ${users.length == 1 ? 'Admin' : 'Admins'}',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF12527F),
                ),
              ),
            ],
          ),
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
          tooltip: 'Edit',
          onPressed: () => _showEditDialog(context, user),
        ),
        const SizedBox(width: 4),
        buildActionButton(
          icon: user.isActive ? Icons.lock_outline : Icons.lock_open_outlined,
          color: user.isActive ? Colors.orange : Colors.green,
          tooltip: user.isActive ? 'Lock Account' : 'Unlock Account',
          onPressed: () => _showLockConfirmation(context, user),
        ),
        const SizedBox(width: 4),
        buildActionButton(
          icon: Icons.delete_outline,
          color: Colors.red,
          tooltip: 'Delete',
          onPressed: () => _showDeleteConfirmation(context, user),
        ),
      ],
    );
  }
}
