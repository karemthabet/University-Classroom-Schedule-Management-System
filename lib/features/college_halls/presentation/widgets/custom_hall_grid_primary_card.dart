import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/constants/app_constants.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_cubit.dart';
import 'package:whatsapp/features/college_halls/presentation/widgets/edit_hall_dialog_primary.dart';
import 'package:whatsapp/features/create_schedule/presentation/views/hall_schedule_view.dart';
import 'package:whatsapp/features/hall_details/data/models/hall_info.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class CustomHallGridPrimaryCard extends StatefulWidget {
  const CustomHallGridPrimaryCard({
    super.key,
    required this.hallInfo,
    this.onTap,
    this.facultyId,
    this.isReadOnly = false,
  });

  final HallInfo hallInfo;
  final VoidCallback? onTap;
  final int? facultyId;
  final bool isReadOnly;

  @override
  State<CustomHallGridPrimaryCard> createState() => _CustomHallGridCardState();
}

class _CustomHallGridCardState extends State<CustomHallGridPrimaryCard> {
  bool _isHovered = false;
  bool _isProcessing = false;

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        contentPadding: EdgeInsets.all(24.w),
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                Icons.warning_amber_rounded,
                color: Colors.red[600],
                size: 28.sp,
              ),
            ),
            16.w.pw,
            Expanded(
              child: Text(
                AppLocalizations.of(context)!.deleteHall,
                style: AppTextStyles.titleLarge(
                  context,
                ).copyWith(fontWeight: FontWeight.bold, fontSize: 20.sp),
              ),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to delete Hall ${widget.hallInfo.hallNumber}? This action cannot be undone.',
          style: AppTextStyles.bodyMedium(
            context,
          ).copyWith(color: Colors.grey[700], height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
            child: Text(
              AppLocalizations.of(context)!.cancel,
              style: AppTextStyles.bodyMedium(
                context,
              ).copyWith(color: Colors.grey[600], fontWeight: FontWeight.w600),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _deleteHall();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[600],
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
              elevation: 0,
            ),
            child: Text(
              AppLocalizations.of(context)!.delete,
              style: AppTextStyles.bodyMedium(
                context,
              ).copyWith(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteHall() async {
    if (widget.facultyId == null) {
      if (mounted) {
        AppSnackBar.error(
          context,
          AppLocalizations.of(context)!.facultyIdIsMissing,
        );
      }
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final success = await context.read<CollegeHallsCubit>().deleteHall(
        id: widget.hallInfo.id,
        facultyId: widget.facultyId!,
      );

      if (mounted) {
        if (success) {
          AppSnackBar.success(
            context,
            AppLocalizations.of(context)!.hallDeletedSuccessfully,
          );
          if (widget.facultyId != null) {
            context.read<CollegeHallsCubit>().getHallsByPrimaryFacultyIdAsync(
              facultyId: widget.facultyId!,
            );
          }
        } else {
          setState(() => _isProcessing = false);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        AppSnackBar.error(context, 'Error: ${e.toString()}');
      }
    }
  }

  void _showEditDialog() {
    if (widget.facultyId == null) {
      AppSnackBar.error(
        context,
        AppLocalizations.of(context)!.facultyIdIsMissing,
      );
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<CollegeHallsCubit>(),
        child: EditHallDialogPrimary(
          hallInfo: widget.hallInfo,
          facultyId: widget.facultyId!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isProcessing) {
      return Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 36.w,
                height: 36.h,
                child: const CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF12527F)),
                ),
              ),
              12.h.ph,
              Text(
                AppLocalizations.of(context)!.processing,
                style: AppTextStyles.bodyMedium(context).copyWith(
                  color: const Color(0xFF6B7280),
                  fontWeight: FontWeight.w500,
                  fontSize: 11.sp,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeInOutCubic,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(
              color: _isHovered
                  ? const Color(0xFF12527F).withOpacity(0.35)
                  : const Color(0xFFE5E7EB),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: _isHovered
                    ? const Color(0xFF12527F).withOpacity(0.14)
                    : Colors.black.withOpacity(0.04),
                blurRadius: _isHovered ? 28 : 12,
                offset: Offset(0, _isHovered ? 12 : 4),
                spreadRadius: _isHovered ? 2 : 0,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Premium Gradient Header ──
                AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: _isHovered
                          ? [const Color(0xFF0D3D5F), const Color(0xFF12527F), const Color(0xFF1A6B9A)]
                          : [const Color(0xFF0F172A), const Color(0xFF1E293B), const Color(0xFF12527F)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Background circle decoration
                      Positioned(
                        top: -20,
                        right: -20,
                        child: Container(
                          width: 70,
                          height: 70,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.05),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(9.r),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(color: Colors.white.withOpacity(0.2)),
                            ),
                            child: Icon(
                              Icons.meeting_room_rounded,
                              color: Colors.white,
                              size: 18.sp,
                            ),
                          ),
                          12.w.pw,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppLocalizations.of(context)!.hall,
                                  style: TextStyle(
                                    color: Colors.white60,
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                                Text(
                                  widget.hallInfo.hallNumber,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w800,
                                    height: 1.2,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          // Primary Badge
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981).withOpacity(0.25),
                              borderRadius: BorderRadius.circular(20.r),
                              border: Border.all(color: const Color(0xFF10B981).withOpacity(0.4)),
                            ),
                            child: Text(
                              'Primary',
                              style: TextStyle(
                                color: const Color(0xFF34D399),
                                fontSize: 9.sp,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // ── Content Area ──
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInfoChip(
                          iconData: Icons.people_alt_rounded,
                          label: AppLocalizations.of(context)!.capacity,
                          value: (GetStoragePrefs.read(AppConstants.facultyMode) == AppConstants.examMode && widget.hallInfo.examCapacity != null)
                              ? widget.hallInfo.examCapacity!
                              : widget.hallInfo.capacity,
                          color: const Color(0xFF10B981),
                        ),
                        10.h.ph,
                        _buildInfoChip(
                          iconData: Icons.category_rounded,
                          label: AppLocalizations.of(context)!.type,
                          value: widget.hallInfo.type,
                          color: const Color(0xFFF59E0B),
                        ),
                         if (widget.hallInfo.facultyNames != null && widget.hallInfo.facultyNames!.length > 1) ...[
                          10.h.ph,
                          _buildInfoChip(
                            iconData: Icons.account_balance_rounded,
                            label: AppLocalizations.of(context)!.sharedWith,
                            value: widget.hallInfo.facultyNames!.where((f) => f != widget.hallInfo.faculty).join(', '),
                            color: const Color(0xFF3B82F6),
                            maxLines: 2,
                          ),
                        ],
                        const Spacer(),
                      ],
                    ),
                  ),
                ),

                // ── Action Buttons ──
                Padding(
                  padding: EdgeInsets.fromLTRB(14.w, 0, 14.w, 14.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // View Schedule Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => HallScheduleView(hallInfo: widget.hallInfo),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _isHovered
                                ? const Color(0xFF12527F)
                                : const Color(0xFF12527F).withOpacity(0.08),
                            foregroundColor: _isHovered ? Colors.white : const Color(0xFF12527F),
                            elevation: 0,
                            padding: EdgeInsets.symmetric(vertical: 11.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.calendar_month_rounded, size: 15.sp),
                              7.w.pw,
                              Text(
                                AppLocalizations.of(context)!.viewSchedule,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      8.h.ph,

                      // Edit & Delete Row
                      if (!widget.isReadOnly) ...[
                        Row(
                          children: [
                            Expanded(
                              child: _buildActionButton(
                                icon: Icons.edit_rounded,
                                label: AppLocalizations.of(context)!.edit,
                                color: const Color(0xFF3B82F6),
                                onPressed: _showEditDialog,
                              ),
                            ),
                            8.w.pw,
                            Expanded(
                              child: _buildActionButton(
                                icon: Icons.delete_rounded,
                                label: AppLocalizations.of(context)!.delete,
                                color: const Color(0xFFEF4444),
                                onPressed: _showDeleteConfirmation,
                              ),
                            ),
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

   Widget _buildInfoChip({
    IconData? iconData,
    required String label,
    required String value,
    required Color color,
    int maxLines = 1,
  }) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8.r),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Icon(iconData, size: 15.sp, color: color),
        ),
        12.w.pw,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF9CA3AF),
                  height: 1.2,
                ),
              ),
              2.h.ph,
              Text(
                value,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF111827),
                  height: 1.2,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: maxLines,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color.withOpacity(0.35), width: 1.5),
        backgroundColor: color.withOpacity(0.04),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
        padding: EdgeInsets.symmetric(vertical: 10.h),
        elevation: 0,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.sp),
          5.w.pw,
          Text(
            label,
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.sp),
          ),
        ],
      ),
    );
  }
}
