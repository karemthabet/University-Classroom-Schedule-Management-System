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
    final double w = MediaQuery.of(context).size.width;
    final double cardWidth = (w - 48) / 4;

    return Container(
      width: cardWidth.clamp(150.w, 260.w),
      padding: EdgeInsets.symmetric(horizontal: 19.w, vertical: 14.h),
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
        children: [
          Row(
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
              14.w.pw,
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.titleLarge(
                    context,
                  ).copyWith(color: const Color(0xff7E7E7E)),
                ),
              ),
            ],
          ),
          14.h.ph,
          Text(
            value,
            style: AppTextStyles.displayMedium(context).copyWith(
              fontWeight: FontWeight.w700,
              color: const Color(0xff171616),
            ),
          ),
        ],
      ),
    );
  }
}

class DashboardSummary extends StatelessWidget {
  const DashboardSummary({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const DashboardStatCard(
            svgAsset: 'assets/icons/college.svg',
            title: 'Total Faculties',
            value: '14',
            accentColor: Color(0xffEFF6FF),
          ),
          24.w.pw,
          const DashboardStatCard(
            svgAsset: 'assets/icons/hall.svg',
            title: 'Total Halls',
            value: '1,680',
            accentColor: Color(0xFFF0FDF4),
          ),
          24.w.pw,
          const DashboardStatCard(
            svgAsset: 'assets/icons/assigned.svg',
            title: 'Assigned Requests',
            value: '7',
            accentColor: Color(0xFFF0FDF4),
          ),
          24.w.pw,
          const DashboardStatCard(
            svgAsset: 'assets/icons/clock.svg',
            title: 'Pending Requests',
            value: '6',
            accentColor: Color(0xFFFFF7ED),
          ),
        ],
      ),
    );
  }
}
