import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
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

  const CustomFacultyCard({
    super.key,
    required this.name,
    required this.halls,
    required this.buildingName,
    required this.primaryHallsCount,
    required this.assignedHallsCount,
    required this.onViewPrimaryHalls,
    required this.onViewAssignedHalls,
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
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: Colors.grey.shade200, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(_isHovered ? 0.1 : 0.04),
                blurRadius: _isHovered ? 20 : 10,
                offset: Offset(0, _isHovered ? 8 : 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 16.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(12.h),
                            decoration: BoxDecoration(
                              color: const Color(0xFF12527F),
                              borderRadius: BorderRadius.circular(14.r),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFF12527F,
                                  ).withOpacity(0.3),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: SvgPicture.asset(
                              'assets/icons/college.svg',
                              height: 26.h,
                              colorFilter: const ColorFilter.mode(
                                Colors.white,
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                          const Spacer(),

                          // Container(
                          //   padding: EdgeInsets.symmetric(
                          //     horizontal: 12.w,
                          //     vertical: 6.h,
                          //   ),
                          //   decoration: BoxDecoration(
                          //     color: const Color(0xFF12527F).withOpacity(0.1),
                          //     borderRadius: BorderRadius.circular(20.r),
                          //     border: Border.all(
                          //       color: const Color(0xFF12527F).withOpacity(0.25),
                          //     ),
                          //   ),
                          //   child: Row(
                          //     mainAxisSize: MainAxisSize.min,
                          //     children: [
                          //       Icon(Icons.meeting_room_rounded,
                          //           size: 15.sp, color: const Color(0xFF12527F)),
                          //       6.w.pw,
                          //       Text(
                          //         '${widget.halls}',
                          //         style: TextStyle(
                          //           fontSize: 13.sp,
                          //           fontWeight: FontWeight.w600,
                          //           color: const Color(0xFF12527F),
                          //         ),
                          //       ),
                          //     ],
                          //   ),
                          // ),
                        ],
                      ),

                      20.h.ph,

                      // اسم الكلية
                      Text(
                        widget.name,
                        style: TextStyle(
                          fontSize: 19.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E293B),
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),

                      12.h.ph,

                      // المبنى
                      Row(
                        children: [
                          Icon(
                            Icons.business_rounded,
                            size: 16.sp,
                            color: Colors.grey.shade600,
                          ),
                          8.w.pw,
                          Expanded(
                            child: Text(
                              widget.buildingName,
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: Colors.grey.shade700,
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

              // === الخط السفلي + الأزرار ===
              Container(
                height: 72.h,
                decoration: BoxDecoration(
                  color: _isHovered
                      ? const Color(0xFF12527F).withOpacity(0.06)
                      : Colors.transparent,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(18.r),
                    bottomRight: Radius.circular(18.r),
                  ),
                  border: Border(
                    top: BorderSide(
                      color: _isHovered
                          ? const Color(0xFF12527F).withOpacity(0.3)
                          : Colors.grey.shade300,
                      width: _isHovered ? 2 : 1.5,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    // ✅ زر Primary Halls
                    ElevatedButton(
                      onPressed: widget.onViewPrimaryHalls,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF12527F),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shadowColor: Colors.transparent,
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 12.h,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            AppLocalizations.of(context)!.viewPrimaryHalls,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          8.w.pw,
                          Text(
                            '${widget.primaryHallsCount}',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ✅ زر Assigned Halls
                    ElevatedButton(
                      onPressed: widget.onViewAssignedHalls,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF12527F),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shadowColor: Colors.transparent,
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 12.h,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            AppLocalizations.of(context)!.viewAssignedHalls,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          8.w.pw,
                          Text(
                            '${widget.assignedHallsCount}',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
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
}
