import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/constants/app_constants.dart';
import 'package:whatsapp/features/faculty_management/data/models/faculty_structure_models.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_cubit.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_state.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/l10n/app_localizations.dart';
import 'package:whatsapp/core/widgets/empty_state_widget.dart';

class FacultyResourcesView extends StatelessWidget {
  const FacultyResourcesView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<FacultyManagementCubit>(),
      child: const FacultyResourcesBody(),
    );
  }
}

class FacultyResourcesBody extends StatefulWidget {
  const FacultyResourcesBody({super.key});

  @override
  State<FacultyResourcesBody> createState() => _FacultyResourcesBodyState();
}

class _FacultyResourcesBodyState extends State<FacultyResourcesBody> {
  int _selectedTab = 0; // 0 for Doctors, 1 for Departments

  @override
  void initState() {
    super.initState();
    context.read<FacultyManagementCubit>().fetchInstructors();
    context.read<FacultyManagementCubit>().fetchDepartments();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<FacultyManagementCubit, FacultyManagementState>(
      listener: (context, state) {
        if (state.successMessage != null) {
          String message = state.successMessage!;
          final l10n = AppLocalizations.of(context)!;

          if (message == 'instructorAddedSuccessfully') {
            message = l10n.instructorAddedSuccessfully;
          } else if (message == 'instructorUpdatedSuccessfully') {
            message = l10n.instructorUpdatedSuccessfully;
          } else if (message == 'instructorDeletedSuccessfully') {
            message = l10n.instructorDeletedSuccessfully;
          } else if (message == 'departmentAddedSuccessfully') {
            message = l10n.departmentAddedSuccessfully;
          } else if (message == 'departmentUpdatedSuccessfully') {
            message = l10n.departmentUpdatedSuccessfully;
          } else if (message == 'departmentDeletedSuccessfully') {
            message = l10n.departmentDeletedSuccessfully;
          }

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }

        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: _buildAppBar(l10n),
          body: state.isLoading 
            ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
            : Column(
                children: [
                  _buildHeaderStats(l10n, state),
                  _buildCustomTabPicker(l10n),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _selectedTab == 0 
                        ? _buildDoctorsList(context, state, l10n)
                        : _buildDepartmentsList(context, state, l10n),
                    ),
                  ),
                ],
              ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(AppLocalizations l10n) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      automaticallyImplyLeading: false,
      title: Text(l10n.facultyResources, 
        style: GoogleFonts.cairo(fontSize: 22.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
      actions: [
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.help_outline_rounded, color: Color(0xFF64748B)),
        ),
        20.w.pw,
      ],
    );
  }

