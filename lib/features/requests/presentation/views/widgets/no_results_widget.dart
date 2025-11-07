import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NoResultsWidget extends StatelessWidget {
  const NoResultsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'No Result Found',
        style: GoogleFonts.poppins(
          fontSize: 32,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF7E7E7E),
        ),
      ),
    );
  }
}
