import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/features/requests/data/models/exam_request_status_model.dart';
import 'package:whatsapp/features/requests/data/services/request_service.dart';
import 'package:whatsapp/features/requests/presentation/views/widgets/build_loading_state_request.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class UniversityExamRequestsViewBody extends StatefulWidget {
  const UniversityExamRequestsViewBody({super.key});

  @override
  State<UniversityExamRequestsViewBody> createState() => _UniversityExamRequestsViewBodyState();
}

class _UniversityExamRequestsViewBodyState extends State<UniversityExamRequestsViewBody> with TickerProviderStateMixin {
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
    _loadRequests();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadRequests() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        _requestsService.getAllExamRequests(),
        _requestsService.getPendingExamRequests(),
        _requestsService.getApprovedExamRequests(),
        _requestsService.getRejectedExamRequests(),
      ]);

      if (mounted) {
        setState(() {
          _allExamRequests = results[0];
          // We can use the other lists if we want separate counts, 
          // or just filter from the all list. Since the API provides specific lists, 
          // let's use the first one as total and the rest for specific counts if needed.
          // But actually _currentRequests filters from _allExamRequests.
          _isLoading = false;
        });
        _animationController.forward(from: 0);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        AppSnackBar.error(context, 'فشل في تحميل طلبات الامتحانات');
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
    final isSmallScreen = MediaQuery.of(context).size.width < 800;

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
                          child: const Icon(Icons.assignment_rounded, color: Colors.white, size: 32),
                        ),
                        const SizedBox(width: 28),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'طلبات الامتحانات',
                              style: GoogleFonts.cairo(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white, height: 1.1),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'إدارة ومراجعة طلبات حجز القاعات للامتحانات',
                              style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w400, color: Colors.white.withOpacity(0.7)),
                            ),
                          ],
                        ),
                        const Spacer(),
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

            // Header Info
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.all(32),
                child: _buildStatsCards(isSmallScreen),
              ),
            ),


            // Filter Chips
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: [
                      _buildFilterChip('الكل', 'all', totalRequests),
                      const SizedBox(width: 12),
                      _buildFilterChip('قيد المراجعة', 'pending', pendingRequests),
                      const SizedBox(width: 12),
                      _buildFilterChip('تم القبول', 'assigned', assignedRequests),
                      const SizedBox(width: 12),
                      _buildFilterChip('مرفوض', 'rejected', rejectedRequests),
                    ],
                  ),
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 32)),

            // Content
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

  Widget _buildStatsCards(bool isSmallScreen) {
    final stats = [
      {'label': 'الإجمالي', 'count': totalRequests, 'icon': Icons.layers_rounded, 'color': const Color(0xFF12527F)},
      {'label': 'قيد المراجعة', 'count': pendingRequests, 'icon': Icons.pending_actions_rounded, 'color': const Color(0xFFF59E0B)},
      {'label': 'تم القبول', 'count': assignedRequests, 'icon': Icons.check_circle_rounded, 'color': const Color(0xFF10B981)},
      {'label': 'المرفوضة', 'count': rejectedRequests, 'icon': Icons.cancel_rounded, 'color': const Color(0xFFE11D48)},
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
      padding: const EdgeInsets.symmetric(horizontal: 32),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final request = _currentRequests[index];
            return _buildExamRequestCard(request);
          },
          childCount: _currentRequests.length,
        ),
      ),
    );
  }

  Widget _buildExamRequestCard(ExamRequestStatusModel request) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    if (request.status == 0) {
      statusColor = const Color(0xFFF59E0B);
      statusText = 'قيد المراجعة';
      statusIcon = Icons.schedule_rounded;
    } else if (request.status == 1) {
      statusColor = const Color(0xFF10B981);
      statusText = 'تم القبول';
      statusIcon = Icons.check_circle_rounded;
    } else {
      statusColor = const Color(0xFFE11D48);
      statusText = 'مرفوض';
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
              Container(width: 6, color: statusColor),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                                  Text('${request.facultyName} - ${request.userName}', style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF64748B))),
                                ],
                              ),
                            ],
                          ),
                          _buildStatusBadge(statusText, statusColor, statusIcon),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Wrap(
                        spacing: 40,
                        runSpacing: 16,
                        children: [
                          _buildDetailItem(Icons.calendar_month_rounded, 'اليوم والتاريخ', '${request.dayName} - ${DateFormat('yyyy/MM/dd').format(request.examDate)}'),
                          _buildDetailItem(Icons.access_time_filled_rounded, 'الفترة', '${request.startTime} - ${request.endTime}'),
                          _buildDetailItem(Icons.layers_rounded, 'المستوى', request.levelName),
                          _buildDetailItem(Icons.groups_rounded, 'الطلاب', '${request.registeredStudentsCount} طالب'),
                        ],
                      ),
                      
                      const SizedBox(height: 24),
                      const Divider(height: 1),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Icon(Icons.history_rounded, size: 14, color: const Color(0xFF94A3B8)),
                          const SizedBox(width: 6),
                          Text(
                            'تاريخ الطلب: ${DateFormat('yyyy/MM/dd').format(request.createdAt)}',
                            style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF94A3B8)),
                          ),
                          const Spacer(),
                          if (request.status == 0) ...[
                            _buildActionButton(
                              label: 'تعيين قاعة',
                              icon: Icons.check_circle_rounded,
                              color: const Color(0xFF12527F),
                              onPressed: () => _showMultiSelectHallDialog(request.id),
                            ),
                            const SizedBox(width: 8),
                            _buildActionButton(
                              label: 'رفض',
                              icon: Icons.cancel_rounded,
                              color: const Color(0xFFE11D48),
                              onPressed: () => _showRejectExamDialog(request.id),
                            ),
                          ],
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

  Widget _buildActionButton({required String label, required IconData icon, required Color color, required VoidCallback onPressed}) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 14),
      label: Text(label, style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w800)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _showRejectExamDialog(int requestId) async {
    final TextEditingController reasonController = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('سبب الرفض', style: GoogleFonts.cairo(fontWeight: FontWeight.w800)),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(hintText: 'اكتب سبب الرفض هنا...'),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('إلغاء', style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontWeight: FontWeight.w700)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, reasonController.text),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE11D48),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('تأكيد الرفض', style: GoogleFonts.cairo(fontWeight: FontWeight.w800, color: Colors.white)),
          ),
        ],
      ),
    );


    if (reason != null && reason.trim().isNotEmpty) {
      try {
        await _requestsService.rejectExamRequest(requestId: requestId, reason: reason);
        AppSnackBar.success(context, 'تم رفض الطلب بنجاح');
        _loadRequests();
      } catch (e) {
        AppSnackBar.error(context, e.toString());
      }
    }
  }

  Future<void> _showMultiSelectHallDialog(int requestId) async {
    List<Map<String, dynamic>> availableHalls = [];
    List<int> selectedHallIds = [];
    bool isLoadingHalls = true;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          if (isLoadingHalls) {
            _requestsService.getAvailableHallsForExamRequest(requestId).then((halls) {
              setDialogState(() {
                availableHalls = halls;
                isLoadingHalls = false;
              });
            });
            return const Center(child: CircularProgressIndicator());
          }

          return AlertDialog(
            title: Text('اختيار القاعات المتاحة', style: GoogleFonts.cairo(fontWeight: FontWeight.w900)),
            content: SizedBox(
              width: 500,
              child: availableHalls.isEmpty 
                ? const Center(child: Text('لا توجد قاعات متاحة لهذا الطلب'))
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: availableHalls.length,
                    itemBuilder: (context, index) {
                      final hall = availableHalls[index];
                      final isSelected = selectedHallIds.contains(hall['hallId']);
                      return CheckboxListTile(
                        value: isSelected,
                        title: Text('قاعة ${hall['hallName']}', style: GoogleFonts.cairo(fontWeight: FontWeight.w700)),
                        subtitle: Text('السعة: ${hall['hallCapacity']} | الفعلية: ${hall['effectiveCapacity']}'),
                        onChanged: (val) {
                          setDialogState(() {
                            if (val == true) {
                              selectedHallIds.add(hall['hallId']);
                            } else {
                              selectedHallIds.remove(hall['hallId']);
                            }
                          });
                        },
                      );
                    },
                  ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
              ElevatedButton(
                onPressed: selectedHallIds.isEmpty ? null : () async {
                  Navigator.pop(context);
                  _approveExamRequest(requestId, selectedHallIds);
                },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF12527F)),
                child: const Text('قبول وتعيين القاعات'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _approveExamRequest(int requestId, List<int> hallIds) async {
    try {
      await _requestsService.approveExamRequest(requestId: requestId, hallIds: hallIds);
      AppSnackBar.success(context, 'تم قبول الطلب وتعيين القاعات بنجاح');
      _loadRequests();
    } catch (e) {
      AppSnackBar.error(context, e.toString());
    }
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.inbox_outlined, size: 64, color: Color(0xFF94A3B8)),
          const SizedBox(height: 24),
          Text('لا توجد طلبات امتحانات حالياً', style: GoogleFonts.cairo(fontSize: 22, fontWeight: FontWeight.w800, color: const Color(0xFF1E293B))),
        ],
      ),
    );
  }
}
