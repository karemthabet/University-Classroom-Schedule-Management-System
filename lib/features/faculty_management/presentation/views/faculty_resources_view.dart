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
import 'package:whatsapp/features/staff_schedules/presentation/views/doctor_schedule_view.dart';

class FacultyResourcesView extends StatelessWidget {
  final Function(DoctorModel)? onDoctorTap;
  final int? facultyId;
  final bool isReadOnly;
  final bool hideHeader;

  const FacultyResourcesView({
    super.key,
    this.onDoctorTap,
    this.facultyId,
    this.isReadOnly = false,
    this.hideHeader = false,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<FacultyManagementCubit>(),
      child: FacultyResourcesBody(
        onDoctorTap: onDoctorTap,
        facultyId: facultyId,
        isReadOnly: isReadOnly,
        hideHeader: hideHeader,
      ),
    );
  }
}

class FacultyResourcesBody extends StatefulWidget {
  final Function(DoctorModel)? onDoctorTap;
  final int? facultyId;
  final bool isReadOnly;
  final bool hideHeader;

  const FacultyResourcesBody({
    super.key,
    this.onDoctorTap,
    this.facultyId,
    this.isReadOnly = false,
    this.hideHeader = false,
  });

  @override
  State<FacultyResourcesBody> createState() => _FacultyResourcesBodyState();
}

