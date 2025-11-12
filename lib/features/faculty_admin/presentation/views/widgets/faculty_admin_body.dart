import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/features/faculty_admin/data/models/update_user_request_model.dart';
import 'package:whatsapp/features/faculty_admin/data/models/user_model.dart';
import 'package:whatsapp/features/faculty_admin/presentation/cubit/users_list_cubit.dart';
import 'package:whatsapp/features/faculty_admin/presentation/cubit/users_list_state.dart';
import 'package:whatsapp/features/faculty_admin/presentation/views/add_admin_view.dart';
import 'package:whatsapp/features/faculty_admin/presentation/views/widgets/add_admin_button.dart';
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
      context.read<UsersListCubit>().getUsers();
    });
  }

  void _addFacultyAdmin() async {
    await Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const AddAdminView(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return child;
        },
        transitionDuration: Duration.zero,
      ),
    );

    if (mounted) {
      context.read<UsersListCubit>().refreshUsers();
    }
  }

  void _showEditDialog(BuildContext context, UserModel user) {
    final nameController = TextEditingController(text: user.userName);
    final passwordController = TextEditingController();
    String? selectedFacultyName = user.facultyName;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'Edit Admin',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: SingleChildScrollView(
          child: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'User Name',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    hintText: 'Enter user name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Password',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    hintText: 'Enter new password',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Faculty',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: selectedFacultyName,
                  items: _faculties.keys.map((faculty) {
                    return DropdownMenuItem<String>(
                      value: faculty,
                      child: Text(
                        faculty,
                        style: GoogleFonts.poppins(fontSize: 14),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    selectedFacultyName = value;
                  },
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.trim().isEmpty) {
                _showSnackBar('Please enter user name', isError: true);
                return;
              }
              if (passwordController.text.isEmpty) {
                _showSnackBar('Please enter password', isError: true);
                return;
              }
              if (selectedFacultyName == null) {
                _showSnackBar('Please select a faculty', isError: true);
                return;
              }

              final updateRequest = UpdateUserRequestModel(
                userName: nameController.text.trim(),
                password: passwordController.text,
                facultyId: _faculties[selectedFacultyName]!,
              );

              context.read<UsersListCubit>().updateUser(
                    userId: user.userId,
                    updateUser: updateRequest,
                  );

              Navigator.of(dialogContext).pop();
              _showSnackBar('Admin updated successfully');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF12527F),
            ),
            child: Text(
              'Save',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, UserModel user) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'Delete Admin',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Are you sure you want to delete ${user.userName}?',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<UsersListCubit>().deleteUser(user.userId);
              Navigator.of(dialogContext).pop();
              _showSnackBar('Admin deleted successfully');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: Text(
              'Delete',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showLockConfirmation(BuildContext context, UserModel user) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          user.isActive ? 'Lock Account' : 'Unlock Account',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          user.isActive
              ? 'Are you sure you want to lock ${user.userName}\'s account?'
              : 'Are you sure you want to unlock ${user.userName}\'s account?',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<UsersListCubit>().lockAccount(user.userId);
              Navigator.of(dialogContext).pop();
              _showSnackBar(
                user.isActive
                    ? 'Account locked successfully'
                    : 'Account unlocked successfully',
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  user.isActive ? Colors.orange : Colors.green,
            ),
            child: Text(
              user.isActive ? 'Lock' : 'Unlock',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final baseTextStyle = GoogleFonts.poppins();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(baseTextStyle),
          const SizedBox(height: 40),
          Expanded(
            child: BlocConsumer<UsersListCubit, UsersListState>(
              listener: (context, state) {
                if (state is UsersListError) {
                  _showSnackBar(state.message, isError: true);
                }
              },
              builder: (context, state) {
                if (state is UsersListLoading) {
                  return _buildLoadingState();
                } else if (state is UsersListError) {
                  return _buildErrorState(state.message);
                } else if (state is UsersListLoaded) {
                  if (state.isEmpty) {
                    return const NoResulstWidget();
                  }
                  return _buildAdminsList(state.users);
                }
                return const NoResulstWidget();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(TextStyle baseTextStyle) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Faculty Admin Accounts',
              style: baseTextStyle.copyWith(
                fontSize: 24,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF061023),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Create and manage faculty administrator accounts',
              style: baseTextStyle.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF7E7E7E),
              ),
            ),
          ],
        ),
        AddAdminButton(onPressed: _addFacultyAdmin),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            color: Color(0xFF12527F),
          ),
          const SizedBox(height: 16),
          Text(
            'Loading admins...',
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red,
          ),
          const SizedBox(height: 16),
          Text(
            'Error Loading Admins',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.red,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              context.read<UsersListCubit>().getUsers();
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF12527F),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminsList(List<UserModel> users) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Text(
            '${users.length} ${users.length == 1 ? 'Admin' : 'Admins'}',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: users.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final user = users[index];
              return _buildUserCard(user);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildUserCard(UserModel user) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.blue[100],
            radius: 24,
            child: Text(
              user.userName.isNotEmpty ? user.userName[0].toUpperCase() : '?',
              style: GoogleFonts.poppins(
                color: Colors.blue[700],
                fontWeight: FontWeight.w600,
                fontSize: 18,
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
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF061023),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.facultyName,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          _buildStatusBadge(user.isActive),
          const SizedBox(width: 16),
          _buildActionButtons(user),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isActive ? Colors.green[50] : Colors.red[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        isActive ? 'Active' : 'Locked',
        style: GoogleFonts.poppins(
          fontSize: 12,
          color: isActive ? Colors.green[700] : Colors.red[700],
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildActionButtons(UserModel user) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: () => _showEditDialog(context, user),
          icon: const Icon(Icons.edit_outlined),
          color: const Color(0xFF12527F),
          tooltip: 'Edit',
        ),
        IconButton(
          onPressed: () => _showLockConfirmation(context, user),
          icon: Icon(
            user.isActive ? Icons.lock_outline : Icons.lock_open_outlined,
          ),
          color: user.isActive ? Colors.orange : Colors.green,
          tooltip: user.isActive ? 'Lock Account' : 'Unlock Account',
        ),
        IconButton(
          onPressed: () => _showDeleteConfirmation(context, user),
          icon: const Icon(Icons.delete_outline),
          color: Colors.red,
          tooltip: 'Delete',
        ),
      ],
    );
  }
}