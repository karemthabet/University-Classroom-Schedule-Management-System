import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/features/faculty_management/data/models/faculty_structure_models.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_cubit.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_state.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class LevelDetailsView extends StatelessWidget {
  final LevelModel level;
  final FacultyManagementCubit cubit;

  const LevelDetailsView({
    super.key,
    required this.level,
    required this.cubit,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: cubit,
      child: LevelDetailsBody(levelId: level.id),
    );
  }
}

class LevelDetailsBody extends StatefulWidget {
  final int levelId;
  const LevelDetailsBody({super.key, required this.levelId});

  @override
  State<LevelDetailsBody> createState() => _LevelDetailsBodyState();
}

class _LevelDetailsBodyState extends State<LevelDetailsBody> {
  int _selectedTab = 0; // 0 for Subjects, 1 for Groups

  @override
  void initState() {
    super.initState();
    context.read<FacultyManagementCubit>().fetchCourses(widget.levelId);
    context.read<FacultyManagementCubit>().fetchGroups(widget.levelId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<FacultyManagementCubit, FacultyManagementState>(
      listener: (context, state) {
        if (state.successMessage != null) {
          final l10n = AppLocalizations.of(context)!;
          String message = state.successMessage!;
          if (message == 'subjectAddedSuccessfully') {
            message = l10n.subjectAddedSuccessfully;
          } else if (message == 'subjectUpdatedSuccessfully') {
            message = l10n.subjectUpdatedSuccessfully;
          } else if (message == 'subjectDeletedSuccessfully') {
            message = l10n.subjectDeletedSuccessfully;
          } else if (message == 'groupsAddedSuccessfully') {
            message = l10n.groupsAddedSuccessfully;
          } else if (message == 'groupUpdatedSuccessfully') {
            message = l10n.groupUpdatedSuccessfully;
          } else if (message == 'groupDeletedSuccessfully') {
            message = l10n.groupDeletedSuccessfully;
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
        final level = state.levels.firstWhere(
          (l) => l.id == widget.levelId,
          orElse: () => state.levels.isNotEmpty ? state.levels.first : LevelModel(id: 0, name: ''),
        );
        
        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: _buildAppBar(context, l10n, level.name),
          body: Column(
            children: [
              _buildHeaderStats(context, l10n, level),
              _buildCustomTabPicker(l10n),
              Expanded(
                child: state.isLoading 
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
                  : AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _selectedTab == 0 
                        ? _buildSubjectsContent(context, l10n, level.subjects)
                        : _buildGroupsContent(context, l10n, level.groups),
                    ),
              ),
            ],
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, AppLocalizations l10n, String levelName) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      automaticallyImplyLeading: false,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.levelName, style: GoogleFonts.cairo(fontSize: 12.sp, color: const Color(0xFF64748B))),
          Text(levelName, style: GoogleFonts.cairo(fontSize: 20.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
        ],
      ),
      actions: [
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.settings_suggest_outlined, color: Color(0xFF64748B)),
        ),
        20.w.pw,
      ],
    );
  }

