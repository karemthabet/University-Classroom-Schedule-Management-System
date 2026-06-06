import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/routers/routes_name.dart';
import 'package:whatsapp/features/faculty_management/data/models/faculty_structure_models.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_cubit.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_state.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/l10n/app_localizations.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/utils/constants/app_constants.dart';
import 'package:whatsapp/core/widgets/empty_state_widget.dart';

class FacultyStructureView extends StatelessWidget {
  final int? facultyId;
  final bool isReadOnly;
  final bool hideHeader;

  const FacultyStructureView({
    super.key,
    this.facultyId,
    this.isReadOnly = false,
    this.hideHeader = false,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final cubit = getIt<FacultyManagementCubit>();
        if (facultyId != null) {
          cubit.fetchLevelsByFacultyId(facultyId!);
        } else {
          cubit.fetchLevels();
        }
        return cubit;
      },
      child: FacultyStructureBody(
        facultyId: facultyId,
        isReadOnly: isReadOnly,
        hideHeader: hideHeader,
      ),
    );
  }
}

class FacultyStructureBody extends StatelessWidget {
  final int? facultyId;
  final bool isReadOnly;
  final bool hideHeader;

  const FacultyStructureBody({
    super.key,
    this.facultyId,
    this.isReadOnly = false,
    this.hideHeader = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: hideHeader ? null : AppBar(
        title: Text(l10n.facultyStructure, 
          style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 22.sp, color: Colors.white)),
        backgroundColor: AppColors.primaryBlue,
        elevation: 0,
        centerTitle: false,
        automaticallyImplyLeading: true,
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.help_outline_rounded, color: Colors.white70),
          ),
          12.w.pw,
        ],
      ),
      body: BlocConsumer<FacultyManagementCubit, FacultyManagementState>(
        listener: (context, state) {
          if (state.successMessage != null) {
            String message = state.successMessage!;
            final l10n = AppLocalizations.of(context)!;
            
            if (message == 'levelAddedSuccessfully') {
              message = l10n.levelAddedSuccessfully;
            } else if (message == 'levelUpdatedSuccessfully') {
              message = l10n.levelUpdatedSuccessfully;
            } else if (message == 'levelDeletedSuccessfully') {
              message = l10n.levelDeletedSuccessfully;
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
                elevation: 10,
                margin: EdgeInsets.all(16.w),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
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
                elevation: 10,
                margin: EdgeInsets.all(16.w),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
              ),
            );
          }
        },
        builder: (context, state) {
          return Column(
            children: [
              _buildModernHeader(context, l10n),
              Expanded(
                child: state.isLoading
                    ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
                    : state.levels.isEmpty
                        ? _buildEmptyState(context, l10n, state.errorMessage)
                        : _buildLevelsGrid(context, state.levels),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildModernHeader(BuildContext context, AppLocalizations l10n) {
    if (hideHeader) return const SizedBox.shrink();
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
        child: Row(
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
              child: Icon(Icons.account_tree_rounded, color: AppColors.primaryBlue, size: 30.sp),
            ),
            20.w.pw,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.levels,
                    style: GoogleFonts.cairo(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    l10n.manageLevelsSubjectsGroups,
                    style: GoogleFonts.cairo(
                      fontSize: 13.sp,
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            if (!isReadOnly)
              ElevatedButton.icon(
                onPressed: () => _showAddLevelDialog(context),
                icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
                label: Text(l10n.addLevel, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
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
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, AppLocalizations l10n, String? errorMessage) {
    return EmptyStateWidget(
      title: errorMessage != null ? l10n.noResultFound : l10n.noLevelsAddedYet,
      description: errorMessage ?? l10n.startByAddingFirstLevel,
      icon: Icons.layers_clear_outlined,
      onRetry: () {
        if (errorMessage != null) {
          context.read<FacultyManagementCubit>().fetchLevels();
        } else {
          _showAddLevelDialog(context);
        }
      },
      retryText: errorMessage != null ? l10n.tryAgain : l10n.addLevel,
    );
  }

  Widget _buildLevelsGrid(BuildContext context, List<LevelModel> levels) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final int crossAxisCount = constraints.maxWidth > 1200 ? 5 : (constraints.maxWidth > 800 ? 3 : 1);
        return GridView.builder(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 20.w,
            mainAxisSpacing: 20.h,
            mainAxisExtent: 320.h,
          ),
          itemCount: levels.length,
          itemBuilder: (context, index) {
            return LevelCard(level: levels[index], isReadOnly: isReadOnly);
          },
        );
      },
    );
  }

  void _showAddLevelDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<FacultyManagementCubit>();
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
        title: Row(
          children: [
            Icon(Icons.add_box_rounded, color: AppColors.primaryBlue, size: 28.sp),
            12.w.pw,
            Text(l10n.addLevel, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.fillInTheDetailsBelow, style: GoogleFonts.cairo(color: Colors.grey[600], fontSize: 14.sp)),
            16.h.ph,
            TextField(
              controller: controller,
              autofocus: true,
              decoration: InputDecoration(
                hintText: l10n.levelName,
                filled: true,
                fillColor: Colors.grey[50],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.r),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.r),
                  borderSide: BorderSide(color: Colors.grey[200]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.r),
                  borderSide: const BorderSide(color: AppColors.primaryBlue, width: 2),
                ),
                prefixIcon: const Icon(Icons.layers_rounded, color: AppColors.primaryBlue),
              ),
              style: GoogleFonts.cairo(),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext), 
            child: Text(l10n.cancel, style: GoogleFonts.cairo(color: Colors.grey[600], fontWeight: FontWeight.bold))),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                final facultyId = GetStoragePrefs.read<int>(AppConstants.facultyId) ?? 0;
                cubit.addLevel(controller.text.trim(), facultyId);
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
            child: Text(l10n.create, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
          ),
          12.w.pw,
        ],
      ),
    );
  }
}