class _FacultyResourcesBodyState extends State<FacultyResourcesBody> {
  int _selectedTab = 0; // 0 for Doctors, 1 for Departments
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    final cubit = context.read<FacultyManagementCubit>();
    if (widget.facultyId != null) {
      cubit.fetchInstructorsByFacultyId(widget.facultyId!);
      cubit.fetchDepartmentsByFacultyId(widget.facultyId!);
    } else {
      cubit.fetchInstructors();
      cubit.fetchDepartments();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
              content: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: Colors.white),
                  12.w.pw,
                  Expanded(child: Text(message, style: GoogleFonts.cairo(fontWeight: FontWeight.w500))),
                ],
              ),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
              margin: EdgeInsets.all(16.w),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
              elevation: 8,
            ),
          );
        }

        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.error_rounded, color: Colors.white),
                  12.w.pw,
                  Expanded(child: Text(state.errorMessage!, style: GoogleFonts.cairo(fontWeight: FontWeight.w500))),
                ],
              ),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
              margin: EdgeInsets.all(16.w),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
              elevation: 8,
            ),
          );
        }
      },
      builder: (context, state) {
        final filteredDoctors = state.doctors.where((doc) => doc.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

        return Scaffold(
          backgroundColor: const Color(0xFFF0F2F5),
          appBar: widget.hideHeader ? null : _buildModernAppBar(l10n),
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    _buildModernHeader(l10n, state),
                    widget.hideHeader ? 0.h.ph : 24.h.ph,
                    _buildCustomTabPicker(l10n),
                    if (_selectedTab == 0) ...[
                      16.h.ph,
                      _buildSearchBar(l10n),
                    ],
                    16.h.ph,
                  ],
                ),
              ),
              if (state.isLoading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator(color: AppColors.primaryBlue)),
                )
              else if (_selectedTab == 0)
                _buildDoctorsSliverList(context, filteredDoctors, l10n, state)
              else
                _buildDepartmentsSliverList(context, state, l10n),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearchBar(AppLocalizations l10n) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 24.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (val) => setState(() => _searchQuery = val),
        style: GoogleFonts.cairo(fontSize: 15.sp),
        decoration: InputDecoration(
          hintText: l10n.searchFacultyMember,
          hintStyle: GoogleFonts.cairo(color: Colors.grey[400], fontSize: 14.sp),
          prefixIcon: Icon(Icons.search_rounded, color: AppColors.primaryBlue, size: 22.sp),
          suffixIcon: _searchQuery.isNotEmpty 
            ? IconButton(
                icon: const Icon(Icons.clear_rounded, color: Colors.grey),
                onPressed: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
              )
            : null,
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildModernAppBar(AppLocalizations l10n) {
    return AppBar(
      backgroundColor: AppColors.primaryBlue,
      elevation: 0,
      centerTitle: false,
      automaticallyImplyLeading: true,
      title: Text(l10n.facultyResources, 
        style: GoogleFonts.cairo(fontSize: 22.sp, fontWeight: FontWeight.bold, color: Colors.white)),
      actions: [
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.help_outline_rounded, color: Colors.white70),
        ),
        12.w.pw,
      ],
    );
  }

  Widget _buildModernHeader(AppLocalizations l10n, FacultyManagementState state) {
    if (widget.hideHeader) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 32.h),
      decoration: BoxDecoration(
        color: AppColors.primaryBlue,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40.r),
          bottomRight: Radius.circular(40.r),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Container(
        padding: EdgeInsets.all(24.w),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(30.r),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20.r),
                    boxShadow: [
                      BoxShadow(color: Colors.black12, blurRadius: 10, offset: const Offset(0, 5)),
                    ],
                  ),
                  child: Icon(
                    _selectedTab == 0 ? Icons.people_alt_rounded : Icons.account_balance_rounded, 
                    color: AppColors.primaryBlue, 
                    size: 30.sp
                  ),
                ),
                20.w.pw,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedTab == 0 ? l10n.doctors : l10n.departments,
                        style: GoogleFonts.cairo(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        _selectedTab == 0 
                          ? '${state.doctors.length} ${l10n.doctors}' 
                          : '${state.departments.length} ${l10n.departments}',
                        style: GoogleFonts.cairo(
                          fontSize: 13.sp,
                          color: Colors.white.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                if (!widget.isReadOnly)
                  ElevatedButton.icon(
                    onPressed: () => _selectedTab == 0 
                      ? _showAddDoctorDialog(context, state.departments) 
                      : _showAddDepartmentDialog(context),
                    icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
                    label: Text(_selectedTab == 0 ? l10n.addFacultyStaff : l10n.addNewDepartment, 
                      style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primaryBlue,
                      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                      elevation: 0,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomTabPicker(AppLocalizations l10n) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 24.w),
      padding: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22.r),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Expanded(child: _buildTabItem(0, l10n.doctors, Icons.person_search_rounded)),
          Expanded(child: _buildTabItem(1, l10n.departments, Icons.account_balance_rounded)),
        ],
      ),
    );
  }

  Widget _buildTabItem(int index, String label, IconData icon) {
    final isSelected = _selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() {
        _selectedTab = index;
        if (index != 0) {
          _searchQuery = '';
          _searchController.clear();
        }
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: EdgeInsets.symmetric(vertical: 14.h),
        decoration: BoxDecoration(
          gradient: isSelected ? LinearGradient(
            colors: [AppColors.primaryBlue, AppColors.primaryBlue.withBlue(180)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ) : null,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: isSelected ? [
            BoxShadow(color: AppColors.primaryBlue.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6))
          ] : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, 
              color: isSelected ? Colors.white : Colors.grey[400], 
              size: 20.sp),
            12.w.pw,
            Text(
              label,
              style: GoogleFonts.cairo(
                fontSize: 15.sp,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? Colors.white : Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorsSliverList(BuildContext context, List<DoctorModel> doctors, AppLocalizations l10n, FacultyManagementState state) {
    if (doctors.isEmpty) {
      final hasError = state.errorMessage != null && _searchQuery.isEmpty;
      return SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyStateWidget(
          title: _searchQuery.isNotEmpty 
            ? l10n.noResultsFound 
            : (hasError ? l10n.noResultFound : l10n.noFacultyStaffAdded),
          description: _searchQuery.isNotEmpty 
            ? l10n.noResultsFoundForYourSearch 
            : (hasError ? state.errorMessage : l10n.latestAvailableResources),
          icon: Icons.people_outline,
          onRetry: () {
            if (_searchQuery.isNotEmpty) {
              setState(() {
                _searchQuery = '';
                _searchController.clear();
              });
            } else if (hasError) {
              context.read<FacultyManagementCubit>().fetchInstructors();
            } else {
              _showAddDoctorDialog(context, state.departments);
            }
          },
          retryText: _searchQuery.isNotEmpty 
            ? l10n.clearSearch 
            : (hasError ? l10n.tryAgain : l10n.addFacultyStaff),
        ),
      );
    }
    
    return SliverPadding(
      padding: EdgeInsets.all(24.w),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: MediaQuery.of(context).size.width > 1200 ? 5 : (MediaQuery.of(context).size.width > 800 ? 3 : 1),
          crossAxisSpacing: 20.w,
          mainAxisSpacing: 20.h,
          mainAxisExtent: 310.h,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final doctor = doctors[index];
            return MemberCard(
              name: doctor.name,
              department: doctor.department,
              onTap: () {
                if (widget.onDoctorTap != null) {
                  widget.onDoctorTap!.call(doctor);
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DoctorScheduleView(
                        instructorId: doctor.id,
                        instructorName: doctor.name,
                      ),
                    ),
                  );
                }
              },
              onEdit: () => _showEditDoctorDialog(context, doctor, state.departments),
              onDelete: () => _showDeleteMemberConfirmation(context, doctor),
              isReadOnly: widget.isReadOnly,
            );
          },
          childCount: doctors.length,
        ),
      ),
    );
  }

  Widget _buildDepartmentsSliverList(BuildContext context, FacultyManagementState state, AppLocalizations l10n) {
    if (state.departments.isEmpty) {
      final bool isNoDeptsError = state.errorMessage != null && state.errorMessage!.contains('No departments found');
      
      return SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyStateWidget(
          title: isNoDeptsError ? l10n.noDepartmentsAdded : (state.errorMessage != null ? l10n.noResultFound : l10n.noDepartmentsAdded),
          description: isNoDeptsError ? l10n.noDepartmentsAdded : (state.errorMessage ?? l10n.noDepartment),
          icon: Icons.account_balance_outlined,
          onRetry: () {
            if (state.errorMessage != null) {
              context.read<FacultyManagementCubit>().fetchDepartments();
            } else {
              _showAddDepartmentDialog(context);
            }
          },
          retryText: state.errorMessage != null ? l10n.tryAgain : l10n.addNewDepartment,
        ),
      );
    }

    return SliverPadding(
      padding: EdgeInsets.all(24.w),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: MediaQuery.of(context).size.width > 1200 ? 5 : (MediaQuery.of(context).size.width > 800 ? 3 : 1),
          crossAxisSpacing: 20.w,
          mainAxisSpacing: 20.h,
          mainAxisExtent: 310.h,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final dept = state.departments[index];
            return DepartmentCard(
              name: dept.name,
              onEdit: () => _showEditDepartmentDialog(context, dept),
              onDelete: () => _showDeleteDeptConfirmation(context, dept),
              isReadOnly: widget.isReadOnly,
            );
          },
          childCount: state.departments.length,
        ),
      ),
    );
  }

  void _showDeleteMemberConfirmation(BuildContext context, DoctorModel doctor) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<FacultyManagementCubit>();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
        title: Text(l10n.delete, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        content: Text(l10n.thisActionCannotBeUndone, style: GoogleFonts.cairo()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(l10n.cancel, style: GoogleFonts.cairo(color: Colors.grey[600], fontWeight: FontWeight.bold))),
          ElevatedButton(
            onPressed: () {
              cubit.deleteDoctor(doctor.id);
              Navigator.pop(dialogContext);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red, 
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              elevation: 0,
            ),
            child: Text(l10n.delete, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
          ),
          12.w.pw,
        ],
      ),
    );
  }

  void _showDeleteDeptConfirmation(BuildContext context, DepartmentModel dept) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<FacultyManagementCubit>();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
        title: Text(l10n.delete, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        content: Text(l10n.thisActionCannotBeUndone, style: GoogleFonts.cairo()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(l10n.cancel, style: GoogleFonts.cairo(color: Colors.grey[600], fontWeight: FontWeight.bold))),
          ElevatedButton(
            onPressed: () {
              cubit.deleteDepartment(dept.id);
              Navigator.pop(dialogContext);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red, 
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              elevation: 0,
            ),
            child: Text(l10n.delete, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
          ),
          12.w.pw,
        ],
      ),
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
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26.r)),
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
                fillColor: Colors.grey[50],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: Colors.grey[200]!)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: const BorderSide(color: AppColors.primaryBlue, width: 2)),
                prefixIcon: const Icon(Icons.person_rounded, color: AppColors.primaryBlue),
              ),
              style: GoogleFonts.cairo(),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(l10n.cancel, style: GoogleFonts.cairo(color: Colors.grey[600], fontWeight: FontWeight.bold))),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                if (doctor == null) {
                  cubit.addDoctor(nameController.text, facultyId);
                } else {
                  cubit.updateDoctor(doctor.id, nameController.text, facultyId);
                }
                Navigator.pop(dialogContext);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              elevation: 0,
            ),
            child: Text(l10n.saveChanges, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
          ),
          12.w.pw,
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
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26.r)),
        title: Text(dept == null ? l10n.addNewDepartment : l10n.editDepartment, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: l10n.departmentName,
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: Colors.grey[200]!)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: const BorderSide(color: AppColors.primaryBlue, width: 2)),
            prefixIcon: const Icon(Icons.business_rounded, color: AppColors.primaryBlue),
          ),
          style: GoogleFonts.cairo(),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(l10n.cancel, style: GoogleFonts.cairo(color: Colors.grey[600], fontWeight: FontWeight.bold))),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                if (dept == null) {
                  cubit.addDepartment(controller.text, facultyId);
                } else {
                  cubit.updateDepartment(dept.id, controller.text, facultyId);
                }
                Navigator.pop(dialogContext);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              elevation: 0,
            ),
            child: Text(l10n.saveChanges, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
          ),
          12.w.pw,
        ],
      ),
    );
  }
}

