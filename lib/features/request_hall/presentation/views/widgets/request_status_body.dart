import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/features/request_hall/data/request_manager.dart';
import 'statistics_cards.dart';
import 'request_card.dart';
import 'empty_state_widget.dart';

class RequestStatusBody extends StatefulWidget {
  const RequestStatusBody({super.key});

  @override
  State<RequestStatusBody> createState() => _RequestStatusBodyState();
}

class _RequestStatusBodyState extends State<RequestStatusBody> {
  String _currentFilter = 'all';

  @override
  void initState() {
    super.initState();
    RequestManager().addListener(_onRequestsChanged);
  }

  @override
  void dispose() {
    RequestManager().removeListener(_onRequestsChanged);
    super.dispose();
  }

  void _onRequestsChanged() => setState(() {});

  List<Map<String, dynamic>> get _requests => RequestManager().requests;

  List<Map<String, dynamic>> get _filteredRequests {
    switch (_currentFilter) {
      case 'pending':
        return _requests
            .where((request) => request['status'] == 'Pending')
            .toList();
      case 'assigned':
        return _requests
            .where((request) => request['status'] == 'Accepted')
            .toList();
      case 'rejected':
        return _requests
            .where((request) => request['status'] == 'Rejected')
            .toList();
      default:
        return _requests;
    }
  }

  void _onStatCardTap(String filter) => setState(() => _currentFilter = filter);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          32.ph,
          _buildStatisticsCards(),
          32.ph,
          _buildRequestList(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Request Status',
          style: AppTextStyles.titleLarge(
            context,
          ).copyWith(color: AppColors.black, fontSize: 24.sp),
        ),
        12.ph,
        Text(
          'View all hall booking requests',
          style: AppTextStyles.bodyMedium(
            context,
          ).copyWith(color: const Color(0xFF7E7E7E)),
        ),
      ],
    );
  }

  Widget _buildStatisticsCards() {
    final totalCount = _requests.length;
    final pendingCount = _requests
        .where((r) => r['status'] == 'Pending')
        .length;
    final assignedCount = _requests
        .where((r) => r['status'] == 'Accepted')
        .length;
    final rejectedCount = _requests
        .where((r) => r['status'] == 'Rejected')
        .length;

    return StatisticsCards(
      currentFilter: _currentFilter,
      totalCount: totalCount,
      pendingCount: pendingCount,
      assignedCount: assignedCount,
      rejectedCount: rejectedCount,
      onFilterChanged: _onStatCardTap,
    );
  }

  Widget _buildRequestList() {
    return _filteredRequests.isEmpty
        ? const EmptyStateWidget()
        : Column(
            children: _filteredRequests
                .map(
                  (request) => Padding(
                    padding: EdgeInsets.only(bottom: 16.h),
                    child: RequestCard(request: request),
                  ),
                )
                .toList(),
          );
  }
}
