import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/features/hall_details/data/models/hall_info.dart';

class CustomHallGridCardAllHalls extends StatefulWidget {
  const CustomHallGridCardAllHalls({
    super.key,
    required this.hallInfo,
    this.onTap,
  });

  final HallInfo hallInfo;
  final VoidCallback? onTap;

  @override
  State<CustomHallGridCardAllHalls> createState() => _CustomHallGridCardState();
}

class _CustomHallGridCardState extends State<CustomHallGridCardAllHalls> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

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
              color: _isHovered 
                  ? AppColors.primaryBlue.withOpacity(0.3)
                  : Colors.transparent,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: _isHovered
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
              // Hall Number Badge with Icon
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 10.h,
                      ),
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
                          Icon(
                            Icons.meeting_room,
                            color: Colors.white,
                            size: 16.sp,
                          ),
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
                  ),
                  // Quick Action Button
                  IconButton(
                    onPressed: widget.onTap,
                    icon: Icon(
                      Icons.arrow_forward_ios,
                      size: 16.sp,
                      color: Colors.grey[400],
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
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
                    12.h.ph,

                  _buildInfoRow(
                    icon: 'assets/icons/faculty.svg',
                    label: 'Faculty',
                    value: widget.hallInfo.faculty,
                    color: Colors.orange[600]!,
                  ),
                  
                  
                ],
              ),

              const Spacer(),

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
          child: icon != null
              ? SvgPicture.asset(
                  icon,
                  width: 14.w,
                  height: 14.h,
                  colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                )
              : Icon(
                  iconData,
                  size: 14.sp,
                  color: color,
                ),
        ),
        12.w.pw,
        // Text Info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.bodySmall(context).copyWith(
                  color: Colors.grey[600],
                  fontSize: 10.sp,
                ),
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