class MemberCard extends StatefulWidget {
  final String name;
  final String? department;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onTap;
  final bool isReadOnly;

  const MemberCard({
    super.key,
    required this.name,
    this.department,
    required this.onEdit,
    required this.onDelete,
    this.onTap,
    this.isReadOnly = false,
  });

  @override
  State<MemberCard> createState() => _MemberCardState();
}

class _MemberCardState extends State<MemberCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          transform: Matrix4.translationValues(0, _isHovered ? -8 : 0, 0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28.r),
            boxShadow: [
              BoxShadow(
                color: _isHovered ? AppColors.primaryBlue.withOpacity(0.12) : Colors.black.withOpacity(0.04),
                blurRadius: _isHovered ? 25 : 15,
                offset: Offset(0, _isHovered ? 12 : 8),
              ),
            ],
            border: Border.all(color: _isHovered ? AppColors.primaryBlue.withOpacity(0.3) : Colors.white, width: 2),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28.r),
            child: Stack(
              children: [
                Positioned(
                  top: -15,
                  right: -15,
                  child: Icon(
                    Icons.person_rounded,
                    size: 110.sp,
                    color: AppColors.primaryBlue.withOpacity(0.04),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Column(
                    children: [
                      Container(
                        width: 55.w,
                        height: 55.w,
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(18.r),
                        ),
                        child: Icon(Icons.person_rounded, color: AppColors.primaryBlue, size: 28.sp),
                      ),
                      18.h.ph,
                      Text(
                        widget.name, 
                        style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 17.sp, color: const Color(0xFF1E293B), height: 1.2), 
                        textAlign: TextAlign.center, 
                        maxLines: 2, 
                        overflow: TextOverflow.ellipsis
                      ),
                      8.h.ph,
                      if (widget.department != null && widget.department!.isNotEmpty) 
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlue.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: AppColors.primaryBlue.withOpacity(0.1)),
                          ),
                          child: Text(
                            widget.department!, 
                            style: GoogleFonts.cairo(fontSize: 11.sp, color: AppColors.primaryBlue, fontWeight: FontWeight.bold)
                          ),
                        )
                      else
                        Text(l10n.facultyStaff, style: GoogleFonts.cairo(fontSize: 13.sp, color: Colors.grey[400])),
                      if (!widget.isReadOnly) ...[
                        const Spacer(),
                        const Divider(height: 1, color: Color(0xFFF1F5F9)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildActionBtn(Icons.edit_note_rounded, Colors.blue[600]!, widget.onEdit),
                            16.w.pw,
                            _buildActionBtn(Icons.delete_outline_rounded, Colors.red[400]!, widget.onDelete),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionBtn(IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Icon(icon, color: color, size: 22.sp),
      ),
    );
  }
}

