import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RequestStatsCard extends StatelessWidget {
  final String title;
  final int count;
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final bool isSmallScreen;

  const RequestStatsCard({
    super.key,
    required this.title,
    required this.count,
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    this.isSmallScreen = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: isSmallScreen ? 120 : 151,
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFCECECE)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: isSmallScreen ? 16 : 20,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF7E7E7E),
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: isSmallScreen ? 8 : 24),
                Text(
                  count.toString(),
                  style: GoogleFonts.poppins(
                    fontSize: isSmallScreen ? 14 : 16,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF061023),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 16),

          Container(
            width: isSmallScreen ? 48 : 64,
            height: isSmallScreen ? 48 : 64,
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: isSmallScreen ? 32 : 48, color: iconColor),
          ),
        ],
      ),
    );
  }
}
