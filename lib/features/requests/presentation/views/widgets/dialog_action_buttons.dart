import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class DialogActionButtons extends StatelessWidget {
  final VoidCallback onCancel;
  final VoidCallback onAssign;
  final bool isAssignEnabled;

  const DialogActionButtons({
    super.key,
    required this.onCancel,
    required this.onAssign,
    required this.isAssignEnabled,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 394,
      height: 56,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            width: 171,
            height: 56,
            child: OutlinedButton(
              onPressed: onCancel,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFCECECE)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                AppLocalizations.of(context)!.cancel,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF061023),
                ),
              ),
            ),
          ),

          SizedBox(
            width: 171,
            height: 56,
            child: ElevatedButton(
              onPressed: isAssignEnabled ? onAssign : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF12527F),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                AppLocalizations.of(context)!.assignNotify,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFFF5F6F7),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
