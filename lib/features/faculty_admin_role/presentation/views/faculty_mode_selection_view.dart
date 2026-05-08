import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/utils/constants/app_constants.dart';
import 'package:whatsapp/core/utils/routers/routes_name.dart';
import 'package:whatsapp/l10n/app_localizations.dart';
import 'package:whatsapp/core/helper/extensions.dart';

class FacultyModeSelectionView extends StatelessWidget {
  const FacultyModeSelectionView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF0F172A),
                  Color(0xFF1E293B),
                  Color(0xFF12527F),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          
          // Decorative Circles
          Positioned(
            top: -100.h,
            right: -100.w,
            child: Container(
              width: 400.r,
              height: 400.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.03),
              ),
            ),
          ),
          Positioned(
            bottom: -150.h,
            left: -150.w,
            child: Container(
              width: 500.r,
              height: 500.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.02),
              ),
            ),
          ),

          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo
                Image.asset(
                  'assets/images/logo.png',
                  height: 120.h,
                  width: 120.h,
                  fit: BoxFit.contain,
                ),
                30.h.ph,
                Text(
                  l10n.october6University,
                  style: GoogleFonts.cairo(
                    fontSize: 28.sp,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                10.h.ph,
                Text(
                  l10n.selectWorkSystem,
                  style: GoogleFonts.cairo(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w400,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
                60.h.ph,
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildModeCard(
                      context,
                      title: l10n.academicMode,
                      subtitle: l10n.academicModeSubtitle,
                      icon: Icons.school_rounded,
                      color: const Color(0xFF10B981),
                      mode: AppConstants.studyMode,
                    ),
                    40.w.pw,
                    _buildModeCard(
                      context,
                      title: l10n.examMode,
                      subtitle: l10n.examModeSubtitle,
                      icon: Icons.assignment_rounded,
                      color: const Color(0xFFF59E0B),
                      mode: AppConstants.examMode,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String mode,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          GetStoragePrefs.write(AppConstants.facultyMode, mode);
          Navigator.pushReplacementNamed(context, Routes.mainLayoutFacultyAdmin);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 320.w,
          padding: EdgeInsets.all(40.r),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(32.r),
            border: Border.all(color: Colors.white.withOpacity(0.1), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(24.r),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: color.withOpacity(0.3), width: 2),
                ),
                child: Icon(icon, color: color, size: 48.sp),
              ),
              32.h.ph,
              Text(
                title,
                style: GoogleFonts.cairo(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              16.h.ph,
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white.withOpacity(0.5),
                  height: 1.4,
                ),
              ),
              40.h.ph,
              Container(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Text(
                  AppLocalizations.of(context)!.enterSystem,
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    fontSize: 14.sp,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