class DepartmentCard extends StatefulWidget {
  final String name;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final bool isReadOnly;

  const DepartmentCard({
    super.key,
    required this.name,
    required this.onEdit,
    required this.onDelete,
    this.isReadOnly = false,
  });

  @override
  State<DepartmentCard> createState() => _DepartmentCardState();
}

class _DepartmentCardState extends State<DepartmentCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        transform: Matrix4.translationValues(0, _isHovered ? -8 : 0, 0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28.r),
          boxShadow: [
            BoxShadow(
              color: _isHovered ? AppColors.primaryBlue.withOpacity(0.12) : Colors.black.withOpacity(0.04),
              blurRadius: _isHovered ? 25 : 15,
              offset: Offset(0, _isHovered ? 12 : 8),
            ),
          ],
          border: Border.all(color: _isHovered ? AppColors.primaryBlue.withOpacity(0.3) : Colors.white, width: 2),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28.r),
          child: Stack(
            children: [
              Positioned(
                top: -15,
                right: -15,
                child: Icon(
                  Icons.account_balance_rounded,
                  size: 110.sp,
                  color: AppColors.primaryBlue.withOpacity(0.04),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  children: [
                    Container(
                      width: 55.w,
                      height: 55.w,
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(18.r),
                      ),
                      child: Icon(Icons.account_balance_rounded, color: AppColors.primaryBlue, size: 28.sp),
                    ),
                    20.h.ph,
                    Text(
                      widget.name, 
                      style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 18.sp, color: const Color(0xFF1E293B), height: 1.2), 
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    8.h.ph,
                    Text(l10n.certifiedDepartment, style: GoogleFonts.cairo(fontSize: 13.sp, color: Colors.grey[400])),
                    if (!widget.isReadOnly) ...[
                      const Spacer(),
                      const Divider(height: 1, color: Color(0xFFF1F5F9)),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildActionBtn(Icons.edit_note_rounded, Colors.blue[600]!, widget.onEdit),
                          16.w.pw,
                          _buildActionBtn(Icons.delete_outline_rounded, Colors.red[400]!, widget.onDelete),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionBtn(IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Icon(icon, color: color, size: 22.sp),
      ),
    );
  }
}

// Local extensions removed in favor of core extensions
