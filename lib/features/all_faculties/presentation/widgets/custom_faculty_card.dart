import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

// ✅ الكارد ما يحتاج تعديل، هو بالفعل بيستدعي onViewPrimaryHalls و onViewAssignedHalls بشكل منفصل
class CustomFacultyCard extends StatefulWidget {
  final String name;
  final String buildingName;
  final int halls;
  final int primaryHallsCount;
  final int assignedHallsCount;
  final VoidCallback onViewPrimaryHalls;
  final VoidCallback onViewAssignedHalls;
  final VoidCallback? onTap;

  const CustomFacultyCard({
    super.key,
    required this.name,
    required this.halls,
    required this.buildingName,
    required this.primaryHallsCount,
    required this.assignedHallsCount,
    required this.onViewPrimaryHalls,
    required this.onViewAssignedHalls,
    this.onTap,
  });

  @override
  State<CustomFacultyCard> createState() => _CustomFacultyCardState();
}


class _CustomFacultyCardState extends State<CustomFacultyCard>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        transform: Matrix4.identity()..scale(_isHovered ? 1.025 : 1.0),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(color: _isHovered ? const Color(0xFF12527F).withOpacity(0.3) : Colors.transparent, width: 2),
            boxShadow: [
              BoxShadow(
                color: _isHovered ? const Color(0xFF12527F).withOpacity(0.12) : Colors.black.withOpacity(0.04),
                blurRadius: _isHovered ? 25 : 15,
                offset: Offset(0, _isHovered ? 12 : 8),
              ),
            ],
          ),
          child: Column(
            children: [
              Expanded(
                child: InkWell(
                  onTap: widget.onTap,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24.r),
                    topRight: Radius.circular(24.r),
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 12.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(12.h),
                              decoration: BoxDecoration(
                                color: const Color(0xFF12527F).withOpacity(0.08),
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              child: SvgPicture.asset(
                                'assets/icons/college.svg',
                                height: 26.h,
                                colorFilter: const ColorFilter.mode(
                                  Color(0xFF12527F),
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                          ],
                        ),
                        12.h.ph,
                        Text(
                          widget.name,
                          style: GoogleFonts.cairo(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1E293B),
                            height: 1.3,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        8.h.ph,
                        Row(
                          children: [
                            Icon(
                              Icons.business_rounded,
                              size: 16.sp,
                              color: Colors.grey.shade500,
                            ),
                            8.w.pw,
                            Expanded(
                              child: Text(
                                widget.buildingName,
                                style: GoogleFonts.cairo(
                                  fontSize: 13.sp,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Divider(height: 1, color: Color(0xFFF1F5F9)),
              Padding(
                padding: EdgeInsets.all(16.w),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildActionButton(
                        context,
                        title: AppLocalizations.of(context)!.viewPrimaryHalls,
                        count: widget.primaryHallsCount,
                        color: const Color(0xFF12527F),
                        onTap: widget.onViewPrimaryHalls,
                      ),
                    ),
                    12.w.pw,
                    Expanded(
                      child: _buildActionButton(
                        context,
                        title: AppLocalizations.of(context)!.viewAssignedHalls,
                        count: widget.assignedHallsCount,
                        color: const Color(0xFF12527F),
                        isOutlined: true,
                        onTap: widget.onViewAssignedHalls,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, {required String title, required int count, required Color color, required VoidCallback onTap, bool isOutlined = false}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          color: isOutlined ? Colors.white : color,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: isOutlined ? color.withOpacity(0.3) : color),
          boxShadow: isOutlined ? [] : [
            BoxShadow(color: color.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: GoogleFonts.cairo(
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
                color: isOutlined ? color : Colors.white,
              ),
            ),
            6.w.pw,
            Container(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: isOutlined ? color.withOpacity(0.1) : Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(6.r),
              ),
              child: Text(
                '$count',
                style: GoogleFonts.poppins(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.bold,
                  color: isOutlined ? color : Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
