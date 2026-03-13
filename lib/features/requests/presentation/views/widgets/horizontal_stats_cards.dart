import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class HorizontalStatsCards extends StatelessWidget {
  final bool isSmallScreen;
  final int totalRequests;
  final int pendingRequests;
  final int assignedRequests;
  final String currentFilter;
  final Function(String) onFilterChanged;

  const HorizontalStatsCards({
    super.key,
    required this.isSmallScreen,
    required this.totalRequests,
    required this.pendingRequests,
    required this.assignedRequests,
    required this.currentFilter,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 950) {
          return Column(
            children: [
              _buildClickableStatsCard(
                title: AppLocalizations.of(context)!.totalRequests,
                count: totalRequests,
                icon: Icons.document_scanner_outlined,
                iconColor: const Color(0xFF155DFC),
                backgroundColor: const Color(0xFFEFF6FF),
                isActive: currentFilter == 'all',
                onTap: () => onFilterChanged('all'),
                isSmallScreen: true,
              ),
              const SizedBox(height: 16),
              _buildClickableStatsCard(
                title: AppLocalizations.of(context)!.pending,
                count: pendingRequests,
                icon: Icons.access_time_outlined,
                iconColor: const Color(0xFFF54A00),
                backgroundColor: const Color(0xFFFFF7ED),
                isActive: currentFilter == 'pending',
                onTap: () => onFilterChanged('pending'),
                isSmallScreen: true,
              ),
              const SizedBox(height: 16),
              _buildClickableStatsCard(
                title: AppLocalizations.of(context)!.assigned,
                count: assignedRequests,
                icon: Icons.check_circle_outline,
                iconColor: const Color(0xFF00A63E),
                backgroundColor: const Color(0xFFF0FDF4),
                isActive: currentFilter == 'assigned',
                onTap: () => onFilterChanged('assigned'),
                isSmallScreen: true,
              ),
            ],
          );
        }

        return SizedBox(
          height: 151,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildClickableStatsCard(
                title: AppLocalizations.of(context)!.totalRequests,
                count: totalRequests,
                icon: Icons.document_scanner_outlined,
                iconColor: const Color(0xFF155DFC),
                backgroundColor: const Color(0xFFEFF6FF),
                isActive: currentFilter == 'all',
                onTap: () => onFilterChanged('all'),
                isSmallScreen: isSmallScreen,
              ),
              _buildClickableStatsCard(
                title: AppLocalizations.of(context)!.pending,
                count: pendingRequests,
                icon: Icons.access_time_outlined,
                iconColor: const Color(0xFFF54A00),
                backgroundColor: const Color(0xFFFFF7ED),
                isActive: currentFilter == 'pending',
                onTap: () => onFilterChanged('pending'),
                isSmallScreen: isSmallScreen,
              ),
              _buildClickableStatsCard(
                title: AppLocalizations.of(context)!.assigned,
                count: assignedRequests,
                icon: Icons.check_circle_outline,
                iconColor: const Color(0xFF00A63E),
                backgroundColor: const Color(0xFFF0FDF4),
                isActive: currentFilter == 'assigned',
                onTap: () => onFilterChanged('assigned'),
                isSmallScreen: isSmallScreen,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildClickableStatsCard({
    required String title,
    required int count,
    required IconData icon,
    required Color iconColor,
    required Color backgroundColor,
    required bool isActive,
    required VoidCallback onTap,
    required bool isSmallScreen,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: isSmallScreen ? double.infinity : 299,
        height: isSmallScreen ? 120 : 151,
        decoration: BoxDecoration(
          color: const Color(0xFFF9F9F9),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive ? iconColor : const Color(0xFFCECECE),
            width: isActive ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: isSmallScreen ? 140 : 180,
              height: isSmallScreen ? 60 : 76,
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
                  ),
                  const SizedBox(height: 8),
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
              child: Icon(
                icon,
                size: isSmallScreen ? 32 : 48,
                color: iconColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
