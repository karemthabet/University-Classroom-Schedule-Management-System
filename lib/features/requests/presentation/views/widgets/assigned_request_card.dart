import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/features/requests/data/models/requeste_model.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class AssignedRequestCard extends StatelessWidget {
  final RequestModel request;
  final String assignedHall;
  final bool isSmallScreen;

  const AssignedRequestCard({
    super.key,
    required this.request,
    required this.assignedHall,
    this.isSmallScreen = false,
  });

  String _getReservationTypeLabel(int type, AppLocalizations l10n) {
    switch (type) {
      case 0:
        return l10n.localeName == 'ar' ? 'معمل' : 'Lab';
      case 1:
        return l10n.localeName == 'ar' ? 'محاضرة' : 'Lecture';
      case 2:
        return l10n.localeName == 'ar' ? 'إرشاد أكاديمي' : 'Academic Advising';
      case 3:
        return l10n.localeName == 'ar' ? 'جودة' : 'Quality';
      case 4:
        return l10n.localeName == 'ar' ? 'ساعات مكتبية' : 'Office Hours';
      case 5:
        return l10n.localeName == 'ar' ? 'حجز حر' : 'Free';
      case 6:
        return l10n.localeName == 'ar' ? 'أخرى' : 'Other';
      default:
        return l10n.localeName == 'ar' ? 'أخرى' : 'Other';
    }
  }

  Color _getReservationTypeColor(int type) {
    switch (type) {
      case 0:
        return const Color(0xFF0D9488);
      case 1:
        return const Color(0xFF2563EB);
      case 2:
        return const Color(0xFFEA580C);
      case 3:
        return const Color(0xFFC026D3);
      case 4:
        return const Color(0xFF16A34A);
      case 5:
        return const Color(0xFF64748B);
      case 6:
        return const Color(0xFFBE123C);
      default:
        return const Color(0xFF3B82F6);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final primaryColor = _getReservationTypeColor(request.reservationType);
    final typeLabel = _getReservationTypeLabel(request.reservationType, l10n);

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10B981).withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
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
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.school_rounded, color: Color(0xFF12527F), size: 20),
                              ),
                              const SizedBox(width: 16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    request.facultyName,
                                    style: GoogleFonts.cairo(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFF0F172A),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: primaryColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      typeLabel,
                                      style: GoogleFonts.cairo(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: primaryColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          _buildStatusBadge(context),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Course and Doctor info (if available)
                      if (request.subjectName.isNotEmpty || request.instName.isNotEmpty) ...[
                        Row(
                          children: [
                            if (request.subjectName.isNotEmpty)
                              Expanded(
                                child: _buildDetailItem(
                                  Icons.book_rounded,
                                  l10n.courseName,
                                  request.subjectName,
                                ),
                              ),
                            if (request.instName.isNotEmpty)
                              Expanded(
                                child: _buildDetailItem(
                                  Icons.person_rounded,
                                  l10n.doctorName,
                                  request.instName,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Info Grid: Day, Time, Capacity, Hall Type
                      Wrap(
                        spacing: 40,
                        runSpacing: 16,
                        children: [
                          _buildDetailItem(Icons.calendar_month_rounded, l10n.day, request.dayName),
                          _buildTimeDetailItem(Icons.access_time_filled_rounded, l10n.time, request.formattedTime),
                          _buildDetailItem(Icons.people_rounded, l10n.capacity1, l10n.studentsWithCount(request.capacity)),
                          _buildDetailItem(Icons.category_rounded, l10n.type, request.hallTypeName),
                        ],
                      ),

                      // Departments and Groups (if available)
                      if (request.departmentNames.isNotEmpty || request.groupNames.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            if (request.departmentNames.isNotEmpty)
                              Expanded(
                                child: _buildDetailItem(
                                  Icons.lan_rounded,
                                  l10n.localeName == 'ar' ? 'الأقسام' : 'Departments',
                                  request.departmentNames.join(' / '),
                                ),
                              ),
                            if (request.groupNames.isNotEmpty)
                              Expanded(
                                child: _buildDetailItem(
                                  Icons.groups_rounded,
                                  l10n.groups,
                                  request.groupNames.join(' / '),
                                ),
                              ),
                          ],
                        ),
                      ],

                      // Purpose / Notes
                      if (request.purpose.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _buildDetailItem(
                          Icons.info_outline_rounded,
                          l10n.localeName == 'ar' ? 'الغرض / ملاحظات' : 'Purpose / Notes',
                          request.purpose,
                        ),
                      ],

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
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF10B981).withOpacity(0.3),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  )
                                ],
                              ),
                              child: const Icon(Icons.meeting_room_rounded, color: Colors.white, size: 24),
                            ),
                            const SizedBox(width: 20),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.assignedHall,
                                  style: GoogleFonts.cairo(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF10B981),
                                  ),
                                ),
                                Text(
                                  assignedHall,
                                  style: GoogleFonts.cairo(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: const Color(0xFF166534),
                                  ),
                                ),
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
      decoration: BoxDecoration(
        color: const Color(0xFF10B981).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF10B981).withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 16),
          const SizedBox(width: 8),
          Text(
            AppLocalizations.of(context)!.assigned,
            style: GoogleFonts.cairo(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF059669),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, size: 16, color: const Color(0xFF94A3B8)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF94A3B8))),
              Text(value, style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimeDetailItem(IconData icon, String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, size: 16, color: const Color(0xFF94A3B8)),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF94A3B8))),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(value, style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B))),
            ),
          ],
        ),
      ],
    );
  }
}
