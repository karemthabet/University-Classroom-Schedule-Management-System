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

class LevelDetailsBody extends StatelessWidget {
  final int levelId;
  const LevelDetailsBody({super.key, required this.levelId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<FacultyManagementCubit, FacultyManagementState>(
      builder: (context, state) {
        // Find the specific level in the latest state
        final level = state.levels.firstWhere((l) => l.id == levelId, orElse: () => state.levels.first);
        
        return Scaffold(
          backgroundColor: const Color(0xFFF9FAFB),
          appBar: AppBar(
            title: Text('${l10n.levelName}: ${level.name}', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
            backgroundColor: AppColors.primaryBlue,
            foregroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: Padding(
            padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 32.h),
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 900) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildDetailsSection(context, l10n, title: l10n.subjects, icon: Icons.book_outlined, items: level.subjects, type: 'subject')),
                      40.w.pw,
                      Expanded(child: _buildDetailsSection(context, l10n, title: l10n.groups, icon: Icons.groups_outlined, items: level.groups, type: 'group')),
                    ],
                  );
                } else {
                  return Column(
                    children: [
                      _buildDetailsSection(context, l10n, title: l10n.subjects, icon: Icons.book_outlined, items: level.subjects, type: 'subject'),
                      32.h.ph,
                      _buildDetailsSection(context, l10n, title: l10n.groups, icon: Icons.groups_outlined, items: level.groups, type: 'group'),
                    ],
                  );
                }
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailsSection(
    BuildContext context,
    AppLocalizations l10n, {
    required String title,
    required IconData icon,
    required List<dynamic> items,
    required String type,
  }) {
    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(color: Colors.grey[100]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10.w),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Icon(icon, color: AppColors.primaryBlue),
                  ),
                  16.w.pw,
                  Text(
                    title,
                    style: GoogleFonts.cairo(fontSize: 20.sp, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () => type == 'subject' ? _showAddSubjectDialog(context, levelId) : _showAddGroupDialog(context, levelId),
                icon: const Icon(Icons.add, size: 18),
                label: Text(l10n.add, style: const TextStyle(fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                ),
              ),
            ],
          ),
          24.h.ph,
          if (items.isEmpty)
            _buildEmptyState(context, icon, 'لا توجد بيانات بانتظار الإضافة')
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (context, index) => 12.h.ph,
              itemBuilder: (context, index) {
                final item = items[index];
                return Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40.w,
                        height: 40.w,
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: Center(
                          child: Text(
                            '${index + 1}',
                            style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                          ),
                        ),
                      ),
                      16.w.pw,
                      Expanded(
                        child: Text(
                          item.name,
                          style: GoogleFonts.cairo(fontWeight: FontWeight.w600, fontSize: 16.sp),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, color: Colors.blue, size: 20),
                        onPressed: () => type == 'subject' 
                          ? _showEditSubjectDialog(context, levelId, item) 
                          : _showEditGroupDialog(context, levelId, item),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                        onPressed: () => type == 'subject'
                          ? context.read<FacultyManagementCubit>().deleteSubject(levelId, item.id)
                          : context.read<FacultyManagementCubit>().deleteGroup(levelId, item.id),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, IconData icon, String message) {
    return Center(
      child: Column(
        children: [
          32.h.ph,
          Icon(icon, size: 48.sp, color: Colors.grey[300]),
          16.h.ph,
          Text(message, style: GoogleFonts.cairo(color: Colors.grey[400])),
          32.h.ph,
        ],
      ),
    );
  }

  // Dialog methods (copied and adapted from original view)
  void _showAddSubjectDialog(BuildContext context, int levelId) {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('إضافة مادة جديدة', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        content: TextField(controller: controller, decoration: InputDecoration(hintText: l10n.subjectName)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                context.read<FacultyManagementCubit>().addSubject(levelId, controller.text);
                Navigator.pop(context);
              }
            },
            child: Text(l10n.saveChanges),
          ),
        ],
      ),
    );
  }

  void _showEditSubjectDialog(BuildContext context, int levelId, SubjectModel subject) {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: subject.name);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('تعديل المادة', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        content: TextField(controller: controller),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                context.read<FacultyManagementCubit>().updateSubject(levelId, subject.id, controller.text);
                Navigator.pop(context);
              }
            },
            child: Text(l10n.saveChanges),
          ),
        ],
      ),
    );
  }

  void _showAddGroupDialog(BuildContext context, int levelId) {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('إضافة جروب جديد', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        content: TextField(controller: controller, decoration: InputDecoration(hintText: l10n.groupName)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                context.read<FacultyManagementCubit>().addGroup(levelId, controller.text);
                Navigator.pop(context);
              }
            },
            child: Text(l10n.saveChanges),
          ),
        ],
      ),
    );
  }

  void _showEditGroupDialog(BuildContext context, int levelId, GroupModel group) {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: group.name);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('تعديل الجروب', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        content: TextField(controller: controller),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                context.read<FacultyManagementCubit>().updateGroup(levelId, group.id, controller.text);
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
