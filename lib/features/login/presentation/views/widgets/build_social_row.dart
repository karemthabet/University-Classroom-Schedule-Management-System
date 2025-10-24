
  import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:university_hall_system/features/login/presentation/views/widgets/social_icon_button.dart';

Widget buildSocialRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            socialIconButton(
              icon: FontAwesomeIcons.facebook,
              url:
                  'https://www.facebook.com/share/14Sr4AV4n7r/?mibextid=wwXIfr',
            ),
            const SizedBox(width: 16),
            socialIconButton(
              icon: FontAwesomeIcons.instagram,
              url: 'https://o6u.edu.eg/default.aspx?id=70',
            ),
            const SizedBox(width: 16),
            socialIconButton(
              icon: FontAwesomeIcons.twitter,
              url: 'https://x.com/o6university?s=11&t=p4BoT-i5lgbTLZCD0F3chA',
            ),
            const SizedBox(width: 16),
            socialIconButton(
              icon: FontAwesomeIcons.linkedin,
              url: 'https://www.linkedin.com/school/october-6-university/',
            ),
          ],
        ),
        Row(
          children: [
            Image.asset('assets/images/logo.png', height: 50),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'جامعة 6 أكتوبر',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  'OCTOBER 6 UNIVERSITY',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
