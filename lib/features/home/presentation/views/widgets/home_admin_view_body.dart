import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/helper/extensions.dart';

import 'custom_card.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class HomeAdminViewBody extends StatefulWidget {
  final Function(int) onQuickAccessTap;

  const HomeAdminViewBody({super.key, required this.onQuickAccessTap});

  @override
  State<HomeAdminViewBody> createState() => _HomeAdminViewBodyState();
}

class _HomeAdminViewBodyState extends State<HomeAdminViewBody> {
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
              height: 340.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xff12527F),
                    Color(0xff12527F),
                    Color(0xFF28658F),
                    Color(0xFF12527f),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  stops: [0.0, 0.4, 0.7, 1.0],
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x40000000),
                    blurRadius: 4,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Logo
                  Positioned(
                    top: 40.h,
                    left: 60.w,
                    child: Row(
                      children: [
                        Image.asset(
                          'assets/images/logo.png',
                          width: 50.w,
                          height: 50.h,
                          fit: BoxFit.contain,
                        ),
                        16.w.pw,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'جامعة 6 أكتوبر',
                              style: GoogleFonts.cairo(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFFF5F6F7),
                                height: 1.2.h,
                              ),
                            ),
                            8.h.ph,
                            Text(
                              AppLocalizations.of(context)!.october6University,
                              style: GoogleFonts.poppins(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFFF5F6F7),
                                height: 1.0.h,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  Positioned(
                    top: 120.h,
                    left: 60.w,
                    right: 60.w,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(
                            context,
                          )!.universityHallManagementSystem,
                          style: GoogleFonts.poppins(
                            fontSize: 28.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFF5F6F7),
                            height: 1.3.h,
                          ),
                        ),
                        20.h.ph,
                        SizedBox(
                          width: 600.w,
                          child: Text(
                            AppLocalizations.of(
                              context,
                            )!.welcomeToTheUniversityAdministrationPort,
                            style: GoogleFonts.poppins(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w400,
                              color: const Color(
                                0xFFF5F6F7,
                              ).withValues(alpha: .9),
                              height: 1.5.h,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            96.h.ph,
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 12.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(left: 8.w, bottom: 24.h),
                    child: Text(
                      AppLocalizations.of(context)!.quickAccess,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 24.sp,
                        color: const Color(0xFF061023),
                        height: 1.0.h,
                      ),
                    ),
                  ),

                  SizedBox(
                    height: 300.h,
                    child: Row(
                      children: [
                        CustomCard(
                          title: AppLocalizations.of(context)!.allFaculties,
                          description: AppLocalizations.of(
                            context,
                          )!.viewAllFacultiesAndTheirHalls,
                          iconUrl: 'assets/icons/college.svg',
                          iconColor: const Color(0xFF155DFC),
                          onTap: () {
                            widget.onQuickAccessTap(1);
                          },
                        ),

                        CustomCard(
                          title: AppLocalizations.of(context)!.allHalls,
                          description: AppLocalizations.of(
                            context,
                          )!.manageUniversityHalls,
                          iconUrl: 'assets/icons/type.svg',
                          iconColor: const Color(0xFF50C878),
                          onTap: () {
                            widget.onQuickAccessTap(2);
                          },
                        ),

                        CustomCard(
                          title: AppLocalizations.of(context)!.facultyAdmins,
                          description: AppLocalizations.of(
                            context,
                          )!.manageFacultyAdminAccounts,
                          iconUrl: 'assets/icons/user-group.svg',
                          iconColor: const Color(0xFFB370D4),
                          onTap: () {
                            widget.onQuickAccessTap(3);
                          },
                        ),

                        CustomCard(
                          title: AppLocalizations.of(context)!.requests,
                          description: AppLocalizations.of(
                            context,
                          )!.viewAndManageRequests,
                          iconUrl: 'assets/icons/document-chart-bar.svg',
                          iconColor: const Color(0xFFFF9F66),
                          onTap: () {
                            widget.onQuickAccessTap(4);
                          },
                        ),
                      ],
                    ),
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
