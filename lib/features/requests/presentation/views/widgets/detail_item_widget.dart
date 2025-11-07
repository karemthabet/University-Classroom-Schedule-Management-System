import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DetailItemWidget extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final double iconSize;
  final double labelSize;
  final double valueSize;

  const DetailItemWidget({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.iconSize,
    required this.labelSize,
    required this.valueSize,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: iconSize, color: const Color(0xFF7E7E7E)),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: labelSize,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF7E7E7E),
                height: 1.375,
              ),
            ),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: valueSize,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF061023),
                height: 1.375,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
