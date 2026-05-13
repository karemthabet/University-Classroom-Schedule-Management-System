import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class AssignedRequestCard extends StatelessWidget {
  final String faculty;
  final String date;
  final int capacity;
  final String type;
  final String time;
  final String day;
  final String assignedHall;
  final bool isSmallScreen;

  const AssignedRequestCard({
    super.key,
    required this.faculty,
    required this.date,
    required this.capacity,
    required this.type,
    required this.time,
    required this.day,
    required this.assignedHall,
    this.isSmallScreen = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [BoxShadow(color: const Color(0xFF10B981).withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 6, color: const Color(0xFF10B981)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(12)),
                                child: const Icon(Icons.school_rounded, color: Color(0xFF12527F), size: 20),
                              ),
                              const SizedBox(width: 16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(faculty, style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A))),
                                  Text(AppLocalizations.of(context)!.academicLectureAccepted, style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF64748B))),
                                ],
                              ),
                            ],
                          ),
                          _buildStatusBadge(context),
                        ],
                      ),
                      const SizedBox(height: 24),
                      
                      // Info Grid
                      Wrap(
                        spacing: 40,
                        runSpacing: 16,
                        children: [
                          _buildDetailItem(Icons.calendar_month_rounded, AppLocalizations.of(context)!.day, '$day - $date'),
                          _buildDetailItem(Icons.access_time_filled_rounded, AppLocalizations.of(context)!.time, time),
                          _buildDetailItem(Icons.people_rounded, AppLocalizations.of(context)!.capacity1, AppLocalizations.of(context)!.studentsWithCount(capacity)),
                          _buildDetailItem(Icons.category_rounded, AppLocalizations.of(context)!.type, type),
                        ],
                      ),

                      const SizedBox(height: 24),
                      
                      // Result Section (Assigned Hall)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFDCFCE7), width: 1.5),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [BoxShadow(color: const Color(0xFF10B981).withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))],
                              ),
                              child: const Icon(Icons.meeting_room_rounded, color: Colors.white, size: 24),
                            ),
                            const SizedBox(width: 20),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(AppLocalizations.of(context)!.assignedHall, style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w700, color: const Color(0xFF10B981))),
                                Text(assignedHall, style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.w900, color: const Color(0xFF166534))),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(color: const Color(0xFF10B981).withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF10B981).withOpacity(0.2))),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 16),
          const SizedBox(width: 8),
          Text(AppLocalizations.of(context)!.assigned, style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w800, color: const Color(0xFF059669))),
        ],
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(10)), child: Icon(icon, size: 16, color: const Color(0xFF94A3B8))),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF94A3B8))),
            Text(value, style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B))),
          ],
        ),
      ],
    );
  }
}


