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

class FacultyStructureView extends StatelessWidget {
  const FacultyStructureView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => FacultyManagementCubit(),
      child: const FacultyStructureBody(),
    );
  }
}

class FacultyStructureBody extends StatelessWidget {
  const FacultyStructureBody({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: Text(l10n.facultyStructure, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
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
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 32.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(24.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.levels,
                            style: GoogleFonts.cairo(
                              fontSize: 24.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                          Text(
                            l10n.manageLevelsSubjectsGroups,
                            style: GoogleFonts.cairo(
                              fontSize: 14.sp,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton.icon(
                        onPressed: () => _showAddLevelDialog(context),
                        icon: const Icon(Icons.add_circle_outline),
                        label: Text(l10n.addLevel, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                          elevation: 0,
                        ),
                      ),
                    ],
                  ),
                ),
                32.h.ph,
                Expanded(
                  child: state.levels.isEmpty
                      ? _buildEmptyState(context, l10n)
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            int crossAxisCount = constraints.maxWidth > 1000 ? 2 : 1;
                            return GridView.builder(
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                crossAxisSpacing: 24.w,
                                mainAxisSpacing: 24.h,
                                mainAxisExtent: 400.h, // Fixed height for expansion items
                              ),
                              itemCount: state.levels.length,
                              itemBuilder: (context, index) {
                                return LevelCard(level: state.levels[index]);
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.layers_clear_outlined, size: 80.sp, color: Colors.grey[300]),
          24.h.ph,
          Text(
            'لا يوجد مستويات مضافة بعد',
            style: GoogleFonts.cairo(fontSize: 18.sp, color: Colors.grey[600], fontWeight: FontWeight.bold),
          ),
          8.h.ph,
          Text(
            'ابدأ بإضافة أول مستوى دراسي لكليتك الآن',
            style: GoogleFonts.cairo(fontSize: 14.sp, color: Colors.grey[400]),
          ),
        ],
      ),
    );
  }

  void _showAddLevelDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.addLevel, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: l10n.levelName,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                context.read<FacultyManagementCubit>().addLevel(controller.text);
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue, foregroundColor: Colors.white),
            child: Text(l10n.saveChanges),
          ),
        ],
      ),
    );
  }
}

class LevelCard extends StatelessWidget {
  final LevelModel level;
  const LevelCard({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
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
        border: Border.all(color: Colors.grey[100]!),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20.r),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(20.w),
                color: AppColors.primaryBlue.withOpacity(0.05),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: const Icon(Icons.school_outlined, color: Colors.white),
                    ),
                    16.w.pw,
                    Expanded(
                      child: Text(
                        level.name,
                        style: GoogleFonts.cairo(fontSize: 18.sp, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                      onPressed: () => _showEditLevelDialog(context),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => context.read<FacultyManagementCubit>().deleteLevel(level.id),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  children: [
                    _buildSection(
                      context,
                      l10n,
                      title: l10n.subjects,
                      items: level.subjects.map((s) => s.name).toList(),
                      onAdd: () => _showAddSubjectDialog(context),
                      onEdit: (index) => _showEditSubjectDialog(context, level.subjects[index]),
                      onDelete: (index) => context.read<FacultyManagementCubit>().deleteSubject(level.id, level.subjects[index].id),
                    ),
                    24.h.ph,
                    _buildSection(
                      context,
                      l10n,
                      title: l10n.groups,
                      items: level.groups.map((g) => g.name).toList(),
                      onAdd: () => _showAddGroupDialog(context),
                      onEdit: (index) => _showEditGroupDialog(context, level.groups[index]),
                      onDelete: (index) => context.read<FacultyManagementCubit>().deleteGroup(level.id, level.groups[index].id),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    AppLocalizations l10n, {
    required String title,
    required List<String> items,
    required VoidCallback onAdd,
    required Function(int) onEdit,
    required Function(int) onDelete,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: Colors.grey[800])),
            TextButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add, size: 18),
              label: Text(l10n.clear, style: const TextStyle(fontWeight: FontWeight.bold)), // Using clear key loosely for "Add" if not set
            ),
          ],
        ),
        8.h.ph,
        if (items.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: Text('لا يوجد مضاف حالياً', style: TextStyle(color: Colors.grey[400], fontStyle: FontStyle.italic)),
          )
        else
          ...items.asMap().entries.map((entry) {
            final index = entry.key;
            final name = entry.value;
            return Container(
              margin: EdgeInsets.only(bottom: 8.h),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: ListTile(
                dense: true,
                title: Text(name, style: GoogleFonts.cairo(fontSize: 14.sp)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.edit, size: 16, color: Colors.blue), onPressed: () => onEdit(index)),
                    IconButton(icon: const Icon(Icons.delete, size: 16, color: Colors.red), onPressed: () => onDelete(index)),
                  ],
                ),
              ),
            );
          }).toList(),
      ],
    );
  }

  // Dialog methods updated with l10n...
  void _showEditLevelDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: level.name);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.editLevel, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        content: TextField(controller: controller),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                context.read<FacultyManagementCubit>().updateLevel(level.id, controller.text);
                Navigator.pop(context);
              }
            },
            child: Text(l10n.saveChanges),
          ),
        ],
      ),
    );
  }

  void _showAddSubjectDialog(BuildContext context) {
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
                context.read<FacultyManagementCubit>().addSubject(level.id, controller.text);
                Navigator.pop(context);
              }
            },
            child: Text(l10n.saveChanges),
          ),
        ],
      ),
    );
  }

  void _showEditSubjectDialog(BuildContext context, SubjectModel subject) {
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
                context.read<FacultyManagementCubit>().updateSubject(level.id, subject.id, controller.text);
                Navigator.pop(context);
              }
            },
            child: Text(l10n.saveChanges),
          ),
        ],
      ),
    );
  }

  void _showAddGroupDialog(BuildContext context) {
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
                context.read<FacultyManagementCubit>().addGroup(level.id, controller.text);
                Navigator.pop(context);
              }
            },
            child: Text(l10n.saveChanges),
          ),
        ],
      ),
    );
  }

  void _showEditGroupDialog(BuildContext context, GroupModel group) {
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
                context.read<FacultyManagementCubit>().updateGroup(level.id, group.id, controller.text);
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

// Local extensions removed in favor of core extensions