  Widget _buildHeaderStats(BuildContext context, AppLocalizations l10n, LevelModel level) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
      padding: EdgeInsets.all(40.w),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2C6D9E), Color(0xFF1B4D73)], // Professional Steel Blue Gradient
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(60.r),
          topRight: Radius.circular(20.r),
          bottomLeft: Radius.circular(20.r),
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
      child: Stack(
        children: [
          // Decorative background elements
          Positioned(
            right: -30.w,
            top: -30.h,
            child: Icon(Icons.blur_on_rounded, size: 150.sp, color: Colors.white.withOpacity(0.08)),
          ),
          Row(
            children: [
              _buildStatItem(Icons.auto_awesome_motion_rounded, level.subjects.length.toString(), l10n.subjects),
              Container(width: 1, height: 50, color: Colors.white24, margin: EdgeInsets.symmetric(horizontal: 40.w)),
              _buildStatItem(Icons.grid_view_rounded, level.groups.length.toString(), l10n.groups),
              const Spacer(),
              _buildModernAddButton(context, level),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModernAddButton(BuildContext context, LevelModel level) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: () => _selectedTab == 0 
          ? _showAddSubjectDialog(context, widget.levelId) 
          : _showAddGroupDialog(context, widget.levelId, level.groups),
        icon: const Icon(Icons.add_rounded, size: 22, color: Color(0xFF2C6D9E)),
        label: Text(_selectedTab == 0 ? l10n.addSubject : l10n.addGroups, 
          style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16.sp, color: const Color(0xFF2C6D9E))),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF2C6D9E),
          padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 20.h),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
          elevation: 0,
        ),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String count, String label) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70, size: 24.sp),
        16.w.pw,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(count, style: GoogleFonts.poppins(fontSize: 24.sp, fontWeight: FontWeight.bold, color: Colors.white)),
            Text(label, style: GoogleFonts.cairo(fontSize: 14.sp, color: Colors.white70)),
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
            Expanded(child: _buildTabItem(0, l10n.subjects, Icons.book_outlined, Icons.book_rounded)),
            Expanded(child: _buildTabItem(1, l10n.groups, Icons.groups_outlined, Icons.groups_rounded)),
          ],
        ),
      ),
    );
  }

  Widget _buildTabItem(int index, String label, IconData icon, IconData activeIcon) {
    final isSelected = _selectedTab == index;
    return InkWell(
      onTap: () => setState(() => _selectedTab = index),
      borderRadius: BorderRadius.circular(12.r),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryBlue.withOpacity(0.05) : Colors.transparent,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(isSelected ? activeIcon : icon, color: isSelected ? AppColors.primaryBlue : Colors.grey[400], size: 20.sp),
            12.w.pw,
            Text(
              label,
              style: GoogleFonts.cairo(
                fontSize: 16.sp,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? AppColors.primaryBlue : Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubjectsContent(BuildContext context, AppLocalizations l10n, List<SubjectModel> subjects) {
    if (subjects.isEmpty) return _buildEmptyState(Icons.menu_book_rounded, l10n.noSubjectsAddedYet);
    
    return ListView.builder(
      padding: EdgeInsets.all(24.w),
      itemCount: subjects.length,
      itemBuilder: (context, index) {
        final subject = subjects[index];
        return Container(
          margin: EdgeInsets.only(bottom: 16.h),
          child: HoverContainer(
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
              ],
            ),
            child: Row(
              children: [
                _buildIndexBadge(index + 1),
                20.w.pw,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(subject.name, 
                        style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 18.sp, color: const Color(0xFF1E293B))),
                      Text(l10n.certifiedSubject, 
                        style: GoogleFonts.cairo(fontSize: 12.sp, color: const Color(0xFF64748B))),
                    ],
                  ),
                ),
                _buildQuickActions(
                  onEdit: () => _showEditSubjectDialog(context, widget.levelId, subject),
                  onDelete: () => context.read<FacultyManagementCubit>().deleteSubject(widget.levelId, subject.id),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGroupsContent(BuildContext context, AppLocalizations l10n, List<GroupModel> groups) {
    if (groups.isEmpty) return _buildEmptyState(Icons.groups_outlined, l10n.noReservationsYet); // Reusing existing or I can add a specific one

    return GridView.builder(
      padding: EdgeInsets.all(24.w),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: MediaQuery.of(context).size.width > 1200 ? 5 : (MediaQuery.of(context).size.width > 800 ? 3 : 2),
        crossAxisSpacing: 20.w,
        mainAxisSpacing: 20.h,
        childAspectRatio: 1,
      ),
      itemCount: groups.length,
      itemBuilder: (context, index) {
        final group = groups[index];
        return HoverContainer(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(color: const Color(0xFFF1F5F9)),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                top: 8.h,
                left: 8.w,
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit_note_rounded, color: Colors.blue[300], size: 18),
                      onPressed: () => _showEditGroupDialog(context, widget.levelId, group),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: Color(0xFFCBD5E1), size: 18),
                      onPressed: () => context.read<FacultyManagementCubit>().deleteGroup(widget.levelId, group.id),
                    ),
                  ],
                ),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 70.w,
                      height: 70.w,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFB923C), Color(0xFFEA580C)], // Modern Orange
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: const Color(0xFFEA580C).withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6)),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          group.name,
                          style: GoogleFonts.poppins(fontSize: 32.sp, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                    ),
                    16.h.ph,
                    Text('${l10n.group} ${group.name}', 
                      style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16.sp, color: const Color(0xFF1E293B))),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildIndexBadge(int index) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
      decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(10.r)),
      child: Text(
        index < 10 ? '0$index' : '$index',
        style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: const Color(0xFF334155), fontSize: 16.sp),
      ),
    );
  }

  Widget _buildQuickActions({required VoidCallback onEdit, required VoidCallback onDelete}) {
    return Row(
      children: [
        IconButton(
          icon: Icon(Icons.edit_note_rounded, color: Colors.blue[300]),
          onPressed: onEdit,
        ),
        IconButton(
          icon: Icon(Icons.delete_sweep_rounded, color: Colors.red[300]),
          onPressed: onDelete,
        ),
      ],
    );
  }

  Widget _buildEmptyState(IconData icon, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80.sp, color: Colors.grey[200]),
          24.h.ph,
          Text(message, style: GoogleFonts.cairo(fontSize: 16.sp, color: Colors.grey[400])),
        ],
      ),
    );
  }

  void _showAddSubjectDialog(BuildContext context, int levelId) {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    _showStyledDialog(
      context,
      title: l10n.addNewSubject,
      content: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: l10n.subjectName,
          hintStyle: GoogleFonts.cairo(color: Colors.grey[400]),
          filled: true,
          fillColor: Colors.grey[50],
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: BorderSide.none),
          prefixIcon: const Icon(Icons.book_rounded, color: AppColors.primaryBlue),
        ),
        style: GoogleFonts.cairo(),
      ),
      onConfirm: () {
        if (controller.text.trim().isNotEmpty) {
          context.read<FacultyManagementCubit>().addSubject(levelId, controller.text.trim());
          Navigator.pop(context);
        }
      },
    );
  }

  void _showEditSubjectDialog(BuildContext context, int levelId, SubjectModel subject) {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: subject.name);
    _showStyledDialog(
      context,
      title: l10n.editSubject,
      content: TextField(
        controller: controller,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.grey[50],
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: BorderSide.none),
        ),
        style: GoogleFonts.cairo(),
      ),
      onConfirm: () {
        if (controller.text.trim().isNotEmpty) {
          context.read<FacultyManagementCubit>().updateSubject(levelId, subject.id, controller.text.trim());
          Navigator.pop(context);
        }
      },
    );
  }

  void _showAddGroupDialog(BuildContext context, int levelId, List<GroupModel> existingGroups) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<FacultyManagementCubit>();
    final List<String> availableLetters = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L'];
    final existingNames = existingGroups.map((g) => g.name).toList();
    
    final List<String> selectedLetters = [];

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
          title: Text(l10n.selectGroup, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
          content: SizedBox(
            width: 400.w,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.canSelectMultipleLetters,
                  style: GoogleFonts.cairo(color: Colors.grey[600], fontSize: 14.sp),
                ),
                24.h.ph,
                Wrap(
                  spacing: 12.w,
                  runSpacing: 12.h,
                  children: availableLetters.map((letter) {
                    final isExisting = existingNames.contains(letter);
                    final isSelected = selectedLetters.contains(letter);
                    
                    return InkWell(
                      onTap: isExisting ? null : () {
                        setState(() {
                          if (isSelected) {
                            selectedLetters.remove(letter);
                          } else {
                            selectedLetters.add(letter);
                          }
                        });
                      },
                      borderRadius: BorderRadius.circular(12.r),
                      child: Container(
                        width: 50.w,
                        height: 50.w,
                        decoration: BoxDecoration(
                          color: isSelected 
                            ? const Color(0xFF0EA5E9) 
                            : (isExisting ? Colors.grey[100] : Colors.white),
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: isSelected 
                              ? const Color(0xFF0EA5E9) 
                              : (isExisting ? Colors.grey[200]! : Colors.grey[300]!),
                          ),
                          boxShadow: isSelected ? [BoxShadow(color: const Color(0xFF0EA5E9).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))] : [],
                        ),
                        child: Center(
                          child: Text(
                            letter,
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 18.sp,
                              color: isSelected 
                                ? Colors.white 
                                : (isExisting ? Colors.grey[400] : Colors.black87),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel, style: GoogleFonts.cairo(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: selectedLetters.isEmpty ? null : () {
                cubit.addGroups(levelId, selectedLetters);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              ),
              child: Text(
                selectedLetters.length > 1 ? '${l10n.add} (${selectedLetters.length})' : l10n.add,
                style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showStyledDialog(BuildContext context, {required String title, required Widget content, required VoidCallback onConfirm}) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
        title: Text(title, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        content: content,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel, style: GoogleFonts.cairo(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: onConfirm,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
            child: Text(l10n.saveChanges, style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showEditGroupDialog(BuildContext context, int levelId, GroupModel group) {
    final controller = TextEditingController(text: group.name);
    _showStyledDialog(
      context,
      title: 'تعديل المجموعة',
      content: TextField(
        controller: controller,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.grey[50],
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: BorderSide.none),
        ),
        style: GoogleFonts.cairo(),
      ),
      onConfirm: () {
        if (controller.text.trim().isNotEmpty) {
          context.read<FacultyManagementCubit>().updateGroup(levelId, group.id, controller.text.trim());
          Navigator.pop(context);
        }
      },
    );
  }
}

class HoverContainer extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final BoxDecoration? decoration;
  const HoverContainer({super.key, required this.child, this.padding, this.decoration});

  @override
  State<HoverContainer> createState() => _HoverContainerState();
}

class _HoverContainerState extends State<HoverContainer> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: widget.padding,
        decoration: widget.decoration?.copyWith(
          boxShadow: _isHovered ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))] : [],
          border: _isHovered ? Border.all(color: AppColors.primaryBlue.withOpacity(0.3)) : widget.decoration?.border,
        ),
        child: widget.child,
      ),
    );
  }

}
