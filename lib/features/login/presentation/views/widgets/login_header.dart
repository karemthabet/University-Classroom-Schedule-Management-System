import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/widgets/custom_language_switcher.dart';


class LoginHeader extends StatelessWidget {
  final VoidCallback onMenuTap;

  const LoginHeader({super.key, required this.onMenuTap});

  @override
  Widget build(BuildContext context) {
    final baseTextStyle = GoogleFonts.poppins();

    return Container(
      height: 100,
      padding: const EdgeInsets.symmetric(horizontal: 120),
      alignment: Alignment.center,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset('assets/images/logo.png', height: 65),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'جامعة 6 أكتوبر',
                style: baseTextStyle.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              Text(
                'OCTOBER 6 UNIVERSITY',
                style: baseTextStyle.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const Spacer(),
          const CustomLanguageSwitcher(),
        ],
      ),
    );
  }
}
