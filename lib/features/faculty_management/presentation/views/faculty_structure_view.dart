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
  const FacultyStructureView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<FacultyManagementCubit>()..fetchLevels(),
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
        automaticallyImplyLeading: false,
      ),
      body: BlocConsumer<FacultyManagementCubit, FacultyManagementState>(
        listener: (context, state) {
          if (state.successMessage != null) {
            String message = state.successMessage!;
            final l10n = AppLocalizations.of(context)!;
            
            // Map keys to localized strings
            if (message == 'levelAddedSuccessfully') {
              message = l10n.levelAddedSuccessfully;
            } else if (message == 'levelUpdatedSuccessfully') {
              message = l10n.levelUpdatedSuccessfully;
            } else if (message == 'levelDeletedSuccessfully') {
              message = l10n.levelDeletedSuccessfully;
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
                  child: state.isLoading
                      ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
                      : state.levels.isEmpty
                          ? EmptyStateWidget(
                              title: state.errorMessage != null ? l10n.noResultFound : l10n.noLevelsAddedYet,
                              description: state.errorMessage ?? l10n.startByAddingFirstLevel,
                              icon: Icons.layers_clear_outlined,
                              onRetry: () {
                                if (state.errorMessage != null) {
                                  context.read<FacultyManagementCubit>().fetchLevels();
                                } else {
                                  _showAddLevelDialog(context);
                                }
                              },
                              retryText: state.errorMessage != null ? l10n.tryAgain : l10n.addLevel,
                            )
                          : LayoutBuilder(
                              builder: (context, constraints) {
                                final int crossAxisCount = constraints.maxWidth > 1000 ? 2 : 1;
                                return GridView.builder(
                                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: crossAxisCount,
                                    crossAxisSpacing: 24.w,
                                    mainAxisSpacing: 24.h,
                                    mainAxisExtent: 260.h,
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
                final facultyId = GetStoragePrefs.read<int>(AppConstants.facultyId) ?? 0;
                context.read<FacultyManagementCubit>().addLevel(controller.text, facultyId);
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
    return InkWell(
      onTap: () {
        Navigator.pushNamed(
          context,
          Routes.levelDetails,
          arguments: {
            'level': level,
            'cubit': context.read<FacultyManagementCubit>(),
          },
        );
      },
      borderRadius: BorderRadius.circular(20.r),
      child: Container(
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
        child: Stack(
          children: [
            // Action Buttons in corners
            Positioned(
              top: 5.h,
              left: 5.w,
              child: IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                onPressed: () => context.read<FacultyManagementCubit>().deleteLevel(level.id),
              ),
            ),
            Positioned(
              top: 5.h,
              right: 5.w,
              child: IconButton(
                icon: const Icon(Icons.edit_outlined, color: Colors.blue, size: 20),
                onPressed: () => _showEditLevelDialog(context),
              ),
            ),
            
            // Main Centered Content
            Padding(
              padding: EdgeInsets.all(20.w),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.school_outlined, color: AppColors.primaryBlue, size: 32.sp),
                    ),
                    16.h.ph,
                    Text(
                      level.name,
                      style: GoogleFonts.cairo(fontSize: 18.sp, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    8.h.ph,
                    Text(
                      l10n.clickToOpenSubjectsGroups,
                      style: GoogleFonts.cairo(fontSize: 12.sp, color: Colors.grey[500]),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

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
}