class LevelCard extends StatefulWidget {
  final LevelModel level;
  final bool isReadOnly;
  const LevelCard({super.key, required this.level, this.isReadOnly = false});

  @override
  State<LevelCard> createState() => _LevelCardState();
}

class _LevelCardState extends State<LevelCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: () {
          Navigator.pushNamed(
            context,
            Routes.levelDetails,
            arguments: {
              'level': widget.level,
              'cubit': context.read<FacultyManagementCubit>(),
              'isReadOnly': widget.isReadOnly,
            },
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          transform: Matrix4.translationValues(0, _isHovered ? -8 : 0, 0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28.r),
            boxShadow: [
              BoxShadow(
                color: _isHovered ? AppColors.primaryBlue.withOpacity(0.15) : Colors.black.withOpacity(0.04),
                blurRadius: _isHovered ? 25 : 15,
                offset: Offset(0, _isHovered ? 12 : 8),
              ),
            ],
            border: Border.all(
              color: _isHovered ? AppColors.primaryBlue.withOpacity(0.3) : Colors.white,
              width: 2,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28.r),
            child: Stack(
              children: [
                // Decoration Pattern
                Positioned(
                  top: -20,
                  right: -20,
                  child: Icon(
                    Icons.auto_awesome_mosaic_rounded,
                    size: 110.sp,
                    color: AppColors.primaryBlue.withOpacity(0.04),
                  ),
                ),
                
                // Content
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 56.w,
                            height: 56.w,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [AppColors.primaryBlue.withOpacity(0.1), AppColors.primaryBlue.withOpacity(0.05)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(18.r),
                            ),
                            child: Icon(Icons.school_rounded, color: AppColors.primaryBlue, size: 28.sp),
                          ),
                          12.h.ph,
                          ConstrainedBox(
                            constraints: BoxConstraints(minHeight: 42.h, maxHeight: 58.h),
                            child: Center(
                              child: Text(
                                widget.level.name.isEmpty ? l10n.level : widget.level.name,
                                style: GoogleFonts.cairo(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF1E293B),
                                  height: 1.25,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      // Bottom Section - Stats and Actions
                      Column(
                        children: [
                          // Subjects Count
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                            decoration: BoxDecoration(
                              color: AppColors.primaryBlue.withOpacity(0.06),
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(
                                color: AppColors.primaryBlue.withOpacity(0.15),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.book_rounded, size: 14.sp, color: AppColors.primaryBlue),
                                6.w.pw,
                                Flexible(
                                  child: Text(
                                    l10n.subjects,
                                    style: GoogleFonts.cairo(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primaryBlue,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                8.w.pw,
                                Container(
                                  constraints: BoxConstraints(minWidth: 22.w),
                                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryBlue,
                                    borderRadius: BorderRadius.circular(6.r),
                                  ),
                                  child: Text(
                                    '${widget.level.subjects.length}',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!widget.isReadOnly) ...[
                            10.h.ph,
                            // Action Buttons
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: _buildActionBtn(
                                    icon: Icons.edit_note_rounded,
                                    label: l10n.edit,
                                    color: Colors.blue[600]!,
                                    onTap: () => _showEditLevelDialog(context),
                                  ),
                                ),
                                8.w.pw,
                                Expanded(
                                  child: _buildActionBtn(
                                    icon: Icons.delete_outline_rounded,
                                    label: l10n.delete,
                                    color: Colors.red[400]!,
                                    onTap: () => _showDeleteConfirmation(context),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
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

  Widget _buildActionBtn({required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: color.withOpacity(0.2), width: 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 16.sp),
            4.w.pw,
            Flexible(
              child: Text(
                label,
                style: GoogleFonts.cairo(
                  color: color,
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<FacultyManagementCubit>();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
        title: Text(l10n.delete, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        content: Text(l10n.thisActionCannotBeUndone, style: GoogleFonts.cairo()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext), 
            child: Text(l10n.cancel, style: GoogleFonts.cairo(color: Colors.grey[600], fontWeight: FontWeight.bold))),
          ElevatedButton(
            onPressed: () {
              cubit.deleteLevel(widget.level.id);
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

  void _showEditLevelDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<FacultyManagementCubit>();
    final controller = TextEditingController(text: widget.level.name);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
        title: Text(l10n.editLevel, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: l10n.levelName,
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16.r),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16.r),
              borderSide: const BorderSide(color: AppColors.primaryBlue, width: 2),
            ),
          ),
          style: GoogleFonts.cairo(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext), 
            child: Text(l10n.cancel, style: GoogleFonts.cairo(color: Colors.grey[600], fontWeight: FontWeight.bold))),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                cubit.updateLevel(widget.level.id, controller.text.trim());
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