  Widget _buildHeaderStats(AppLocalizations l10n, FacultyManagementState state) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.all(24.w),
      padding: EdgeInsets.all(40.w),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2C6D9E), Color(0xFF1B4D73)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(60.r),
          topRight: Radius.circular(15.r),
          bottomLeft: Radius.circular(15.r),
          bottomRight: Radius.circular(60.r),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2C6D9E).withOpacity(0.25),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildStatItem(Icons.person_outline_rounded, state.doctors.length.toString(), l10n.doctors),
          Container(width: 1, height: 50, color: Colors.white12, margin: EdgeInsets.symmetric(horizontal: 40.w)),
          _buildStatItem(Icons.business_center_outlined, state.departments.length.toString(), l10n.departments),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ElevatedButton.icon(
                onPressed: () => _selectedTab == 0 
                  ? _showAddDoctorDialog(context, state.departments) 
                  : _showAddDepartmentDialog(context),
                icon: const Icon(Icons.add_rounded, size: 20, color: Color(0xFF2C6D9E)),
                label: Text(_selectedTab == 0 ? l10n.addFacultyStaff : l10n.addNewDepartment, 
                  style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 14.sp, color: const Color(0xFF2C6D9E))),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF2C6D9E),
                  padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 18.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                  elevation: 0,
                ),
              ),
              12.h.ph,
              Text(l10n.latestAvailableResources, style: GoogleFonts.cairo(color: Colors.white60, fontSize: 12.sp)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String count, String label) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(16.r)),
          child: Icon(icon, color: Colors.white70, size: 28.sp),
        ),
        20.w.pw,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(count, style: GoogleFonts.poppins(fontSize: 28.sp, fontWeight: FontWeight.bold, color: Colors.white)),
            Text(label, style: GoogleFonts.cairo(fontSize: 14.sp, color: Colors.white60)),
          ],
        ),
      ],
    );
  }

  Widget _buildCustomTabPicker(AppLocalizations l10n) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Container(
        padding: EdgeInsets.all(6.w),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16.r)),
        child: Row(
          children: [
            Expanded(child: _buildTabItem(0, l10n.doctors, Icons.person_search_outlined)),
            Expanded(child: _buildTabItem(1, l10n.departments, Icons.account_balance_outlined)),
          ],
        ),
      ),
    );
  }

  Widget _buildTabItem(int index, String label, IconData icon) {
    final isSelected = _selectedTab == index;
    return InkWell(
      onTap: () => setState(() => _selectedTab = index),
      borderRadius: BorderRadius.circular(12.r),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(vertical: 14.h),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2C6D9E).withOpacity(0.08) : Colors.transparent,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? const Color(0xFF2C6D9E) : Colors.grey[400], size: 22.sp),
            12.w.pw,
            Text(
              label,
              style: GoogleFonts.cairo(
                fontSize: 16.sp,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? const Color(0xFF2C6D9E) : Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorsList(BuildContext context, FacultyManagementState state, AppLocalizations l10n) {
    if (state.doctors.isEmpty) {
      return EmptyStateWidget(
        title: state.errorMessage != null ? l10n.noResultFound : l10n.noFacultyStaffAdded,
        description: state.errorMessage ?? l10n.latestAvailableResources,
        icon: Icons.people_outline,
        onRetry: () {
          if (state.errorMessage != null) {
            context.read<FacultyManagementCubit>().fetchInstructors();
          } else {
            _showAddDoctorDialog(context, state.departments);
          }
        },
        retryText: state.errorMessage != null ? l10n.tryAgain : l10n.addFacultyStaff,
      );
    }
    
    return GridView.builder(
      padding: EdgeInsets.all(24.w),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: MediaQuery.of(context).size.width > 1200 ? 5 : (MediaQuery.of(context).size.width > 800 ? 3 : 1),
        crossAxisSpacing: 20.w,
        mainAxisSpacing: 20.h,
        mainAxisExtent: 320.h, // Significantly increased for responsiveness
      ),
      itemCount: state.doctors.length,
      itemBuilder: (context, index) {
        final doctor = state.doctors[index];
        return MemberCard(
          name: doctor.name,
          department: doctor.department,
          onEdit: () => _showEditDoctorDialog(context, doctor, state.departments),
          onDelete: () => context.read<FacultyManagementCubit>().deleteDoctor(doctor.id),
        );
      },
    );
  }

  Widget _buildDepartmentsList(BuildContext context, FacultyManagementState state, AppLocalizations l10n) {
    if (state.departments.isEmpty) {
      return EmptyStateWidget(
        title: state.errorMessage != null ? l10n.noResultFound : l10n.noDepartmentsAdded,
        description: state.errorMessage ?? l10n.noDepartment,
        icon: Icons.account_balance_outlined,
        onRetry: () {
          if (state.errorMessage != null) {
            context.read<FacultyManagementCubit>().fetchDepartments();
          } else {
            _showAddDepartmentDialog(context);
          }
        },
        retryText: state.errorMessage != null ? l10n.tryAgain : l10n.addNewDepartment,
      );
    }

    return GridView.builder(
      padding: EdgeInsets.all(24.w),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: MediaQuery.of(context).size.width > 1200 ? 5 : (MediaQuery.of(context).size.width > 800 ? 3 : 1),
        crossAxisSpacing: 20.w,
        mainAxisSpacing: 20.h,
        mainAxisExtent: 320.h, // Standardized to 320 to prevent any overflow
      ),
      itemCount: state.departments.length,
      itemBuilder: (context, index) {
        final dept = state.departments[index];
        return DepartmentCard(
          name: dept.name,
          onEdit: () => _showEditDepartmentDialog(context, dept),
          onDelete: () => context.read<FacultyManagementCubit>().deleteDepartment(dept.id),
        );
      },
    );
  }

  Widget _buildIconBox(IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12.r)),
      child: Icon(icon, color: color, size: 24.sp),
    );
  }

  Widget _buildActionMenu({required VoidCallback onEdit, required VoidCallback onDelete}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(icon: const Icon(Icons.edit_note_rounded, color: Colors.blue), onPressed: onEdit),
        IconButton(icon: const Icon(Icons.delete_sweep_rounded, color: Colors.red), onPressed: onDelete),
      ],
    );
  }



  void _showAddDoctorDialog(BuildContext context, List<DepartmentModel> departments) {
    _showMemberDialog(context, departments: departments);
  }

  void _showEditDoctorDialog(BuildContext context, DoctorModel doctor, List<DepartmentModel> departments) {
    _showMemberDialog(context, doctor: doctor, departments: departments);
  }

  void _showMemberDialog(BuildContext context, {DoctorModel? doctor, required List<DepartmentModel> departments}) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<FacultyManagementCubit>();
    final nameController = TextEditingController(text: doctor?.name);
    final facultyId = GetStoragePrefs.read<int>(AppConstants.facultyId) ?? 0;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
        title: Text(doctor == null ? l10n.addNewMember : l10n.editData, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: l10n.doctorName,
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide.none),
                prefixIcon: const Icon(Icons.person_outline_rounded, color: Color(0xFF2C6D9E)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel, style: GoogleFonts.cairo(color: Colors.grey))),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                if (doctor == null) {
                  cubit.addDoctor(nameController.text, facultyId);
                } else {
                  cubit.updateDoctor(doctor.id, nameController.text, facultyId);
                }
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2C6D9E),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
            child: Text(l10n.saveChanges, style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showAddDepartmentDialog(BuildContext context) {
    _showDeptDialog(context);
  }

  void _showEditDepartmentDialog(BuildContext context, DepartmentModel dept) {
    _showDeptDialog(context, dept: dept);
  }

  void _showDeptDialog(BuildContext context, {DepartmentModel? dept}) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<FacultyManagementCubit>();
    final controller = TextEditingController(text: dept?.name);
    final facultyId = GetStoragePrefs.read<int>(AppConstants.facultyId) ?? 0;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
        title: Text(dept == null ? l10n.addNewDepartment : l10n.editDepartment, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: l10n.departmentName,
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel, style: GoogleFonts.cairo(color: Colors.grey))),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                if (dept == null) {
                  cubit.addDepartment(controller.text, facultyId);
                } else {
                  cubit.updateDepartment(dept.id, controller.text, facultyId);
                }
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2C6D9E),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
            child: Text(l10n.saveChanges, style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class MemberCard extends StatelessWidget {
  final String name;
  final String? department;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const MemberCard({
    super.key,
    required this.name,
    this.department,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2C6D9E).withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30.r),
        child: Stack(
          children: [
            // Top Accent
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 60.h,
              child: Container(color: const Color(0xFFF8FAFC)),
            ),
            Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildActionCircle(Icons.edit_note_rounded, Colors.blue, onEdit),
                      _buildActionCircle(Icons.delete_sweep_rounded, Colors.red, onDelete),
                    ],
                  ),
                  CircleAvatar(
                    radius: 40.r,
                    backgroundColor: Colors.white,
                    child: CircleAvatar(
                      radius: 36.r,
                      backgroundColor: const Color(0xFFF1F5F9),
                      child: Icon(Icons.person_rounded, size: 45.sp, color: const Color(0xFF2C6D9E)),
                    ),
                  ),
                  16.h.ph,
                  Text(
                    name, 
                    style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16.sp, color: const Color(0xFF1E293B)), 
                    textAlign: TextAlign.center, 
                    maxLines: 2, 
                    overflow: TextOverflow.ellipsis
                  ),
                  if (department != null && department!.isNotEmpty) ...[
                    8.h.ph,
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2C6D9E).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Text(
                        department!, 
                        style: GoogleFonts.cairo(fontSize: 10.sp, color: const Color(0xFF2C6D9E), fontWeight: FontWeight.bold)
                      ),
                    ),
                  ] else ...[
                    8.h.ph,
                    Text(l10n.facultyStaff, style: GoogleFonts.cairo(fontSize: 12.sp, color: Colors.grey[400])),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCircle(IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.all(8.w),
        decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: const Color(0xFFF1F5F9))),
        child: Icon(icon, color: color, size: 20.sp),
      ),
    );
  }
}

class DepartmentCard extends StatelessWidget {
  final String name;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const DepartmentCard({
    super.key,
    required this.name,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2C6D9E).withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30.r),
        child: Stack(
          children: [
            // Top Accent
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 60.h,
              child: Container(color: const Color(0xFFF8FAFC)),
            ),
            Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildActionCircle(Icons.edit_note_rounded, Colors.blue, onEdit),
                      _buildActionCircle(Icons.delete_sweep_rounded, Colors.red, onDelete),
                    ],
                  ),
                  10.h.ph,
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
                      ],
                    ),
                    child: Icon(Icons.account_balance_rounded, color: const Color(0xFF2C6D9E), size: 35.sp),
                  ),
                  20.h.ph,
                  Text(
                    name, 
                    style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 18.sp, color: const Color(0xFF1E293B)), 
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  8.h.ph,
                  Text(l10n.certifiedDepartment, style: GoogleFonts.cairo(fontSize: 12.sp, color: Colors.grey[400])),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCircle(IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.all(8.w),
        decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: const Color(0xFFF1F5F9))),
        child: Icon(icon, color: color, size: 20.sp),
      ),
    );
  }
}

// Local extensions removed in favor of core extensions
