import 'package:flutter/material.dart';
import 'package:whatsapp/features/requests/presentation/views/widgets/requests_stats_card.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class VerticalStatsCards extends StatelessWidget {
  final bool isSmallScreen;
  final int totalRequests;
  final int pendingRequests;
  final int assignedRequests;
  final String currentFilter;
  final Function(String) onFilterChanged;

  const VerticalStatsCards({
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
    return Column(
      children: [
        _buildStatsCard(
          title: AppLocalizations.of(context)!.totalRequests,
          count: totalRequests,
          icon: Icons.document_scanner_outlined,
          iconColor: const Color(0xFF155DFC),
          backgroundColor: const Color(0xFFEFF6FF),
          filter: 'all',
        ),
        const SizedBox(height: 16),
        _buildStatsCard(
          title: AppLocalizations.of(context)!.pending,
          count: pendingRequests,
          icon: Icons.access_time_outlined,
          iconColor: const Color(0xFFF54A00),
          backgroundColor: const Color(0xFFFFF7ED),
          filter: 'pending',
        ),
        const SizedBox(height: 16),
        _buildStatsCard(
          title: AppLocalizations.of(context)!.assigned,
          count: assignedRequests,
          icon: Icons.check_circle_outline,
          iconColor: const Color(0xFF00A63E),
          backgroundColor: const Color(0xFFF0FDF4),
          filter: 'assigned',
        ),
      ],
    );
  }

  Widget _buildStatsCard({
    required String title,
    required int count,
    required IconData icon,
    required Color iconColor,
    required Color backgroundColor,
    required String filter,
  }) {
    return GestureDetector(
      onTap: () => onFilterChanged(filter),
      child: RequestStatsCard(
        title: title,
        count: count,
        icon: icon,
        iconColor: iconColor,
        backgroundColor: backgroundColor,
        isSmallScreen: isSmallScreen,
      ),
    );
  }
}
