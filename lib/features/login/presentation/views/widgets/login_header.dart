import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/widgets/custom_language_switcher.dart';
import 'package:whatsapp/core/utils/routers/routes_name.dart';

class LoginHeader extends StatelessWidget {
  final VoidCallback onMenuTap;

  const LoginHeader({super.key, required this.onMenuTap});

  @override
  Widget build(BuildContext context) {
    final baseTextStyle = GoogleFonts.poppins();
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final screenWidth = MediaQuery.of(context).size.width;
    final paddingHorizontal = screenWidth < 800 ? 16.0 : 120.0;
    final showBrandText = screenWidth > 600;

    return Container(
      height: 100,
      padding: EdgeInsets.symmetric(horizontal: paddingHorizontal),
      alignment: Alignment.center,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset('assets/images/logo.png', height: 55),
          if (showBrandText) ...[
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'جامعة 6 أكتوبر',
                  style: baseTextStyle.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  'OCTOBER 6 UNIVERSITY',
                  style: baseTextStyle.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
          ],
          const Spacer(),
          const CustomLanguageSwitcher(),
          const SizedBox(width: 12),
          TextButton.icon(
            onPressed: () {
              Navigator.pushNamed(context, Routes.developers);
            },
            icon: const Icon(Icons.people_outline_rounded, color: Colors.white, size: 18),
            label: Text(
              isAr ? 'فريق العمل' : 'Developers',
              style: GoogleFonts.cairo(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              backgroundColor: Colors.white.withOpacity(0.08),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: const BorderSide(color: Colors.white12, width: 1),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
