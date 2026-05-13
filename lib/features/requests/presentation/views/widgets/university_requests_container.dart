import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/features/requests/presentation/views/widgets/requests_view_body.dart';
import 'package:whatsapp/features/request_hall/presentation/views/widgets/university_exam_requests_view_body.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class UniversityRequestsContainer extends StatefulWidget {
  const UniversityRequestsContainer({super.key});

  @override
  State<UniversityRequestsContainer> createState() => _UniversityRequestsContainerState();
}

class _UniversityRequestsContainerState extends State<UniversityRequestsContainer> {
  int _selectedType = 0; // 0 for Study, 1 for Exam

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        // Selection Toggle
        Container(
          padding: const EdgeInsets.fromLTRB(40, 40, 40, 0),
          color: const Color(0xFFF8FAFC),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(child: _buildToggleButton(0, l10n.studyRequests, Icons.school_rounded)),
                Expanded(child: _buildToggleButton(1, l10n.examRequests, Icons.assignment_rounded)),
              ],
            ),
          ),
        ),
        
        // Content
        Expanded(
          child: IndexedStack(
            index: _selectedType,
            children: [
              const RequestsViewBody(),
              const UniversityExamRequestsViewBody(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildToggleButton(int index, String label, IconData icon) {
    final isSelected = _selectedType == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedType = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF12527F) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected ? [BoxShadow(color: const Color(0xFF12527F).withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))] : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? Colors.white : const Color(0xFF64748B), size: 20),
            const SizedBox(width: 10),
            Text(
              label,
              style: GoogleFonts.cairo(
                fontSize: 16,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
