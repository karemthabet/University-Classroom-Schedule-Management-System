import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class PendingRequestCard extends StatelessWidget {
  final String faculty;
  final String date;
  final int capacity;
  final String type;
  final String time;
  final String day;
  final VoidCallback onAssign;
  final VoidCallback onCancel;
  final bool isSmallScreen;

  const PendingRequestCard({
    super.key,
    required this.faculty,
    required this.date,
    required this.capacity,
    required this.type,
    required this.time,
    required this.day,
    required this.onAssign,
    required this.onCancel,
    this.isSmallScreen = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isSmallScreen ? double.infinity : 1076, // FIX: Responsive width
      height: 248,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 4,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // ORANGE LEFT BORDER - 12px wide
          Container(
            width: 12,
            height: 248,
            decoration: const BoxDecoration(
              color: Color(0xFFF54A00), // Orange color
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                bottomLeft: Radius.circular(16),
              ),
            ),
          ),
          // CONTENT AREA
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF9F9F9), // Light gray background
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
                border: Border(
                  top: BorderSide(color: Color(0xFFCECECE)),
                  right: BorderSide(color: Color(0xFFCECECE)),
                  bottom: BorderSide(color: Color(0xFFCECECE)),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            faculty,
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF061023),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          date,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF7E7E7E),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    SizedBox(
                      height: 56,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            _buildDetailItem(
                              icon: Icons.people_outline,
                              label: AppLocalizations.of(context)!.capacity1,
                              value: capacity.toString(),
                              iconSize: 40,
                            ),
                            const SizedBox(width: 102),
                            _buildDetailItem(
                              icon: Icons.door_front_door_outlined,
                              label: AppLocalizations.of(context)!.type,
                              value: type,
                              iconSize: 40,
                            ),
                            const SizedBox(width: 102),
                            _buildDetailItem(
                              icon: Icons.access_time_outlined,
                              label: AppLocalizations.of(context)!.time,
                              value: time,
                              iconSize: 40,
                            ),
                            const SizedBox(width: 102),
                            _buildDetailItem(
                              icon: Icons.calendar_today_outlined,
                              label: AppLocalizations.of(context)!.day,
                              value: day,
                              iconSize: 40,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    SizedBox(
                      width: isSmallScreen ? double.infinity : 508,
                      height: 56,
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 56,
                              decoration: BoxDecoration(
                                color: const Color(0xFF12527F),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: onAssign,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.check_circle_outline,
                                        size: 24,
                                        color: Color(0xFFF5F6F7),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        AppLocalizations.of(
                                          context,
                                        )!.assignHall,
                                        style: GoogleFonts.poppins(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xFFF5F6F7),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 16),

                          Expanded(
                            child: Container(
                              height: 56,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: const Color(0xFFCECECE),
                                ),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: onCancel,
                                  child: Center(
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
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
    required double iconSize,
  }) {
    return Row(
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
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF7E7E7E),
              ),
            ),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF061023),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
