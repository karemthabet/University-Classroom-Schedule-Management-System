import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/features/faculty_admin/presentation/views/widgets/delete_admin_dialog.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class FacultyAdminCard extends StatelessWidget {
  final String name;
  final String username;
  final String university;
  final bool isActive;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const FacultyAdminCard({
    super.key,
    required this.name,
    required this.username,
    required this.university,
    required this.isActive,
    required this.onEdit,
    required this.onDelete,
  });

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => DeleteAdminDialog(
        adminName: name,
        onDelete: () {
          Navigator.of(context).pop();
          onDelete();
        },
        onCancel: () => Navigator.of(context).pop(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1180,
      height: 260,
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFCECECE)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFF12527F),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.person,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    name,
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF061023),
                      height: 1.4,
                    ),
                  ),
                ],
              ),

              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFCECECE)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IconButton(
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined),
                      color: const Color(0xFF212529),
                      iconSize: 24,
                      padding: EdgeInsets.zero,
                    ),
                  ),
                  const SizedBox(width: 24),

                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFCECECE)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IconButton(
                      onPressed: () => _showDeleteDialog(context),
                      icon: const Icon(Icons.delete_outline),
                      color: const Color(0xFFD4183D),
                      iconSize: 24,
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 56),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Removed the username column completely
              _buildInfoColumn(
                icon: Icons.school_outlined,
                title: AppLocalizations.of(context)!.university,
                value: university,
              ),

              _buildStatusColumn(context),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoColumn({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 40, color: const Color(0xFF7E7E7E)),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF061023),
                height: 1.4,
              ),
            ),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF7E7E7E),
                height: 1.4,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusColumn(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFF008236) : const Color(0xFF7E7E7E),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.state,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF061023),
                height: 1.4,
              ),
            ),
            Text(
              isActive
                  ? AppLocalizations.of(context)!.active
                  : AppLocalizations.of(context)!.inactive,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF7E7E7E),
                height: 1.4,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
