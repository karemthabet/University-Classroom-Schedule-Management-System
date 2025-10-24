import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AddAdminButton extends StatelessWidget {
  final VoidCallback onPressed;

  const AddAdminButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final baseTextStyle = GoogleFonts.poppins();

    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.add, color: Colors.white),
      label: Text(
        "Add New Admin",
        style: baseTextStyle.copyWith(
          color: const Color(0xFFF5F6F7),
          fontWeight: FontWeight.w500,
          fontSize: 16,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF12527F),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
