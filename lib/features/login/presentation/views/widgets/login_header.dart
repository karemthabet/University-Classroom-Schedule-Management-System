import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/widgets/custom_language_switcher.dart';
import 'package:whatsapp/core/utils/routers/routes_name.dart';

class LoginHeader extends StatefulWidget {
  final VoidCallback onMenuTap;

  const LoginHeader({super.key, required this.onMenuTap});

  @override
  State<LoginHeader> createState() => _LoginHeaderState();
}

class _LoginHeaderState extends State<LoginHeader> {
  bool _isHovered = false;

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
          const SizedBox(width: 16),
          // Premium Glowing Developers Navigation Button
          MouseRegion(
            onEnter: (_) => setState(() => _isHovered = true),
            onExit: (_) => setState(() => _isHovered = false),
            child: AnimatedScale(
              scale: _isHovered ? 1.05 : 1.0,
              duration: const Duration(milliseconds: 150),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors:
                        _isHovered
                            ? [
                              const Color(0xFF2563EB),
                              const Color(0xFF7C3AED),
                            ] // Bright Blue to Purple
                            : [
                              const Color(0xFF1E3A8A).withOpacity(0.35),
                              const Color(0xFF6D28D9).withOpacity(0.2),
                            ], // Subtle Dark Blue to Violet
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color:
                        _isHovered
                            ? const Color(0xFF60A5FA)
                            : const Color(0xFF3B82F6).withOpacity(0.4),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color:
                          _isHovered
                              ? const Color(0xFF3B82F6).withOpacity(0.4)
                              : const Color(0xFF3B82F6).withOpacity(0.1),
                      blurRadius: _isHovered ? 16 : 8,
                      spreadRadius: _isHovered ? 2 : 0,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(context, Routes.developers);
                  },
                  icon: const Icon(
                    Icons.code_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  label: Text(
                    isAr ? 'فريق التطوير' : 'Developers ',
                    style: GoogleFonts.cairo(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
