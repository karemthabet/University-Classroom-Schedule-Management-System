import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/errors/custom_exception.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/features/requests/data/models/requeste_model.dart';
import 'package:whatsapp/features/requests/data/models/available_hall_model.dart';
import 'package:whatsapp/features/requests/data/services/request_service.dart';
import 'package:whatsapp/features/requests/presentation/views/widgets/assigned_request_card.dart';
import 'package:whatsapp/features/requests/presentation/views/widgets/build_loading_state_request.dart';
import 'package:whatsapp/features/requests/presentation/views/widgets/clean_assign_dialog.dart';
import 'package:whatsapp/features/requests/presentation/views/widgets/pending_request_card.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class RequestsViewBody extends StatefulWidget {
  final Function(int)? onRequestCountChanged;

  const RequestsViewBody({super.key, this.onRequestCountChanged});

  @override
  State<RequestsViewBody> createState() => _RequestsViewBodyState();
}

class _RequestsViewBodyState extends State<RequestsViewBody>
    with TickerProviderStateMixin {
  late final RequestsService _requestsService;
  late AnimationController _animationController;

  List<RequestModel> _allRequests = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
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

  Future<List<AvailableHallModel>> _getAvailableHalls(int requestId) async {
    try {
      return await _requestsService.getAvailableHallsForRequest(requestId);
    } catch (e) {
      // Extract the actual error message
      String errorMessage = e.toString();

      // Remove "Exception: " prefix if exists
      if (errorMessage.startsWith('Exception: ')) {
        errorMessage = errorMessage.substring('Exception: '.length);
      }

      if (mounted) {
        AppSnackBar.error(context, errorMessage);
      }
      return [];
    }
  }

  Future<void> _loadRequests() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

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
        // Extract the actual error message
        String errorMessage = e.toString();

        // Remove "Exception: " prefix if exists
        if (errorMessage.startsWith('Exception: ')) {
          errorMessage = errorMessage.substring('Exception: '.length);
        }

        setState(() {
          _isLoading = false;
          _errorMessage = errorMessage;
        });

        AppSnackBar.error(context, errorMessage);
      }
    }
  }

  Future<void> _assignRequestWithHallId(int requestId, int hallId) async {
    try {
      print(
        '🔄 Starting _assignRequestWithHallId - requestId: $requestId, hallId: $hallId',
      );
      _showLoadingDialog();

      await _requestsService.approveRequest(
        requestId: requestId,
        hallId: hallId,
      );

      print('✅ _assignRequestWithHallId completed successfully');

      if (mounted) {
        Navigator.of(context).pop(); // Close loading dialog
        AppSnackBar.success(
          context,
          AppLocalizations.of(context)!.requestApprovedSuccessfully,
        );
        await _loadRequests();
      }
    } on CustomException catch (e) {
      print('❌ CustomException caught: ${e.message} (Status: ${e.statusCode})');

      if (mounted) {
        Navigator.of(context).pop(); // Close loading dialog
        AppSnackBar.error(
          context,
          e.message,
        ); // ✅ Show the actual error message
      }
    } on DioException catch (e) {
      print('❌ DioException caught: ${e.type}');
      print('❌ Response data: ${e.response?.data}');

      if (mounted) {
        Navigator.of(context).pop(); // Close loading dialog

        // Extract error message
        String errorMessage = AppLocalizations.of(context)!.anErrorOccurred;

        if (e.response?.data is Map<String, dynamic>) {
          final data = e.response!.data as Map<String, dynamic>;
          errorMessage =
              data['error']?.toString() ??
              data['message']?.toString() ??
              AppLocalizations.of(context)!.requestFailed;
        } else if (e.response?.data is String) {
          errorMessage = e.response!.data as String;
        } else if (e.message != null) {
          errorMessage = e.message!;
        }

        AppSnackBar.error(context, errorMessage);
      }
    } catch (e, stackTrace) {
      print('❌ Unexpected error: $e');
      print('Stack trace: $stackTrace');

      if (mounted) {
        Navigator.of(context).pop(); // Close loading dialog

        // Try to extract meaningful error message
        String errorMessage = e.toString();
        if (errorMessage.startsWith('Exception: ')) {
          errorMessage = errorMessage.substring('Exception: '.length);
        }

        AppSnackBar.error(context, errorMessage);
      }
    }
  }

  Future<void> _rejectRequest(int requestId) async {
    // إظهار dialog لكتابة سبب الرفض
    final rejectionReason = await _showRejectionReasonDialog();

    if (rejectionReason == null || rejectionReason.trim().isEmpty) {
      return;
    }

    try {
      _showLoadingDialog();

      final success = await _requestsService.rejectRequest(
        requestId,
        rejectionReason: rejectionReason,
      );

      if (mounted) Navigator.of(context).pop(); // Close loading dialog

      if (success && mounted) {
        AppSnackBar.success(
          context,
          AppLocalizations.of(context)!.requestRejectedSuccessfully,
        );
        await _loadRequests();
      }
    } catch (e) {
      if (mounted) Navigator.of(context).pop(); // Close loading dialog

      // Extract the actual error message
      String errorMessage = e.toString();

      // Remove "Exception: " prefix if exists
      if (errorMessage.startsWith('Exception: ')) {
        errorMessage = errorMessage.substring('Exception: '.length);
      }

      // Show the actual error from server
      if (mounted) {
        AppSnackBar.error(context, errorMessage);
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
      final success = await _requestsService.deleteAllRequests();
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

  Future<String?> _showRejectionReasonDialog() {
    final TextEditingController reasonController = TextEditingController();

    return showDialog<String>(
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
                Icons.info_outline_rounded,
                color: Color(0xFFEF4444),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                AppLocalizations.of(context)!.rejectionReason,
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(
                context,
              )!.pleaseProvideAReasonForRejectingThisRequ,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: const Color(0xFF64748B),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              maxLines: 4,
              maxLength: 500,
              autofocus: true,
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context)!.enterRejectionReason,
                hintStyle: GoogleFonts.inter(
                  color: const Color(0xFF94A3B8),
                  fontSize: 14,
                ),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFF2563EB),
                    width: 2,
                  ),
                ),
                counterStyle: GoogleFonts.inter(
                  fontSize: 12,
                  color: const Color(0xFF94A3B8),
                ),
              ),
              style: GoogleFonts.inter(
                fontSize: 14,
                color: const Color(0xFF0F172A),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(null),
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
            onPressed: () {
              final reason = reasonController.text.trim();
              if (reason.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      AppLocalizations.of(context)!.pleaseEnterARejectionReason,
                      style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                    ),
                    backgroundColor: const Color(0xFFEF4444),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
                return;
              }
              Navigator.of(context).pop(reason);
            },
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
              AppLocalizations.of(context)!.rejectRequest,
              style: GoogleFonts.inter(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  void _updateRequestCount() {
    widget.onRequestCountChanged?.call(pendingRequests);
  }

  int get totalRequests => _allRequests.length;
  int get pendingRequests => _allRequests.where((req) => req.isPending).length;
  int get assignedRequests =>
      _allRequests.where((req) => req.isAssigned).length;
  int get rejectedRequests =>
      _allRequests.where((req) => req.isRejected).length;

  List<RequestModel> get _currentRequests {
    switch (_selectedFilter) {
      case 'pending':
        return _allRequests.where((req) => req.isPending).toList();
      case 'assigned':
        return _allRequests.where((req) => req.isAssigned).toList();
      case 'rejected':
        return _allRequests.where((req) => req.isRejected).toList();
      default:
        return _allRequests;
    }
  }

  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black45,
      builder: (context) => Center(
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 30, offset: const Offset(0, 10)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 45,
                height: 45,
                child: CircularProgressIndicator(
                  strokeWidth: 4,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF12527F)),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                AppLocalizations.of(context)!.processing,
                style: GoogleFonts.cairo(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E293B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isSmallScreen = MediaQuery.of(context).size.width < 800;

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
                    colors: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF12527F)],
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
                        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.04)),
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
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 20, offset: const Offset(0, 8))],
                          ),
                          child: const Icon(Icons.school_rounded, color: Colors.white, size: 32),
                        ),
                        const SizedBox(width: 28),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(context)!.requests,
                              style: GoogleFonts.cairo(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white, height: 1.1),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              AppLocalizations.of(context)!.manageStudyRequestsSubtitle,
                              style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w400, color: Colors.white.withOpacity(0.7)),
                            ),
                          ],
                        ),
                        const Spacer(),
                        if (_allRequests.isNotEmpty)
                          IconButton(
                            icon: const Icon(Icons.delete_sweep_rounded, color: Color(0xFFFCA5A5)),
                            tooltip: AppLocalizations.of(context)!.deleteAllRequests,
                            onPressed: _isLoading ? null : _showDeleteAllConfirmDialog,
                          ),
                        IconButton(
                          icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                          onPressed: _isLoading ? null : _loadRequests,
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
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              sliver: _isLoading
                  ? SliverFillRemaining(child: buildLoadingStateRequest(context))
                  : _errorMessage != null
                      ? SliverFillRemaining(child: _buildErrorState())
                      : _buildContent(isSmallScreen),
            ),
            
            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCards(bool isSmallScreen) {
    final stats = [
      {'label': AppLocalizations.of(context)!.total, 'count': totalRequests, 'icon': Icons.layers_rounded, 'color': const Color(0xFF12527F)},
      {'label': AppLocalizations.of(context)!.pending, 'count': pendingRequests, 'icon': Icons.pending_actions_rounded, 'color': const Color(0xFFF59E0B)},
      {'label': AppLocalizations.of(context)!.assigned, 'count': assignedRequests, 'icon': Icons.check_circle_rounded, 'color': const Color(0xFF10B981)},
      {'label': AppLocalizations.of(context)!.rejected, 'count': rejectedRequests, 'icon': Icons.cancel_rounded, 'color': const Color(0xFFE11D48)},
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: stats.map((stat) {
        final color = stat['color'] as Color;
        return Container(
          width: isSmallScreen ? (MediaQuery.of(context).size.width - 76) / 2 : (MediaQuery.of(context).size.width - 240) / 4,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                    child: Icon(stat['icon'] as IconData, color: color, size: 20),
                  ),
                  Text('${stat['count']}', style: GoogleFonts.cairo(fontSize: 24, fontWeight: FontWeight.w900, color: const Color(0xFF1E293B))),
                ],
              ),
              const SizedBox(height: 16),
              Text(stat['label'] as String, style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFF64748B))),
            ],
          ),
        );
      }).toList(),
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

  Widget _buildErrorState() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(32),
        margin: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFFFEE2E2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: Color(0xFFEF4444),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              AppLocalizations.of(context)!.failedToLoadRequests,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage ?? AppLocalizations.of(context)!.anErrorOccurred,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: const Color(0xFF64748B),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadRequests,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(
                AppLocalizations.of(context)!.tryAgain,
                style: GoogleFonts.inter(fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(bool isSmallScreen) {
    final requests = _currentRequests;

    if (requests.isEmpty) {
      return SliverFillRemaining(child: _buildEmptyState());
    }

    return SliverPadding(
      padding: EdgeInsets.all(isSmallScreen ? 20 : 32),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          final request = requests[index];
          return FadeTransition(
            opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: Interval(
                  (index / requests.length).clamp(0.0, 1.0) * 0.3,
                  1.0,
                  curve: Curves.easeOut,
                ),
              ),
            ),
            child: SlideTransition(
              position:
                  Tween<Offset>(
                    begin: const Offset(0, 0.05),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: _animationController,
                      curve: Interval(
                        (index / requests.length).clamp(0.0, 1.0) * 0.3,
                        1.0,
                        curve: Curves.easeOut,
                      ),
                    ),
                  ),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildRequestCard(request),
              ),
            ),
          );
        }, childCount: requests.length),
      ),
    );
  }

  Widget _buildRequestCard(RequestModel request) {
    final bool isSmallScreen = MediaQuery.of(context).size.width < 800;

    if (request.isPending) {
      return PendingRequestCard(
        faculty: request.facultyName,
        date: request.purpose, // The previous design used purpose as the main title/faculty? Wait.
        // Actually, looking at the old code: request.facultyName was in the header.
        capacity: request.capacity,
        type: request.hallTypeName,
        time: request.formattedTime,
        day: request.dayName,
        onAssign: () => _showAssignDialog(request),
        onCancel: () => _rejectRequest(request.id),
        isSmallScreen: isSmallScreen,
      );
    } else if (request.isAssigned) {
      return AssignedRequestCard(
        faculty: request.facultyName,
        date: request.purpose,
        capacity: request.capacity,
        type: request.hallTypeName,
        time: request.formattedTime,
        day: request.dayName,
        assignedHall: 'Hall ${request.assignedHallNumber ?? 'N/A'}',
        isSmallScreen: isSmallScreen,
      );
    }

    // Default/Rejected case (Existing logic for now)
    Color statusColor = const Color(0xFFE11D48);
    String statusText = AppLocalizations.of(context)!.rejected;
    IconData statusIcon = Icons.cancel_rounded;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Icon(statusIcon, size: 18, color: statusColor),
                const SizedBox(width: 10),
                Text(
                  statusText,
                  style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w800, color: statusColor),
                ),
                const Spacer(),
                Text(
                  request.facultyName,
                  style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  request.purpose,
                  style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A)),
                ),
                const SizedBox(height: 12),
                if (request.isRejected && request.rejectionReason != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFF1F5F9)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline_rounded, color: Color(0xFF64748B), size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            request.rejectionReason!,
                            style: GoogleFonts.cairo(fontSize: 14, color: const Color(0xFF64748B)),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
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
        subtitle = AppLocalizations.of(
          context,
        )!.yourPendingRequestsWillAppearHere;
        break;
      case 'assigned':
        icon = Icons.check_circle_outline;
        title = AppLocalizations.of(context)!.noAssignedRequests;
        subtitle = AppLocalizations.of(
          context,
        )!.yourApprovedRequestsWillShowHere;
        break;
      case 'rejected':
        icon = Icons.cancel_outlined;
        title = AppLocalizations.of(context)!.noRejectedRequests;
        subtitle = AppLocalizations.of(context)!.rejectedRequestsWillAppearHere;
        break;
      default:
        icon = Icons.inbox_outlined;
        title = AppLocalizations.of(context)!.noRequestsYet;
        subtitle = AppLocalizations.of(
          context,
        )!.createYourFirstHallBookingRequest;
    }

    return SingleChildScrollView(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 24.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20.0),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF1F5F9),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      size: 48.0,
                      color: const Color(0xFF94A3B8),
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 18.0,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 14.0,
                      color: const Color(0xFF64748B),
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            text,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }

  void _showAssignDialog(RequestModel request) async {
    _showLoadingDialog();
    final availableHalls = await _getAvailableHalls(request.id);
    if (mounted) Navigator.of(context).pop();
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => CleanAssignDialog(
        request: request,
        availableHalls: availableHalls,
        onAssign: (hallId) {
          Navigator.of(context).pop();
          _assignRequestWithHallId(request.id, hallId);
        },
      ),
    );
  }
}
