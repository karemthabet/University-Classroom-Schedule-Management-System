import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

Widget buildStatusBadge(BuildContext context, bool isActive) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: isActive
          ? Colors.green.withOpacity(0.1)
          : Colors.red.withOpacity(0.1),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: isActive
            ? Colors.green.withOpacity(0.3)
            : Colors.red.withOpacity(0.3),
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive ? Colors.green : Colors.red,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          isActive
              ? AppLocalizations.of(context)!.active
              : AppLocalizations.of(context)!.locked,
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: isActive ? Colors.green[700] : Colors.red[700],
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}
