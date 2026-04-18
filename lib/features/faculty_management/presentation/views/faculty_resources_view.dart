import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/features/faculty_management/data/models/faculty_structure_models.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_cubit.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_state.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class FacultyResourcesView extends StatelessWidget {
  const FacultyResourcesView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => FacultyManagementCubit(),
      child: const FacultyResourcesBody(),
    );
  }
}

class FacultyResourcesBody extends StatelessWidget {
  const FacultyResourcesBody({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF9FAFB),
        appBar: AppBar(
          title: Text(l10n.facultyResources, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.doctors, icon: const Icon(Icons.person_outline)),
              Tab(text: l10n.departments, icon: const Icon(Icons.business_outlined)),
            ],
            labelStyle: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16.sp),
            indicatorColor: Colors.white,
            indicatorWeight: 4,
          ),
        ),
        body: BlocConsumer<FacultyManagementCubit, FacultyManagementState>(
          listener: (context, state) {
            if (state.successMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.successMessage!), backgroundColor: AppColors.success),
              );
            }
          },
          builder: (context, state) {
            return TabBarView(
              children: [
                _buildDoctorsList(context, state, l10n),
                _buildDepartmentsList(context, state, l10n),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildDoctorsList(BuildContext context, FacultyManagementState state, AppLocalizations l10n) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 32.h),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.doctors,
                style: GoogleFonts.cairo(fontSize: 24.sp, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
              ),
              ElevatedButton.icon(
                onPressed: () => _showAddDoctorDialog(context, state.departments),
                icon: const Icon(Icons.person_add_alt_1_outlined),
                label: Text(l10n.addFacultyStaff, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
              ),
            ],
          ),
          32.h.ph,
          Expanded(
            child: state.doctors.isEmpty
                ? _buildEmptyState(context, Icons.people_outline, l10n.noFacultyStaffAdded)
                : GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: MediaQuery.of(context).size.width > 1200 ? 3 : 2,
                      crossAxisSpacing: 20.w,
                      mainAxisSpacing: 20.h,
                      mainAxisExtent: 100.h,
                    ),
                    itemCount: state.doctors.length,
                    itemBuilder: (context, index) {
                      final doctor = state.doctors[index];
                      return ResourceCard(
                        title: doctor.name,
                        subtitle: doctor.department ?? l10n.noDepartment,
                        icon: Icons.person,
                        onEdit: () => _showEditDoctorDialog(context, doctor, state.departments),
                        onDelete: () => context.read<FacultyManagementCubit>().deleteDoctor(doctor.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDepartmentsList(BuildContext context, FacultyManagementState state, AppLocalizations l10n) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 32.h),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.departments,
                style: GoogleFonts.cairo(fontSize: 24.sp, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
              ),
              ElevatedButton.icon(
                onPressed: () => _showAddDepartmentDialog(context),
                icon: const Icon(Icons.add_business_outlined),
                label: Text(l10n.addNewDepartment, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
              ),
            ],
          ),
          32.h.ph,
          Expanded(
            child: state.departments.isEmpty
                ? _buildEmptyState(context, Icons.business_outlined, l10n.noDepartmentsAdded)
                : GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: MediaQuery.of(context).size.width > 1200 ? 4 : 2,
                      crossAxisSpacing: 20.w,
                      mainAxisSpacing: 20.h,
                      mainAxisExtent: 100.h,
                    ),
                    itemCount: state.departments.length,
                    itemBuilder: (context, index) {
                      final dept = state.departments[index];
                      return ResourceCard(
                        title: dept.name,
                        icon: Icons.business,
                        onEdit: () => _showEditDepartmentDialog(context, dept),
                        onDelete: () => context.read<FacultyManagementCubit>().deleteDepartment(dept.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, IconData icon, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 60.sp, color: Colors.grey[300]),
          16.h.ph,
          Text(message, style: GoogleFonts.cairo(fontSize: 16.sp, color: Colors.grey[400])),
        ],
      ),
    );
  }

  void _showAddDoctorDialog(BuildContext context, List<DepartmentModel> departments) {
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController();
    String? selectedDept;
    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(l10n.addNewMember, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(hintText: l10n.doctorName, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r))),
              ),
              16.h.ph,
              DropdownButtonFormField<String>(
                value: selectedDept,
                decoration: InputDecoration(hintText: l10n.chooseDepartment, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r))),
                items: departments.map((d) => DropdownMenuItem(value: d.name, child: Text(d.name))).toList(),
                onChanged: (val) => setState(() => selectedDept = val),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  context.read<FacultyManagementCubit>().addDoctor(nameController.text, selectedDept);
                  Navigator.pop(context);
                }
              },
              child: Text(l10n.saveChanges),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditDoctorDialog(BuildContext context, DoctorModel doctor, List<DepartmentModel> departments) {
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController(text: doctor.name);
    String? selectedDept = doctor.department;
    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(l10n.editData, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)))),
              16.h.ph,
              DropdownButtonFormField<String>(
                value: selectedDept,
                decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r))),
                items: departments.map((d) => DropdownMenuItem(value: d.name, child: Text(d.name))).toList(),
                onChanged: (val) => setState(() => selectedDept = val),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  context.read<FacultyManagementCubit>().updateDoctor(doctor.id, nameController.text, selectedDept);
                  Navigator.pop(context);
                }
              },
              child: Text(l10n.saveChanges),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddDepartmentDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.addNewDepartment, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(hintText: l10n.departmentName, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r))),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                context.read<FacultyManagementCubit>().addDepartment(controller.text);
                Navigator.pop(context);
              }
            },
            child: Text(l10n.saveChanges),
          ),
        ],
      ),
    );
  }

  void _showEditDepartmentDialog(BuildContext context, DepartmentModel dept) {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: dept.name);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.editDepartment, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        content: TextField(controller: controller, decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                context.read<FacultyManagementCubit>().updateDepartment(dept.id, controller.text);
                Navigator.pop(context);
              }
            },
            child: Text(l10n.saveChanges),
          ),
        ],
      ),
    );
  }
}

class ResourceCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ResourceCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey[100]!),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        leading: Container(
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            color: AppColors.primaryBlue.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.primaryBlue),
        ),
        title: Text(title, style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 14.sp)),
        subtitle: subtitle != null ? Text(subtitle!, style: GoogleFonts.cairo(fontSize: 12.sp, color: Colors.grey[500])) : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: const Icon(Icons.edit_outlined, size: 20, color: Colors.blue), onPressed: onEdit),
            IconButton(icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red), onPressed: onDelete),
          ],
        ),
      ),
    );
  }
}

// Local extensions removed in favor of core extensions
