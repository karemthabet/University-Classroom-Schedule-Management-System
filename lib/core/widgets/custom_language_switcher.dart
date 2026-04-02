import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/my_app.dart';

class CustomLanguageSwitcher extends StatelessWidget {
  const CustomLanguageSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final currentLocale = Localizations.localeOf(context);
    final isArabic = currentLocale.languageCode == 'ar';

    // Premium UI Design System
    const double width = 160.0; 
    const double height = 50.0;
    const primaryActiveBlue = Color(0xFF1B4E7A);
    const indicatorColor = Colors.white;

    return Directionality(
      textDirection: TextDirection.ltr, 
      child: Container(
        width: width.w,
        height: height.h,
        padding: EdgeInsets.all(6.r),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(25.r),
          border: Border.all(
            color: Colors.white.withOpacity(0.2),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Slide indicator (Pill) with Glow
            AnimatedAlign(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutBack,
              alignment: isArabic ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: (width.w / 2) - 10.r,
                height: double.infinity,
                decoration: BoxDecoration(
                  color: indicatorColor,
                  borderRadius: BorderRadius.circular(20.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 0),
                    ),
                  ],
                ),
              ),
            ),
            
            // Labels with Icons
            Row(
              children: [
                _buildOption(
                  context,
                  label: 'En',
                  icon: Icons.language_rounded,
                  isSelected: !isArabic,
                  onTap: () => _updateLocale(context, const Locale('en')),
                  activeColor: primaryActiveBlue,
                  inactiveColor: Colors.white,
                ),
                _buildOption(
                  context,
                  label: 'Ar',
                  icon: Icons.language_rounded,
                  isSelected: isArabic,
                  onTap: () => _updateLocale(context, const Locale('ar')),
                  activeColor: primaryActiveBlue,
                  inactiveColor: Colors.white,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(
    BuildContext context, {
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    required Color activeColor,
    required Color inactiveColor,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isSelected) 
              Icon(icon, size: 14.sp, color: activeColor),
            if (isSelected) 
              SizedBox(width: 4.w),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 300),
              style: GoogleFonts.outfit(
                fontSize: 15.sp,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? activeColor : inactiveColor,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }

  void _updateLocale(BuildContext context, Locale locale) {
    if (Localizations.localeOf(context).languageCode != locale.languageCode) {
      MyApp.setLocale(context, locale);
    }
  }
}
