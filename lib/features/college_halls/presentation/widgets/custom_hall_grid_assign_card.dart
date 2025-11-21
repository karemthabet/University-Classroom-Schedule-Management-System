import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_cubit.dart';
import 'package:whatsapp/features/college_halls/presentation/widgets/edir_hall_dialog_assigned.dart';
import 'package:whatsapp/features/college_halls/presentation/widgets/edit_hall_dialog_primary.dart';
import 'package:whatsapp/features/hall_details/data/models/hall_info.dart';

class CustomHallGridAssignCard extends StatefulWidget {
  const CustomHallGridAssignCard({
    super.key,
    required this.hallInfo,
    this.onTap,
    this.facultyId,
  });

  final HallInfo hallInfo;
  final VoidCallback? onTap;
  final int? facultyId;

  @override
  State<CustomHallGridAssignCard> createState() => _CustomHallGridCardState();
}

class _CustomHallGridCardState extends State<CustomHallGridAssignCard> {
  bool _isHovered = false;
  bool _isProcessing = false;

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
            title: Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.red[400],
                  size: 28.sp,
                ),
                12.w.pw,
                Text(
                  'Delete Hall',
                  style: AppTextStyles.titleLarge(
                    context,
                  ).copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            content: Text(
              'Are you sure you want to delete Hall ${widget.hallInfo.hallNumber}? This action cannot be undone.',
              style: AppTextStyles.bodyMedium(context),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Cancel',
                  style: AppTextStyles.bodyMedium(context).copyWith(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context);
                  await _deleteHall();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[400],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                child: Text(
                  'Delete',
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
        AppSnackBar.error(context, 'Faculty ID is missing');
      }
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final success = await context.read<HallsCubit>().deleteHall(
        id: widget.hallInfo.id,
        facultyId: widget.facultyId!,
      );

      if (mounted) {
        if (success) {
          AppSnackBar.success(context, 'Hall deleted successfully');
          if (widget.facultyId != null) {
            context.read<HallsCubit>().getAssignHallsForFacultyIdAsync(
              facultyId: widget.facultyId!,
            );
          }
        } else {
          setState(() => _isProcessing = false);
          AppSnackBar.error(context, 'Failed to delete hall');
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
      AppSnackBar.error(context, 'Faculty ID is missing');
      return;
    }

    showDialog(
      context: context,
      builder:
          (dialogContext) => BlocProvider.value(
            value: context.read<HallsCubit>(),
            child: EditHallDialogAssign(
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
        padding: EdgeInsets.all(20.h),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppColors.primaryBlue,
                ),
              ),
              12.h.ph,
              Text(
                'Processing...',
                style: AppTextStyles.bodySmall(
                  context,
                ).copyWith(color: Colors.grey[600]),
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
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.all(20.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color:
                  _isHovered
                      ? AppColors.primaryBlue.withOpacity(0.3)
                      : Colors.transparent,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color:
                    _isHovered
                        ? AppColors.primaryBlue.withOpacity(0.15)
                        : Colors.black.withOpacity(0.04),
                blurRadius: _isHovered ? 20 : 10,
                offset: Offset(0, _isHovered ? 8 : 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Hall Number Badge
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primaryBlue,
                      AppColors.primaryBlue.withOpacity(0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.meeting_room, color: Colors.white, size: 16.sp),
                    6.w.pw,
                    Flexible(
                      child: Text(
                        'Hall ${widget.hallInfo.hallNumber}',
                        style: AppTextStyles.titleMedium(context).copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontSize: 14.sp,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),

              16.h.ph,

              // Hall Details
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Capacity
                  _buildInfoRow(
                    icon: 'assets/icons/users.svg',
                    label: 'Capacity',
                    value: widget.hallInfo.capacity,
                    color: Colors.green[600]!,
                  ),

                  12.h.ph,

                  // Type
                  _buildInfoRow(
                    icon: 'assets/icons/type.svg',
                    label: 'Type',
                    value: widget.hallInfo.type,
                    color: Colors.orange[600]!,
                  ),
                ],
              ),

              const Spacer(),

              16.h.ph,

              // Action Buttons
              Row(
                children: [
                  // Edit Button
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _showEditDialog,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.blue[600],
                        side: BorderSide(color: Colors.blue[200]!, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 10.h),
                      ),
                      icon: Icon(Icons.edit, size: 16.sp),
                      label: Text(
                        'Edit',
                        style: AppTextStyles.bodySmall(context).copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 12.sp,
                        ),
                      ),
                    ),
                  ),

                  8.w.pw,

                  // Delete Button
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _showDeleteConfirmation,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red[400],
                        side: BorderSide(color: Colors.red[200]!, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 10.h),
                      ),
                      icon: Icon(Icons.delete, size: 16.sp),
                      label: Text(
                        'Delete',
                        style: AppTextStyles.bodySmall(context).copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 12.sp,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    String? icon,
    IconData? iconData,
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      children: [
        // Icon Container
        Container(
          padding: EdgeInsets.all(8.h),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child:
              icon != null
                  ? SvgPicture.asset(
                    icon,
                    width: 14.w,
                    height: 14.h,
                    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                  )
                  : Icon(iconData, size: 14.sp, color: color),
        ),
        12.w.pw,
        // Text Info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.bodySmall(
                  context,
                ).copyWith(color: Colors.grey[600], fontSize: 10.sp),
              ),
              2.h.ph,
              Text(
                value,
                style: AppTextStyles.bodyMedium(context).copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                  fontSize: 13.sp,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
