import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

class NoResulstWidget extends StatelessWidget {
  const NoResulstWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final baseTextStyle = GoogleFonts.poppins();

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
           FaIcon(
            FontAwesomeIcons.usersSlash,
            size: 125,
            color: const Color.fromARGB(255, 128, 150, 167),
          ),
          const SizedBox(height: 40),
          Text(
            'No Result Found\nadd admin and try again',
            textAlign: TextAlign.center,
            style: baseTextStyle.copyWith(
              fontSize: 30,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF061023),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
