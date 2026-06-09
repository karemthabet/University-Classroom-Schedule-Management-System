import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_cubit.dart';
import 'package:whatsapp/features/request_hall/presentation/views/widgets/edit_exam_request_dialog.dart';
import 'package:whatsapp/features/requests/data/models/exam_request_model.dart';
import 'package:whatsapp/features/requests/data/models/exam_request_status_model.dart';
import 'package:whatsapp/features/requests/data/services/request_service.dart';
import 'package:whatsapp/features/requests/presentation/views/widgets/build_loading_state_request.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class ExamRequestStatusViewBody extends StatefulWidget {
  const ExamRequestStatusViewBody({super.key});

  @override
  State<ExamRequestStatusViewBody> createState() => _ExamRequestStatusViewBodyState();
}

class _ExamRequestStatusViewBodyState extends State<ExamRequestStatusViewBody> with TickerProviderStateMixin {
  late final RequestsService _requestsService;
  late AnimationController _animationController;
  
  List<ExamRequestStatusModel> _allExamRequests = [];
  bool _isLoading = true;
  String _selectedFilter = 'all'; // all, pending, assigned, rejected

  @override
  void initState() {
    super.initState();
    _requestsService = RequestsService(getIt<ApiService>());
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    
    // Ensure first frame is drawn before loading to have context ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadRequests();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadRequests() async {
    if (!mounted) return;
    
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        _requestsService.getPendingExamRequestsForFaculty(),
        _requestsService.getApprovedExamRequestsForFaculty(),
        _requestsService.getRejectedExamRequestsForFaculty(),
      ]);

      if (mounted) {
        setState(() {
          _allExamRequests = [...results[0], ...results[1], ...results[2]];
          _isLoading = false;
        });
        _animationController.forward(from: 0);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        final l10n = AppLocalizations.of(context);
        if (l10n != null) {
          AppSnackBar.error(context, l10n.failedToLoadExamRequests);
        }
      }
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
      final success = await _requestsService.deleteAllExamRequests();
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


  int get totalRequests => _allExamRequests.length;
  int get pendingRequests => _allExamRequests.where((req) => req.status == 0).length;
  int get assignedRequests => _allExamRequests.where((req) => req.status == 1).length;
  int get rejectedRequests => _allExamRequests.where((req) => req.status == 2).length;

  List<ExamRequestStatusModel> get _currentRequests {
    switch (_selectedFilter) {
      case 'pending': return _allExamRequests.where((req) => req.status == 0).toList();
      case 'assigned': return _allExamRequests.where((req) => req.status == 1).toList();
      case 'rejected': return _allExamRequests.where((req) => req.status == 2).toList();
      default: return _allExamRequests;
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
            // ==================== PREMIUM HEADER (Same as Study Mode) ====================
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
                          child: const Icon(Icons.assignment_ind_rounded, color: Colors.white, size: 32),
                        ),
                        const SizedBox(width: 28),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.examRequestsStatus,
                              style: GoogleFonts.cairo(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white, height: 1.1),
                            ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.trackYourExamRequestsStatus,
                                style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w400, color: Colors.white.withOpacity(0.7)),
                              ),
                          ],
                        ),
                        const Spacer(),
                        if (_allExamRequests.isNotEmpty)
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
                child: _buildStatsCards(isSmallScreen, l10n),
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
                      _buildFilterChip(l10n.all, 'all', totalRequests),
                      const SizedBox(width: 12),
                      _buildFilterChip(l10n.pendingReview, 'pending', pendingRequests),
                      const SizedBox(width: 12),
                      _buildFilterChip(l10n.accepted, 'assigned', assignedRequests),
                      const SizedBox(width: 12),
                      _buildFilterChip(l10n.rejected, 'rejected', rejectedRequests),
                    ],
                  ),
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 32)),

            // ==================== CONTENT SECTION ====================
            if (_isLoading)
              SliverFillRemaining(child: buildLoadingStateRequest(context))
            else if (_allExamRequests.isEmpty || _currentRequests.isEmpty)
              SliverFillRemaining(child: _buildEmptyState())
            else
              _buildContent(),
            
            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCards(bool isSmallScreen, AppLocalizations l10n) {
    final stats = [
      {'label': l10n.total, 'count': totalRequests, 'icon': Icons.layers_rounded, 'color': const Color(0xFF12527F)},
      {'label': l10n.pendingReview, 'count': pendingRequests, 'icon': Icons.pending_actions_rounded, 'color': const Color(0xFFF59E0B)},
      {'label': l10n.accepted, 'count': assignedRequests, 'icon': Icons.check_circle_rounded, 'color': const Color(0xFF10B981)},
      {'label': l10n.rejected, 'count': rejectedRequests, 'icon': Icons.cancel_rounded, 'color': const Color(0xFFE11D48)},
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
      case 'pending': color = const Color(0xFFF59E0B); break;
      case 'assigned': color = const Color(0xFF10B981); break;
      case 'rejected': color = const Color(0xFFE11D48); break;
      default: color = const Color(0xFF12527F);
    }

    return GestureDetector(
      onTap: () {
        setState(() => _selectedFilter = value);
        _animationController.forward(from: 0);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isSelected ? color : const Color(0xFFE2E8F0), width: 1.5),
          boxShadow: isSelected ? [BoxShadow(color: color.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4))] : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: GoogleFonts.cairo(fontSize: 14, fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600, color: isSelected ? Colors.white : const Color(0xFF64748B))),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: isSelected ? Colors.white.withOpacity(0.2) : color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: Text('$count', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: isSelected ? Colors.white : color)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final request = _currentRequests[index];
            return AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return FadeTransition(
                  opacity: _animationController,
                  child: Transform.translate(
                    offset: Offset(0, 30 * (1 - _animationController.value)),
                    child: child,
                  ),
                );
              },
              child: _buildExamRequestCard(request),
            );
          },
          childCount: _currentRequests.length,
        ),
      ),
    );
  }

  Widget _buildExamRequestCard(ExamRequestStatusModel request) {
    final l10n = AppLocalizations.of(context)!;
    Color statusColor;
    String statusText;
    IconData statusIcon;

    if (request.status == 0) {
      statusColor = const Color(0xFFF59E0B);
      statusText = l10n.pendingReview;
      statusIcon = Icons.schedule_rounded;
    } else if (request.status == 1) {
      statusColor = const Color(0xFF10B981);
      statusText = l10n.accepted;
      statusIcon = Icons.check_circle_rounded;
    } else {
      statusColor = const Color(0xFFE11D48);
      statusText = l10n.rejected;
      statusIcon = Icons.cancel_rounded;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [BoxShadow(color: statusColor.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Status Indicator Bar
              Container(width: 6, color: statusColor),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Subject and Status
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(12)),
                                child: Icon(request.examType == 0 ? Icons.assignment_rounded : Icons.school_rounded, color: const Color(0xFF12527F), size: 20),
                              ),
                              const SizedBox(width: 16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(request.courseName, style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A))),
                                  Text(request.examType == 0 ? l10n.midterm : l10n.finalExam, style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF64748B))),
                                ],
                              ),
                            ],
                          ),
                          _buildStatusBadge(statusText, statusColor, statusIcon),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Column(
                        children: [
                          Row(
                            children: [
                              Expanded(child: _buildDetailItem(Icons.event_note_rounded, l10n.dayAndDate, '${request.dayName} - ${DateFormat('yyyy/MM/dd').format(request.examDate)}')),
                              Expanded(child: _buildDetailItem(Icons.access_time_filled_rounded, l10n.examPeriod, '${request.startTime} - ${request.endTime}')),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(child: _buildDetailItem(Icons.school_rounded, l10n.level, request.levelName)),
                              Expanded(child: _buildDetailItem(Icons.groups_rounded, l10n.expectedStudentCount, '${request.registeredStudentsCount} ${l10n.students}')),
                            ],
                          ),
                        ],
                      ),
                      
                      if (request.status == 1 && request.assignedHalls != null && request.assignedHalls!.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withOpacity(0.05),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFF10B981).withOpacity(0.1)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF10B981).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(Icons.meeting_room_rounded, size: 18, color: Color(0xFF10B981)),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.assignedHalls,
                                      style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w700, color: const Color(0xFF10B981)),
                                    ),
                                    Text(
                                      request.assignedHalls!.map((h) => h.hallName).join(' - '),
                                      style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      
                      // Action Buttons (Only for Pending)
                      if (request.status == 0) ...[
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            _buildActionButton(
                              onTap: () => _showDeleteConfirmDialog(request.id),
                              icon: Icons.delete_outline_rounded,
                              label: l10n.delete,
                              color: const Color(0xFFE11D48),
                            ),
                            const SizedBox(width: 12),
                            _buildActionButton(
                              onTap: () => _showEditDialog(request),
                              icon: Icons.edit_outlined,
                              label: l10n.edit,
                              color: const Color(0xFF12527F),
                            ),
                          ],
                        ),
                      ],
                      
                      if (request.status == 2 && request.rejectionReason != null) ...[
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(color: const Color(0xFFFEF2F2), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFFEE2E2))),
                          child: Row(
                            children: [
                              const Icon(Icons.info_outline_rounded, color: Color(0xFFB91C1C), size: 20),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text('${l10n.rejectionReasonLabel}${request.rejectionReason}', style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFFB91C1C))),
                              ),
                            ],
                          ),
                        ),
                      ],
                      
                      const SizedBox(height: 24),
                      const Divider(height: 1, color: Color(0xFFE2E8F0)),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.history_rounded, size: 14, color: const Color(0xFF94A3B8)),
                              const SizedBox(width: 6),
                              Text(
                                '${l10n.requestDateLabel}${DateFormat('yyyy/MM/dd').format(request.createdAt)}',

                                style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF94A3B8)),
                              ),

                            ],
                          ),
                          Text(
                            request.facultyName,
                            style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w700, color: const Color(0xFF12527F).withOpacity(0.5)),
                          ),
                        ],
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


  Widget _buildStatusBadge(String text, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withOpacity(0.2))),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 8),
          Text(text, style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: const Color(0xFF94A3B8)),
        const SizedBox(width: 8),
        Text(text, style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF1E293B))),
      ],
    );
  }

  Widget _buildActionButton({required VoidCallback onTap, required IconData icon, required String label, required Color color}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10), border: Border.all(color: color.withOpacity(0.2))),
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 8),
            Text(label, style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }

  // ========== Delete Action ==========
  Future<void> _showDeleteConfirmDialog(int requestId) async {
    final l10n = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(l10n.deleteRequest, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        content: Text(l10n.deleteRequestConfirmation, style: GoogleFonts.cairo()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel, style: GoogleFonts.cairo())),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.delete, style: GoogleFonts.cairo(color: Colors.red, fontWeight: FontWeight.bold))),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final success = await _requestsService.deleteExamRequest(requestId);
        if (success && mounted) {
          AppSnackBar.success(context, l10n.requestDeletedSuccessfully);
          _loadRequests();
        }
      } catch (e) {
        if (mounted) AppSnackBar.error(context, l10n.failedToDeleteRequest);
      }
    }
  }

  // ========== Edit Action ==========
  void _showEditDialog(ExamRequestStatusModel request) {
    final l10n = AppLocalizations.of(context)!;
    final parentContext = context; // Save page context
    showDialog(
      context: context,
      builder: (context) => BlocProvider(
        create: (context) => getIt<FacultyManagementCubit>()..fetchLevels()..fetchInstructors()..fetchDepartments(),
        child: EditExamRequestDialog(
          request: request,
          onUpdate: (updatedRequest) async {
            Navigator.pop(context); // Close dialog
            try {
              final success = await _requestsService.updateExamRequest(requestId: request.id, request: updatedRequest);
              if (success && mounted) {
                AppSnackBar.success(parentContext, l10n.requestUpdatedSuccessfully);
                _loadRequests();
              }
            } catch (e) {
              if (mounted) AppSnackBar.error(parentContext, l10n.failedToUpdateRequest);
            }
          },
        ),
      ),
    );
  }


  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 16, color: const Color(0xFF94A3B8)),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: GoogleFonts.cairo(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF94A3B8),
                ),
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                value,
                style: GoogleFonts.cairo(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E293B),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(32)),
            child: const Icon(Icons.inbox_outlined, size: 64, color: const Color(0xFF94A3B8)),
          ),
          const SizedBox(height: 24),
          Text(l10n.noRequestsCurrently, style: GoogleFonts.cairo(fontSize: 22, fontWeight: FontWeight.w800, color: const Color(0xFF1E293B))),
          Text(l10n.examRequestsWillBeShownHere, style: GoogleFonts.cairo(fontSize: 16, color: const Color(0xFF64748B))),
        ],
      ),
    );
  }
}
