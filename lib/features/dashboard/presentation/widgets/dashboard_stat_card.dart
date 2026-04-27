import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class DashboardStatCard extends StatelessWidget {
  final String svgAsset;
  final String title;
  final String value;
  final Color accentColor;
  final Color cardBackground;
  final IconData? icon;

  const DashboardStatCard({
    super.key,
    required this.svgAsset,
    required this.title,
    required this.value,
    this.accentColor = const Color(0xFFE8F6F0),
    this.cardBackground = Colors.white,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 48.r,
                height: 48.r,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [accentColor, accentColor.withValues(alpha: 0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14.r),
                  boxShadow: [
                    BoxShadow(
                      color: accentColor.withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: EdgeInsets.all(10.r),
                child: SvgPicture.asset(
                  svgAsset,
                  colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                ),
              ),
              if (icon != null)
                Container(
                  padding: EdgeInsets.all(8.r),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 16.sp,
                    color: accentColor,
                  ),
                ),
            ],
          ),
          20.h.ph,
          Text(
            title,
            style: GoogleFonts.cairo(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF64748B),
              height: 1.2,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          4.h.ph,
          Text(
            value,
            style: GoogleFonts.cairo(
              fontSize: 28.sp,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0F172A),
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class DashboardSummary extends StatelessWidget {
  final int totalFaculties;
  final int totalHalls;
  final int approvedRequests;
  final int pendingRequests;
  final int rejectedRequests;

  const DashboardSummary({
    super.key,
    required this.totalFaculties,
    required this.totalHalls,
    required this.approvedRequests,
    required this.pendingRequests,
    required this.rejectedRequests,
  });

  String _formatNumber(int number) {
    if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}k';
    }
    return number.toString();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isSmallScreen = screenWidth < 1200;

    // Calculate card width
    final double totalSpacing = 16.w * 4;
    final double horizontalPadding = 32.w;
    final double availableWidth =
        screenWidth - totalSpacing - horizontalPadding;
    final double cardWidth = isSmallScreen
        ? (availableWidth / 2).clamp(160.w, 280.w)
        : (availableWidth / 5).clamp(180.w, 240.w);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Wrap(
        spacing: 16.w,
        runSpacing: 16.h,
        alignment: WrapAlignment.start,
        children: [
          SizedBox(
            width: cardWidth,
            child: DashboardStatCard(
              svgAsset: 'assets/icons/college.svg',
              title: AppLocalizations.of(context)!.totalFaculties,
              value: _formatNumber(totalFaculties),
              accentColor: const Color(0xFF3B82F6),
              icon: Icons.school_rounded,
            ),
          ),
          SizedBox(
            width: cardWidth,
            child: DashboardStatCard(
              svgAsset: 'assets/icons/hall.svg',
              title: AppLocalizations.of(context)!.totalHalls,
              value: _formatNumber(totalHalls),
              accentColor: const Color(0xFF8B5CF6),
              icon: Icons.meeting_room_rounded,
            ),
          ),
          SizedBox(
            width: cardWidth,
            child: DashboardStatCard(
              svgAsset: 'assets/icons/assigned.svg',
              title: AppLocalizations.of(context)!.approvedRequests,
              value: _formatNumber(approvedRequests),
              accentColor: const Color(0xFF10B981),
              icon: Icons.verified_rounded,
            ),
          ),
          SizedBox(
            width: cardWidth,
            child: DashboardStatCard(
              svgAsset: 'assets/icons/clock.svg',
              title: AppLocalizations.of(context)!.pendingRequests,
              value: _formatNumber(pendingRequests),
              accentColor: const Color(0xFFF59E0B),
              icon: Icons.hourglass_empty_rounded,
            ),
          ),
          SizedBox(
            width: cardWidth,
            child: DashboardStatCard(
              svgAsset: 'assets/icons/trash.svg',
              title: AppLocalizations.of(context)!.rejectedRequests,
              value: _formatNumber(rejectedRequests),
              accentColor: const Color(0xFFEF4444),
              icon: Icons.block_rounded,
            ),
          ),
        ],
      ),
    );
  }
}
