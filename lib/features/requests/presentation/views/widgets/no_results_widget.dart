import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class NoResultsWidget extends StatelessWidget {
  const NoResultsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        AppLocalizations.of(context)!.noResultFound,
        style: GoogleFonts.poppins(
          fontSize: 32,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF7E7E7E),
        ),
      ),
    );
  }
}
