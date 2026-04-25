import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class EmptyStateWidget extends StatelessWidget {
  final String title;
  final String? description;
  final IconData icon;
  final VoidCallback? onRetry;
  final String? retryText;

  const EmptyStateWidget({
    super.key,
    required this.title,
    this.description,
    this.icon = Icons.inbox_outlined,
    this.onRetry,
    this.retryText,
  });

  static Widget noHalls(BuildContext context, {String? facultyName}) {
    final l10n = AppLocalizations.of(context);
    return EmptyStateWidget(
      title: l10n?.noHallsFound ?? 'No Halls Found',
      description: facultyName != null 
          ? l10n?.noHallsAvailableInThisFaculty ?? 'No halls available in this faculty.' 
          : l10n?.noHallsAvailable ?? 'There are no halls available at this moment.',
      icon: Icons.meeting_room_outlined,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated-like Icon Container
            Container(
              padding: EdgeInsets.all(32.w),
              decoration: BoxDecoration(
                color: AppColors.primaryBlue.withOpacity(0.05),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primaryBlue.withOpacity(0.1),
                  width: 2,
                ),
              ),
              child: Icon(
                icon,
                size: 80.sp,
                color: AppColors.primaryBlue.withOpacity(0.5),
              ),
            ),
            24.h.ph,
            // Title
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1E293B),
              ),
            ),
            if (description != null) ...[
              12.h.ph,
              Text(
                description!,
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 14.sp,
                  color: const Color(0xFF64748B),
                  height: 1.5,
                ),
              ),
            ],
            if (onRetry != null) ...[
              32.h.ph,
              ElevatedButton(
                onPressed: onRetry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 12.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  retryText ?? 'Retry',
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w600,
                    fontSize: 14.sp,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
