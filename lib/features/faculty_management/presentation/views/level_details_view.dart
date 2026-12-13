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
import 'package:whatsapp/core/widgets/empty_state_widget.dart';

class LevelDetailsView extends StatelessWidget {
  final LevelModel level;
  final FacultyManagementCubit cubit;
  final bool isReadOnly;

  const LevelDetailsView({
    super.key,
    required this.level,
    required this.cubit,
    this.isReadOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: cubit,
      child: LevelDetailsBody(levelId: level.id, isReadOnly: isReadOnly),
    );
  }
}

class LevelDetailsBody extends StatefulWidget {
  final int levelId;
  final bool isReadOnly;
  const LevelDetailsBody({super.key, required this.levelId, this.isReadOnly = false});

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
              content: Row(
                children: [
                  const Icon(Icons.check_circle_outline, color: Colors.white),
                  12.w.pw,
                  Expanded(child: Text(message, style: GoogleFonts.cairo())),
                ],
              ),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
          );
        }

        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.white),
                  12.w.pw,
                  Expanded(child: Text(state.errorMessage!, style: GoogleFonts.cairo())),
                ],
              ),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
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
      automaticallyImplyLeading: true,
      title: Text(levelName, 
        style: GoogleFonts.cairo(fontSize: 20.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
      actions: [
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.info_outline_rounded, color: Color(0xFF64748B)),
        ),
        12.w.pw,
      ],
    );
  }

  Widget _buildHeaderStats(BuildContext context, AppLocalizations l10n, LevelModel level) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.all(24.w),
      padding: EdgeInsets.all(32.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryBlue, AppColors.primaryBlue.withBlue(160)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            _buildStatItem(Icons.auto_awesome_motion_rounded, level.subjects.length.toString(), l10n.subjects),
            VerticalDivider(color: Colors.white.withOpacity(0.2), indent: 8.h, endIndent: 8.h, width: 48.w),
            _buildStatItem(Icons.grid_view_rounded, level.groups.length.toString(), l10n.groups),
            const Spacer(),
            if (!widget.isReadOnly)
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _selectedTab == 0 
                      ? _showAddSubjectDialog(context, widget.levelId) 
                      : _showAddGroupDialog(context, widget.levelId, level.groups),
                    icon: const Icon(Icons.add_rounded, size: 20),
                    label: Text(_selectedTab == 0 ? l10n.addSubject : l10n.addGroups, 
                      style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primaryBlue,
                      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                      elevation: 0,
                    ),
                  ),
                  8.h.ph,
                  Text(l10n.latestAvailableResources, 
                    style: GoogleFonts.cairo(color: Colors.white.withOpacity(0.7), fontSize: 11.sp)),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String count, String label) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15), 
            borderRadius: BorderRadius.circular(14.r)
          ),
          child: Icon(icon, color: Colors.white, size: 24.sp),
        ),
        16.w.pw,
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(count, style: GoogleFonts.poppins(fontSize: 24.sp, fontWeight: FontWeight.bold, color: Colors.white, height: 1.1)),
            Text(label, style: GoogleFonts.cairo(fontSize: 13.sp, color: Colors.white.withOpacity(0.8), height: 1.1)),
          ],
        ),
      ],
    );
  }

  Widget _buildCustomTabPicker(AppLocalizations l10n) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 24.w),
      padding: EdgeInsets.all(6.w),
      decoration: BoxDecoration(
        color: Colors.grey[200], 
        borderRadius: BorderRadius.circular(16.r)
      ),
      child: Row(
        children: [
          Expanded(child: _buildTabItem(0, l10n.subjects, Icons.book_rounded)),
          Expanded(child: _buildTabItem(1, l10n.groups, Icons.groups_rounded)),
        ],
      ),
    );
  }

  Widget _buildTabItem(int index, String label, IconData icon) {
    final isSelected = _selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: isSelected ? [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))
          ] : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, 
              color: isSelected ? AppColors.primaryBlue : Colors.grey[500], 
              size: 20.sp),
            10.w.pw,
            Text(
              label,
              style: GoogleFonts.cairo(
                fontSize: 15.sp,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? AppColors.primaryBlue : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubjectsContent(BuildContext context, AppLocalizations l10n, List<SubjectModel> subjects) {
    if (subjects.isEmpty) {
      return EmptyStateWidget(
        title: l10n.noSubjectsAddedYet,
        icon: Icons.menu_book_rounded,
        onRetry: () => _showAddSubjectDialog(context, widget.levelId),
        retryText: l10n.addSubject,
      );
    }
    
    return ListView.builder(
      padding: EdgeInsets.all(24.w),
      itemCount: subjects.length,
      itemBuilder: (context, index) {
        final subject = subjects[index];
        return Container(
          margin: EdgeInsets.only(bottom: 12.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              children: [
                Container(
                  width: 45.w,
                  height: 45.w,
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: AppColors.primaryBlue, fontSize: 16.sp),
                    ),
                  ),
                ),
                20.w.pw,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(subject.name, 
                        style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16.sp, color: const Color(0xFF1E293B))),
                      Text(l10n.certifiedSubject, 
                        style: GoogleFonts.cairo(fontSize: 11.sp, color: const Color(0xFF64748B))),
                    ],
                  ),
                ),
                if (!widget.isReadOnly)
                  _buildQuickActions(
                    onEdit: () => _showEditSubjectDialog(context, widget.levelId, subject),
                    onDelete: () => _showDeleteSubjectConfirmation(context, subject),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGroupsContent(BuildContext context, AppLocalizations l10n, List<GroupModel> groups) {
    if (groups.isEmpty) {
      return EmptyStateWidget(
        title: l10n.noGroupsFound,
        icon: Icons.groups_outlined,
        onRetry: () => _showAddGroupDialog(context, widget.levelId, groups),
        retryText: l10n.addGroups,
      );
    }

    return GridView.builder(
      padding: EdgeInsets.all(24.w),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: MediaQuery.of(context).size.width > 1200 ? 6 : (MediaQuery.of(context).size.width > 800 ? 4 : 2),
        crossAxisSpacing: 16.w,
        mainAxisSpacing: 16.h,
        mainAxisExtent: 160.h,
      ),
      itemCount: groups.length,
      itemBuilder: (context, index) {
        final group = groups[index];
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20.r),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: Stack(
            children: [
              if (!widget.isReadOnly)
                Positioned(
                  top: 5,
                  right: 5,
                  child: Row(
                    children: [
                      _buildSmallActionBtn(Icons.edit_outlined, Colors.blue[600]!, () => _showEditGroupDialog(context, widget.levelId, group)),
                      _buildSmallActionBtn(Icons.delete_outline_rounded, Colors.red[400]!, () => _showDeleteGroupConfirmation(context, group)),
                    ],
                  ),
                ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 50.w,
                      height: 50.w,
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue.withOpacity(0.08),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(6.w),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _getGroupBadgeText(group.name),
                              style: GoogleFonts.poppins(fontSize: 22.sp, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                            ),
                          ),
                        ),
                      ),
                    ),
                    12.h.ph,
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8.w),
                      child: Text(
                        _getGroupDisplayName(l10n, group.name),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 14.sp, color: const Color(0xFF1E293B)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSmallActionBtn(IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        padding: EdgeInsets.all(6.w),
        child: Icon(icon, color: color, size: 16.sp),
      ),
    );
  }

  Widget _buildQuickActions({required VoidCallback onEdit, required VoidCallback onDelete}) {
    return Row(
      children: [
        _buildSmallActionBtn(Icons.edit_outlined, Colors.blue[600]!, onEdit),
        8.w.pw,
        _buildSmallActionBtn(Icons.delete_outline_rounded, Colors.red[400]!, onDelete),
      ],
    );
  }

  void _showDeleteSubjectConfirmation(BuildContext context, SubjectModel subject) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<FacultyManagementCubit>();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Text(l10n.delete, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        content: Text(l10n.thisActionCannotBeUndone, style: GoogleFonts.cairo()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(l10n.cancel, style: GoogleFonts.cairo())),
          ElevatedButton(
            onPressed: () {
              cubit.deleteSubject(widget.levelId, subject.id);
              Navigator.pop(dialogContext);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: Text(l10n.delete, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showDeleteGroupConfirmation(BuildContext context, GroupModel group) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<FacultyManagementCubit>();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Text(l10n.delete, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        content: Text(l10n.thisActionCannotBeUndone, style: GoogleFonts.cairo()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(l10n.cancel, style: GoogleFonts.cairo())),
          ElevatedButton(
            onPressed: () {
              cubit.deleteGroup(widget.levelId, group.id);
              Navigator.pop(dialogContext);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: Text(l10n.delete, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
          ),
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
        autofocus: true,
        decoration: InputDecoration(
          hintText: l10n.subjectName,
          hintStyle: GoogleFonts.cairo(color: Colors.grey[400]),
          filled: true,
          fillColor: Colors.grey[100],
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
        autofocus: true,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.grey[100],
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

  String _getGroupBadgeText(String name) {
    final trimmed = name.trim();
    final match = RegExp(r'\d+').firstMatch(trimmed);
    if (match != null) return match.group(0)!;
    return trimmed;
  }

  String _getGroupDisplayName(AppLocalizations l10n, String name) {
    final trimmed = name.trim();
    if (trimmed.length > 2) return trimmed;
    return '${l10n.group} $trimmed';
  }

  void _showAddGroupDialog(BuildContext context, int levelId, List<GroupModel> existingGroups) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<FacultyManagementCubit>();
    const int maxSections = 30;
    final List<int> availableSections = List.generate(maxSections, (index) => index + 1);
    final existingNames = existingGroups.map((g) => g.name.trim().toLowerCase()).toSet();

    bool isSectionExisting(int number) {
      final candidates = [
        '${l10n.section} $number',
        'سكشن $number',
        'section $number',
        '$number',
      ];
      return candidates.any((c) => existingNames.contains(c.toLowerCase()));
    }

    final List<int> selectedSections = [];

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) {
          void selectRange(int count) {
            setState(() {
              selectedSections
                ..clear()
                ..addAll(
                  availableSections.where((n) => n <= count && !isSectionExisting(n)),
                );
            });
          }

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
            title: Text(l10n.addGroups, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
            content: SizedBox(
              width: 480.w,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.canSelectMultipleLetters,
                    style: GoogleFonts.cairo(color: Colors.grey[600], fontSize: 13.sp),
                  ),
                  12.h.ph,
                  Wrap(
                    spacing: 8.w,
                    runSpacing: 8.h,
                    children: [
                      for (final count in [10, 20, 30])
                        ActionChip(
                          label: Text(
                            '1 - $count',
                            style: GoogleFonts.poppins(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                          backgroundColor: AppColors.primaryBlue.withOpacity(0.08),
                          side: BorderSide(color: AppColors.primaryBlue.withOpacity(0.25)),
                          onPressed: () => selectRange(count),
                        ),
                      if (selectedSections.isNotEmpty)
                        ActionChip(
                          label: Text(
                            l10n.cancel,
                            style: GoogleFonts.cairo(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.red[600],
                            ),
                          ),
                          backgroundColor: Colors.red.withOpacity(0.06),
                          side: BorderSide(color: Colors.red.withOpacity(0.2)),
                          onPressed: () => setState(() => selectedSections.clear()),
                        ),
                    ],
                  ),
                  16.h.ph,
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: 320.h),
                    child: SingleChildScrollView(
                      child: Wrap(
                        spacing: 10.w,
                        runSpacing: 10.h,
                        children: availableSections.map((sectionNum) {
                          final isExisting = isSectionExisting(sectionNum);
                          final isSelected = selectedSections.contains(sectionNum);
                          final sectionLabel = '${l10n.section} $sectionNum';

                          return InkWell(
                            onTap: isExisting ? null : () {
                              setState(() {
                                if (isSelected) {
                                  selectedSections.remove(sectionNum);
                                } else {
                                  selectedSections.add(sectionNum);
                                }
                              });
                            },
                            borderRadius: BorderRadius.circular(12.r),
                            child: Container(
                              width: 106.w,
                              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primaryBlue
                                    : (isExisting ? Colors.grey[100] : Colors.white),
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primaryBlue
                                      : (isExisting ? Colors.grey[200]! : Colors.grey[300]!),
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: AppColors.primaryBlue.withOpacity(0.25),
                                          blurRadius: 8,
                                          offset: const Offset(0, 4),
                                        ),
                                      ]
                                    : [],
                              ),
                              child: Center(
                                child: Text(
                                  sectionLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.cairo(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13.sp,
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
                    ),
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
                onPressed: selectedSections.isEmpty ? null : () {
                  final sorted = List<int>.from(selectedSections)..sort();
                  final names = sorted.map((n) => '${l10n.section} $n').toList();
                  cubit.addGroups(levelId, names);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                  padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                ),
                child: Text(
                  selectedSections.length > 1 ? '${l10n.add} (${selectedSections.length})' : l10n.add,
                  style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ],
          );
        },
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
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel, style: GoogleFonts.cairo(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: onConfirm,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
            child: Text(l10n.saveChanges, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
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
        autofocus: true,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.grey[100],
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
