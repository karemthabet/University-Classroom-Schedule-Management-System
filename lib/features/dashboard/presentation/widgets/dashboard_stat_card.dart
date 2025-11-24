import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';

class DashboardStatCard extends StatelessWidget {
  final String svgAsset;
  final String title;
  final String value;
  final Color accentColor;
  final Color cardBackground;

  const DashboardStatCard({
    super.key,
    required this.svgAsset,
    required this.title,
    required this.value,
    this.accentColor = const Color(0xFFE8F6F0),
    this.cardBackground = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .04),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 54.w,
            height: 54.w,
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.circular(8.r),
            ),
            padding: EdgeInsets.all(10.r),
            child: SvgPicture.asset(
              svgAsset,
              width: 24.w,
              height: 24.w,
              fit: BoxFit.contain,
            ),
          ),
          12.h.ph,
          Text(
            title,
            style: AppTextStyles.bodyMedium(
              context,
            ).copyWith(color: const Color(0xff7E7E7E)),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          8.h.ph,
          Text(
            value,
            style: AppTextStyles.displayMedium(context).copyWith(
              fontWeight: FontWeight.w700,
              color: const Color(0xff171616),
            ),
            textAlign: TextAlign.center,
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
    // Calculate card width to fit 5 cards with spacing
    final double totalSpacing = 24.w * 4; // 4 gaps between 5 cards
    final double horizontalPadding = 32.w; // 16.w * 2
    final double availableWidth =
        screenWidth - totalSpacing - horizontalPadding;
    final double cardWidth = (availableWidth / 5).clamp(140.w, 220.w);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Wrap(
        spacing: 24.w,
        runSpacing: 20.h,
        alignment: WrapAlignment.center,
        children: [
          SizedBox(
            width: cardWidth,
            child: DashboardStatCard(
              svgAsset: 'assets/icons/college.svg',
              title: 'Total Faculties',
              value: _formatNumber(totalFaculties),
              accentColor: const Color(0xffEFF6FF),
            ),
          ),
          SizedBox(
            width: cardWidth,
            child: DashboardStatCard(
              svgAsset: 'assets/icons/hall.svg',
              title: 'Total Halls',
              value: _formatNumber(totalHalls),
              accentColor: const Color(0xFFF0FDF4),
            ),
          ),
          SizedBox(
            width: cardWidth,
            child: DashboardStatCard(
              svgAsset: 'assets/icons/assigned.svg',
              title: 'Approved Requests',
              value: _formatNumber(approvedRequests),
              accentColor: const Color(0xFFE8F5E9),
            ),
          ),
          SizedBox(
            width: cardWidth,
            child: DashboardStatCard(
              svgAsset: 'assets/icons/clock.svg',
              title: 'Pending Requests',
              value: _formatNumber(pendingRequests),
              accentColor: const Color(0xFFFFF7ED),
            ),
          ),
          SizedBox(
            width: cardWidth,
            child: DashboardStatCard(
              svgAsset: 'assets/icons/trash.svg',
              title: 'Rejected Requests',
              value: _formatNumber(rejectedRequests),
              accentColor: const Color(0xFFFEE2E2),
            ),
          ),
        ],
      ),
    );
  }
}
