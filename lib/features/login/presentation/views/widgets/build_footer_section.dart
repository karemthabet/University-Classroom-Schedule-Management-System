  import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:university_hall_system/features/login/presentation/views/widgets/footer_link.dart';

Widget buildFooterSection({
    required String title,
    required List<Map<String, String>> links,
  }) {
    final baseTextStyle = GoogleFonts.poppins();
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: baseTextStyle.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 16),
          ...links
              .map((link) => footerLink(link['title']!, link['url']!))
              ,
        ],
      ),
    );
  }
