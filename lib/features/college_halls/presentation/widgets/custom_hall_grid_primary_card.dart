import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_cubit.dart';
import 'package:whatsapp/features/college_halls/presentation/widgets/edit_hall_dialog_primary.dart';
import 'package:whatsapp/features/create_schedule/presentation/views/hall_schedule_view.dart';
import 'package:whatsapp/features/hall_details/data/models/hall_info.dart';

class CustomHallGridPrimaryCard extends StatefulWidget {
  const CustomHallGridPrimaryCard({
    super.key,
    required this.hallInfo,
    this.onTap,
    this.facultyId,
  });

  final HallInfo hallInfo;
  final VoidCallback? onTap;
  final int? facultyId;

  @override
  State<CustomHallGridPrimaryCard> createState() => _CustomHallGridCardState();
}

class _CustomHallGridCardState extends State<CustomHallGridPrimaryCard> {
  bool _isHovered = false;
  bool _isProcessing = false;

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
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
                    'Delete Hall',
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
                  padding: EdgeInsets.symmetric(
                    horizontal: 24.w,
                    vertical: 12.h,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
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
                  backgroundColor: Colors.red[600],
                  padding: EdgeInsets.symmetric(
                    horizontal: 24.w,
                    vertical: 12.h,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  elevation: 0,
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
      final success = await context.read<CollegeHallsCubit>().deleteHall(
        id: widget.hallInfo.id,
        facultyId: widget.facultyId!,
      );

      if (mounted) {
        if (success) {
          AppSnackBar.success(context, 'Hall deleted successfully');
          if (widget.facultyId != null) {
            context.read<CollegeHallsCubit>().getHallsByPrimaryFacultyIdAsync(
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
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 40.w,
                height: 40.h,
                child: const CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.primaryBlue,
                  ),
                ),
              ),
              16.h.ph,
              Text(
                'Processing...',
                style: AppTextStyles.bodyMedium(context).copyWith(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                  fontSize: 12.sp,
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
          duration: const Duration(milliseconds: 250),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color:
                  _isHovered
                      ? AppColors.primaryBlue.withOpacity(0.4)
                      : Colors.grey[200]!,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color:
                    _isHovered
                        ? AppColors.primaryBlue.withOpacity(0.15)
                        : Colors.black.withOpacity(0.05),
                blurRadius: _isHovered ? 24 : 12,
                offset: Offset(0, _isHovered ? 10 : 4),
                spreadRadius: _isHovered ? 2 : 0,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18.r),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header with Gradient
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 14.h,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primaryBlue,
                            AppColors.primaryBlue.withOpacity(0.85),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.meeting_room_rounded,
                            color: Colors.white,
                            size: 18.sp,
                          ),
                          8.w.pw,
                          Flexible(
                            child: Text(
                              'Hall ${widget.hallInfo.hallNumber}',
                              style: AppTextStyles.titleMedium(
                                context,
                              ).copyWith(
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

                    // Content - Flexible to take available space
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.all(16.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Hall Details
                            _buildInfoRow(
                              icon: 'assets/icons/users.svg',
                              label: 'Capacity',
                              value: widget.hallInfo.capacity,
                              color: Colors.green[600]!,
                            ),
                            12.h.ph,
                            _buildInfoRow(
                              icon: 'assets/icons/type.svg',
                              label: 'Type',
                              value: widget.hallInfo.type,
                              color: Colors.orange[600]!,
                            ),
                            const Spacer(),
                          ],
                        ),
                      ),
                    ),

                    // Action Buttons - Fixed at bottom
                    Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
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
                                    builder:
                                        (context) => HallScheduleView(
                                          hallInfo: widget.hallInfo,
                                        ),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryBlue,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                                padding: EdgeInsets.symmetric(vertical: 11.h),
                                elevation: 0,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.calendar_month_rounded,
                                    size: 16.sp,
                                  ),
                                  8.w.pw,
                                  Text(
                                    'View Schedule',
                                    style: AppTextStyles.bodyMedium(
                                      context,
                                    ).copyWith(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12.sp,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          8.h.ph,

                          // Edit and Delete Buttons Row
                          Row(
                            children: [
                              // Edit Button
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: _showEditDialog,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.blue[600],
                                    side: BorderSide(
                                      color: Colors.blue[300]!,
                                      width: 1.5,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10.r),
                                    ),
                                    padding: EdgeInsets.symmetric(
                                      vertical: 10.h,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.edit_rounded, size: 14.sp),
                                      5.w.pw,
                                      Text(
                                        'Edit',
                                        style: AppTextStyles.bodySmall(
                                          context,
                                        ).copyWith(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 11.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              8.w.pw,

                              // Delete Button
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: _showDeleteConfirmation,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.red[600],
                                    side: BorderSide(
                                      color: Colors.red[300]!,
                                      width: 1.5,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10.r),
                                    ),
                                    padding: EdgeInsets.symmetric(
                                      vertical: 10.h,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.delete_rounded, size: 14.sp),
                                      5.w.pw,
                                      Text(
                                        'Delete',
                                        style: AppTextStyles.bodySmall(
                                          context,
                                        ).copyWith(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 11.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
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
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          // Icon Container
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child:
                icon != null
                    ? SvgPicture.asset(
                      icon,
                      width: 16.w,
                      height: 16.h,
                      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                    )
                    : Icon(iconData, size: 16.sp, color: color),
          ),
          12.w.pw,
          // Text Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: AppTextStyles.bodySmall(context).copyWith(
                    color: Colors.grey[600],
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                2.h.ph,
                Text(
                  value,
                  style: AppTextStyles.bodyMedium(context).copyWith(
                    fontWeight: FontWeight.w700,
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
      ),
    );
  }
}
