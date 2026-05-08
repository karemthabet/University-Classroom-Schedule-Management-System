import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/helper/extensions.dart';

import 'custom_card.dart';
import 'package:whatsapp/l10n/app_localizations.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/utils/constants/app_constants.dart';

class HomeFacultyViewBody extends StatefulWidget {
  final Function(int) onQuickAccessTap;

  const HomeFacultyViewBody({super.key, required this.onQuickAccessTap});

  @override
  State<HomeFacultyViewBody> createState() => _HomeFacultyViewBodyState();
}

class _HomeFacultyViewBodyState extends State<HomeFacultyViewBody> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.only(
          left: 24.w,
          top: 50.h,
          bottom: 40.h,
          right: 24.w,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 320.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32.r),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF0F172A),
                    Color(0xFF1E293B),
                    Color(0xFF12527F),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF12527F).withOpacity(0.3),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32.r),
                child: Stack(
                  children: [
                    // Decorative circles
                    Positioned(
                      top: -50,
                      right: -50,
                      child: Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.05),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -80,
                      left: -20,
                      child: Container(
                        width: 250,
                        height: 250,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF28658F).withOpacity(0.1),
                        ),
                      ),
                    ),
                    // Content
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 40.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(8.r),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Image.asset(
                                  'assets/images/logo.png',
                                  width: 40.w,
                                  height: 40.h,
                                  fit: BoxFit.contain,
                                ),
                              ),
                              16.w.pw,
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppLocalizations.of(context)!.university6October,
                                    style: GoogleFonts.cairo(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      height: 1.2,
                                    ),
                                  ),
                                  Text(
                                    AppLocalizations.of(context)!.october6University,
                                    style: GoogleFonts.poppins(
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white70,
                                      letterSpacing: 1.1,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            AppLocalizations.of(context)!.universityHallManagementSystem,
                            style: GoogleFonts.cairo(
                              fontSize: 32.sp,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.2,
                            ),
                          ),
                          12.h.ph,
                          SizedBox(
                            width: 500.w,
                            child: Text(
                              AppLocalizations.of(context)!.welcomeToTheFacultyAdminPortal,
                              style: GoogleFonts.cairo(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w400,
                                color: Colors.white.withOpacity(0.8),
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            60.h.ph,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 4.w,
                        height: 24.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFF12527F),
                          borderRadius: BorderRadius.circular(2.r),
                        ),
                      ),
                      12.w.pw,
                      Text(
                        AppLocalizations.of(context)!.quickAccess,
                        style: GoogleFonts.cairo(
                          fontWeight: FontWeight.w800,
                          fontSize: 26.sp,
                          color: const Color(0xFF111827),
                        ),
                      ),
                    ],
                  ),
                  32.h.ph,

                  LayoutBuilder(
                    builder: (context, constraints) {
                      final mode = GetStoragePrefs.read<String>(AppConstants.facultyMode) ?? AppConstants.studyMode;
                      final int crossAxisCount = constraints.maxWidth > 1200 ? 4 : (constraints.maxWidth > 800 ? 3 : 2);
                      
                      if (mode == AppConstants.studyMode) {
                        return GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: crossAxisCount,
                          mainAxisSpacing: 24.w,
                          crossAxisSpacing: 24.w,
                          childAspectRatio: 1.3,
                          children: [
                            CustomCard(
                              title: AppLocalizations.of(context)!.allHalls,
                              description: AppLocalizations.of(context)!.viewAllHalls,
                              iconUrl: 'assets/icons/hall.svg',
                              iconColor: const Color(0xFFFF9F66),
                              onTap: () => widget.onQuickAccessTap(1),
                            ),
                            CustomCard(
                              title: AppLocalizations.of(context)!.collegeSchedules,
                              description: AppLocalizations.of(context)!.addNewSchedule,
                              iconUrl: 'assets/icons/calendar-days.svg',
                              iconColor: const Color(0xFF155DFC),
                              onTap: () => widget.onQuickAccessTap(2),
                            ),
                            CustomCard(
                              title: AppLocalizations.of(context)!.staffSchedules,
                              description: AppLocalizations.of(context)!.staffSchedules,
                              iconUrl: 'assets/icons/calendar-days.svg',
                              iconColor: const Color(0xFF10B981),
                              onTap: () => widget.onQuickAccessTap(4),
                            ),
                            CustomCard(
                              title: AppLocalizations.of(context)!.requests,
                              description: AppLocalizations.of(context)!.viewAndManageRequests,
                              iconColor: const Color(0xFFFACC15),
                              onTap: () => widget.onQuickAccessTap(5),
                              iconUrl: 'assets/icons/document-chart-bar.svg',
                            ),
                            CustomCard(
                              title: AppLocalizations.of(context)!.requestsStatus,
                              description: AppLocalizations.of(context)!.viewRequestsStatus,
                              iconUrl: 'assets/icons/document-chart-bar.svg',
                              iconColor: const Color(0xFF8B5CF6),
                              onTap: () => widget.onQuickAccessTap(6),
                            ),
                            CustomCard(
                              title: AppLocalizations.of(context)!.facultyStructure,
                              description: AppLocalizations.of(context)!.manageLevelsSubjectsGroups,
                              iconUrl: 'assets/icons/document-chart-bar.svg',
                              iconColor: Colors.deepPurple,
                              onTap: () => widget.onQuickAccessTap(7),
                            ),
                            CustomCard(
                              title: AppLocalizations.of(context)!.facultyResources,
                              description: AppLocalizations.of(context)!.manageDoctorsDepartments,
                              iconUrl: 'assets/icons/document-chart-bar.svg',
                              iconColor: Colors.teal,
                              onTap: () => widget.onQuickAccessTap(8),
                            ),
                          ],
                        );
                      } else {
                        // Exam Mode
                        return GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: crossAxisCount,
                          mainAxisSpacing: 24.w,
                          crossAxisSpacing: 24.w,
                          childAspectRatio: 1.3,
                          children: [
                            CustomCard(
                              title: AppLocalizations.of(context)!.allHalls,
                              description: AppLocalizations.of(context)!.viewAllHalls,
                              iconUrl: 'assets/icons/hall.svg',
                              iconColor: const Color(0xFFFF9F66),
                              onTap: () => widget.onQuickAccessTap(1),
                            ),
                            CustomCard(
                              title: AppLocalizations.of(context)!.collegeSchedules,
                              description: AppLocalizations.of(context)!.addNewSchedule,
                              iconUrl: 'assets/icons/calendar-days.svg',
                              iconColor: const Color(0xFF155DFC),
                              onTap: () => widget.onQuickAccessTap(2),
                            ),
                            CustomCard(
                              title: AppLocalizations.of(context)!.midtermSchedule,
                              description: AppLocalizations.of(context)!.viewMidtermSchedules,
                              iconUrl: 'assets/icons/calendar-days.svg',
                              iconColor: const Color(0xFFF59E0B),
                              onTap: () => widget.onQuickAccessTap(3),
                            ),
                            CustomCard(
                              title: AppLocalizations.of(context)!.finalSchedule,
                              description: AppLocalizations.of(context)!.viewFinalSchedules,
                              iconUrl: 'assets/icons/calendar-days.svg',
                              iconColor: const Color(0xFFEF4444),
                              onTap: () => widget.onQuickAccessTap(4),
                            ),
                            CustomCard(
                              title: AppLocalizations.of(context)!.requests,
                              description: AppLocalizations.of(context)!.viewAndManageRequests,
                              iconColor: const Color(0xFFFACC15),
                              onTap: () => widget.onQuickAccessTap(5),
                              iconUrl: 'assets/icons/document-chart-bar.svg',
                            ),
                            CustomCard(
                              title: AppLocalizations.of(context)!.requestsStatus,
                              description: AppLocalizations.of(context)!.viewRequestsStatus,
                              iconUrl: 'assets/icons/document-chart-bar.svg',
                              iconColor: const Color(0xFF8B5CF6),
                              onTap: () => widget.onQuickAccessTap(6),
                            ),
                          ],
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
            40.h.ph,
          ],
        ),
      ),
    );
  }
}
