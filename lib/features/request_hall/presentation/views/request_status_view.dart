// lib/features/requests/presentation/views/widgets/faculty_requests_view_body.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/core/utils/constants/app_constants.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_cubit.dart';
import 'package:whatsapp/features/request_hall/data/models/hall_request_model.dart';
import 'package:whatsapp/features/request_hall/presentation/views/widgets/edit_request_dialog.dart';
import 'package:whatsapp/features/requests/data/models/requeste_model.dart';
import 'package:whatsapp/features/requests/data/services/request_service.dart';
import 'package:whatsapp/features/requests/presentation/views/widgets/build_loading_state_request.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class RequestStausViewBody extends StatefulWidget {
  final Function(int)? onRequestCountChanged;

  const RequestStausViewBody({super.key, this.onRequestCountChanged});

  @override
  State<RequestStausViewBody> createState() => _RequestStausViewBodyState();
}

class _RequestStausViewBodyState extends State<RequestStausViewBody>
    with TickerProviderStateMixin {
  late final RequestsService _requestsService;
  late AnimationController _animationController;
  late String _mode;

  List<RequestModel> _allRequests = [];
  bool _isLoading = true;

  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    _mode = GetStoragePrefs.read<String>(AppConstants.facultyMode) ?? AppConstants.studyMode;
    _requestsService = RequestsService(getIt<ApiService>());
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _loadRequests();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadRequests() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final requests = await _requestsService.getAllRequests();

      if (mounted) {
        setState(() {
          _allRequests = requests;
          _isLoading = false;
        });
        _updateRequestCount();
        _animationController.forward(from: 0);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _allRequests = [];
          _isLoading = false;
        });
        _updateRequestCount();
        // Only show error for REAL errors, not 404
        AppSnackBar.error(
          context,
          AppLocalizations.of(context)!.failedToLoadRequests,
        );
      }
    }
  }

  Future<void> _showDeleteAllConfirmDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.all(24),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.warning_amber_rounded,
                color: Color(0xFFEF4444),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                l10n.deleteAllRequests,
                style: GoogleFonts.cairo(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ),
          ],
        ),
        content: Text(
          l10n.areYouSureYouWantToDeleteAllRequests,
          style: GoogleFonts.cairo(
            fontSize: 14,
            color: const Color(0xFF64748B),
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: Text(
              l10n.cancel,
              style: GoogleFonts.cairo(
                color: const Color(0xFF64748B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              elevation: 0,
            ),
            child: Text(
              l10n.delete,
              style: GoogleFonts.cairo(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _deleteAllRequests();
    }
  }

  Future<void> _deleteAllRequests() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      _showLoadingDialog();
      bool success;
      if (_mode == AppConstants.examMode) {
        success = await _requestsService.deleteAllExamRequests();
      } else {
        success = await _requestsService.deleteAllRequests();
      }
      if (mounted) Navigator.of(context).pop();

      if (success && mounted) {
        AppSnackBar.success(
          context,
          l10n.allRequestsDeletedSuccessfully,
        );
        await _loadRequests();
      }
    } catch (e) {
      if (mounted) Navigator.of(context).pop();
      String errorMessage = e.toString();
      if (errorMessage.startsWith('Exception: ')) {
        errorMessage = errorMessage.substring('Exception: '.length);
      }
      if (mounted) {
        AppSnackBar.error(context, errorMessage);
      }
    }
  }

  // ========== Delete Request ==========
  Future<void> _showDeleteConfirmDialog(int requestId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.all(24),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                color: Color(0xFFEF4444),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                AppLocalizations.of(context)!.deleteRequest,
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ),
          ],
        ),
        content: Text(
          AppLocalizations.of(context)!.areYouSureYouWantToDeleteThisRequest,
          style: GoogleFonts.inter(
            fontSize: 14,
            color: const Color(0xFF64748B),
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: Text(
              AppLocalizations.of(context)!.cancel,
              style: GoogleFonts.inter(
                color: const Color(0xFF64748B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              elevation: 0,
            ),
            child: Text(
              AppLocalizations.of(context)!.delete,
              style: GoogleFonts.inter(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _deleteRequest(requestId);
    }
  }

  Future<void> _deleteRequest(int requestId) async {
    try {
      _showLoadingDialog();
      final success = await _requestsService.deleteRequest(requestId);
      if (mounted) Navigator.of(context).pop();

      if (success) {
        AppSnackBar.success(
          context,
          AppLocalizations.of(context)!.requestDeletedSuccessfully,
        );
        await _loadRequests();
      }
    } catch (e) {
      if (mounted) Navigator.of(context).pop();
      String errorMessage = e.toString();
      if (errorMessage.startsWith('Exception: ')) {
        errorMessage = errorMessage.substring('Exception: '.length);
      }
      AppSnackBar.error(context, errorMessage);
    }
  }

  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black26,
      builder: (context) => Center(
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2563EB)),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                AppLocalizations.of(context)!.processing,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1E293B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ========== Edit Request ==========
  Future<void> _showEditDialog(RequestModel request) async {
    _showLoadingDialog();

    try {
      final hallTypes = await _requestsService.getAllTypes();
      final days = await _requestsService.getAllDays();
      final slots = await _requestsService.getAllSlots();

      if (mounted) Navigator.of(context).pop();
      if (!mounted) return;

      showDialog(
        context: context,
        builder: (context) => BlocProvider(
          create: (context) => getIt<FacultyManagementCubit>()..fetchLevels()..fetchInstructors()..fetchDepartments(),
          child: EditRequestDialog(
            request: request,
            hallTypes: hallTypes,
            days: days,
            timeSlots: slots,
            onUpdate: (updatedRequest) async {
              Navigator.of(context).pop();
              await _updateRequest(request.id, updatedRequest);
            },
          ),
        ),
      );
    } catch (e) {
      if (mounted) Navigator.of(context).pop();
      AppSnackBar.error(
        context,
        AppLocalizations.of(context)!.failedToLoadDataForEditing,
      );
    }
  }

  Future<void> _updateRequest(
    int requestId,
    HallRequestModel request,
  ) async {
    try {
      _showLoadingDialog();
      final success = await _requestsService.updateRequest(
        requestId: requestId,
        request: request,
      );

      if (mounted) Navigator.of(context).pop();

      if (success) {
        AppSnackBar.success(
          context,
          AppLocalizations.of(context)!.requestUpdatedSuccessfully,
        );
        await _loadRequests();
      }
    } catch (e) {
      if (mounted) Navigator.of(context).pop();
      AppSnackBar.error(
        context,
        AppLocalizations.of(context)!.failedToUpdateRequest,
      );
    }
  }
void _updateRequestCount() {
    widget.onRequestCountChanged?.call(pendingRequests);
  }

  int get totalRequests => _filteredModeRequests.length;
  int get pendingRequests => _filteredModeRequests.where((req) => req.isPending).length;
  int get assignedRequests =>
      _filteredModeRequests.where((req) => req.isAssigned).length;
  int get rejectedRequests =>
      _filteredModeRequests.where((req) => req.isRejected).length;

  List<RequestModel> get _filteredModeRequests {
    if (_mode == AppConstants.examMode) {
      return _allRequests.where((req) => req.reservationType == 3 || req.reservationType == 4).toList();
    } else {
      return _allRequests.where((req) => req.reservationType == 0 || req.reservationType == 1).toList();
    }
  }

  List<RequestModel> get _currentRequests {
    final base = _filteredModeRequests;
    switch (_selectedFilter) {
      case 'pending':
        return base.where((req) => req.isPending).toList();
      case 'assigned':
        return base.where((req) => req.isAssigned).toList();
      case 'rejected':
        return base.where((req) => req.isRejected).toList();
      default:
        return base;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 800;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: RefreshIndicator(
        onRefresh: _loadRequests,
        color: const Color(0xFF12527F),
        child: CustomScrollView(
          slivers: [
            // ==================== PREMIUM HEADER ====================
            SliverToBoxAdapter(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(40, 80, 40, 50),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF0F172A),
                      Color(0xFF1E293B),
                      Color(0xFF12527F),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      top: -60,
                      right: -40,
                      child: Container(
                        width: 220,
                        height: 220,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.04),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: Colors.white24, width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.assignment_ind_rounded,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 28),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _mode == AppConstants.examMode ? l10n.examRequestStatus : l10n.myRequests,
                              style: GoogleFonts.cairo(
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                height: 1.1,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _mode == AppConstants.examMode 
                                  ? l10n.trackExamRequests
                                  : l10n.trackYourHallBookingRequests,
                              style: GoogleFonts.cairo(
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                color: Colors.white.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        if (_filteredModeRequests.isNotEmpty) ...[
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.white10),
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.delete_sweep_rounded, color: Color(0xFFFCA5A5)),
                              tooltip: AppLocalizations.of(context)!.deleteAllRequests,
                              onPressed: _isLoading ? null : _showDeleteAllConfirmDialog,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white10),
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                            onPressed: _isLoading ? null : _loadRequests,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ==================== STATS SECTION ====================
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.all(32),
                child: _buildStatsCards(isSmallScreen),
              ),
            ),

            // ==================== FILTER SECTION ====================
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: [
                      _buildFilterChip(AppLocalizations.of(context)!.all, 'all', totalRequests),
                      const SizedBox(width: 12),
                      _buildFilterChip(AppLocalizations.of(context)!.pending, 'pending', pendingRequests),
                      const SizedBox(width: 12),
                      _buildFilterChip(AppLocalizations.of(context)!.assigned, 'assigned', assignedRequests),
                      const SizedBox(width: 12),
                      _buildFilterChip(AppLocalizations.of(context)!.rejected, 'rejected', rejectedRequests),
                    ],
                  ),
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 32)),

            // ==================== CONTENT SECTION ====================
            if (_isLoading)
              SliverFillRemaining(child: buildLoadingStateRequest(context))
            else if (_allRequests.isEmpty)
              SliverFillRemaining(child: _buildEmptyState())
            else if (_currentRequests.isEmpty)
              SliverFillRemaining(child: _buildEmptyState())
            else
              _buildContent(isSmallScreen),
            
            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCards(bool isSmallScreen) {
    final stats = [
      {
        'label': AppLocalizations.of(context)!.total,
        'count': totalRequests,
        'icon': Icons.layers_rounded,
        'color': const Color(0xFF12527F),
      },
      {
        'label': AppLocalizations.of(context)!.pending,
        'count': pendingRequests,
        'icon': Icons.pending_actions_rounded,
        'color': const Color(0xFFF59E0B),
      },
      {
        'label': AppLocalizations.of(context)!.assigned,
        'count': assignedRequests,
        'icon': Icons.check_circle_rounded,
        'color': const Color(0xFF10B981),
      },
      {
        'label': AppLocalizations.of(context)!.rejected,
        'count': rejectedRequests,
        'icon': Icons.cancel_rounded,
        'color': const Color(0xFFE11D48),
      },
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final double cardWidth = (constraints.maxWidth - (isSmallScreen ? 12 : 36)) / (isSmallScreen ? 2 : 4);
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: stats.map((stat) {
            final color = stat['color'] as Color;
            return Container(
              width: cardWidth,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(stat['icon'] as IconData, color: color, size: 20),
                      ),
                      Text(
                        '${stat['count']}',
                        style: GoogleFonts.cairo(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    stat['label'] as String,
                    style: GoogleFonts.cairo(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildFilterChip(String label, String value, int count) {
    final isSelected = _selectedFilter == value;
    Color color;

    switch (value) {
      case 'pending':
        color = const Color(0xFFF59E0B);
        break;
      case 'assigned':
        color = const Color(0xFF10B981);
        break;
      case 'rejected':
        color = const Color(0xFFE11D48);
        break;
      default:
        color = const Color(0xFF12527F);
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = value;
        });
        _animationController.forward(from: 0);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? color : const Color(0xFFE2E8F0),
            width: 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: GoogleFonts.cairo(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF64748B),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withOpacity(0.2)
                    : color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$count',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    IconData icon;
    String title;
    String subtitle;

    switch (_selectedFilter) {
      case 'pending':
        icon = Icons.pending_actions_outlined;
        title = AppLocalizations.of(context)!.noPendingRequests;
        subtitle = AppLocalizations.of(context)!.yourPendingRequestsWillAppearHere;
        break;
      case 'assigned':
        icon = Icons.check_circle_outline;
        title = AppLocalizations.of(context)!.noAssignedRequests;
        subtitle = AppLocalizations.of(context)!.yourApprovedRequestsWillShowHere;
        break;
      case 'rejected':
        icon = Icons.cancel_outlined;
        title = AppLocalizations.of(context)!.noRejectedRequests;
        subtitle = AppLocalizations.of(context)!.rejectedRequestsWillAppearHere;
        break;
      default:
        icon = Icons.inbox_outlined;
        title = AppLocalizations.of(context)!.noRequestsYet;
        subtitle = AppLocalizations.of(context)!.createYourFirstHallBookingRequest;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(32),
            ),
            child: Icon(icon, size: 64, color: const Color(0xFF94A3B8)),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: GoogleFonts.cairo(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              subtitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF64748B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(bool isSmallScreen) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final request = _currentRequests[index];
            return AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                final delay = (index * 0.1).clamp(0.0, 1.0);
                final animation = CurvedAnimation(
                  parent: _animationController,
                  curve: Interval(delay, 1.0, curve: Curves.easeOutQuart),
                );
                return FadeTransition(
                  opacity: animation,
                  child: Transform.translate(
                    offset: Offset(0, 30 * (1 - animation.value)),
                    child: child,
                  ),
                );
              },
              child: _buildRequestCard(request),
            );
          },
          childCount: _currentRequests.length,
        ),
      ),
    );
  }

  Widget _buildRequestCard(RequestModel request) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    if (request.isPending) {
      statusColor = const Color(0xFFF59E0B);
      statusText = AppLocalizations.of(context)!.pendingReview;
      statusIcon = Icons.schedule_rounded;
    } else if (request.isAssigned) {
      statusColor = const Color(0xFF10B981);
      statusText = AppLocalizations.of(context)!.approved;
      statusIcon = Icons.check_circle_rounded;
    } else {
      statusColor = const Color(0xFFE11D48);
      statusText = AppLocalizations.of(context)!.rejected;
      statusIcon = Icons.cancel_rounded;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: statusColor.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Status Indicator Strip
              Container(
                width: 10,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [statusColor, statusColor.withOpacity(0.7)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Status & Date
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: statusColor.withOpacity(0.2)),
                            ),
                            child: Row(
                              children: [
                                Icon(statusIcon, size: 14, color: statusColor),
                                const SizedBox(width: 6),
                                Text(
                                  statusText,
                                  style: GoogleFonts.cairo(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: statusColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          Text(
                            request.formattedDate,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF94A3B8),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Purpose Title
                      Text(
                        request.purpose,
                        style: GoogleFonts.cairo(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFF0F172A),
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        request.facultyName,
                        style: GoogleFonts.cairo(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Info Grid
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          _buildInfoChip(Icons.calendar_today_rounded, request.dayName, const Color(0xFF3B82F6)),
                          _buildInfoChip(Icons.access_time_rounded, request.formattedTime, const Color(0xFF06B6D4)),
                          _buildInfoChip(Icons.category_rounded, request.hallTypeName, const Color(0xFFEC4899)),
                          _buildInfoChip(Icons.people_rounded, '${request.capacity}', const Color(0xFF10B981)),
                        ],
                      ),

                      // Results: Assigned Hall
                      if (request.isAssigned) ...[
                        const SizedBox(height: 24),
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
                                    ),
                                  ],
                                ),
                                child: const Icon(Icons.meeting_room_rounded, color: Colors.white, size: 24),
                              ),
                              const SizedBox(width: 20),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppLocalizations.of(context)!.assignedHall,
                                    style: GoogleFonts.cairo(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF10B981),
                                    ),
                                  ),
                                  Text(
                                    'Hall ${request.assignedHallNumber ?? "N/A"}',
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

                      // Rejection Reason
                      if (request.isRejected && request.rejectionReason != null) ...[
                        const SizedBox(height: 24),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFFEE2E2), width: 1.5),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.info_outline_rounded, color: Color(0xFFE11D48), size: 18),
                                  const SizedBox(width: 8),
                                  Text(
                                    AppLocalizations.of(context)!.rejectionReason,
                                    style: GoogleFonts.cairo(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFFE11D48),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                request.rejectionReason!,
                                style: GoogleFonts.cairo(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF991B1B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      // Actions for Pending
                      if (request.isPending) ...[
                        const SizedBox(height: 32),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _showDeleteConfirmDialog(request.id),
                                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                                label: Text(
                                  AppLocalizations.of(context)!.delete,
                                  style: GoogleFonts.cairo(fontWeight: FontWeight.w800),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFFE11D48),
                                  side: const BorderSide(color: Color(0xFFE11D48), width: 1.5),
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: ElevatedButton.icon(
                                onPressed: () => _showEditDialog(request),
                                icon: const Icon(Icons.edit_rounded, size: 18),
                                label: Text(
                                  AppLocalizations.of(context)!.editRequest,
                                  style: GoogleFonts.cairo(fontWeight: FontWeight.w800),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF12527F),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                  elevation: 0,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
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

  Widget _buildInfoChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 10),
          Text(
            text,
            style: GoogleFonts.cairo(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF1E293B),
            ),
          ),
        ],
      ),
    );
  }
}
