import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/core/errors/custom_exception.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_cubit.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_state.dart';
import 'package:whatsapp/features/create_schedule/data/reservation_service.dart';
import 'package:whatsapp/features/college_halls/data/models/college_hall.dart';
import 'package:whatsapp/features/request_hall/data/models/day_model.dart';
import 'package:whatsapp/features/request_hall/data/models/time_slot_model.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class CreateScheduleBody extends StatefulWidget {
  const CreateScheduleBody({super.key});

  @override
  State<CreateScheduleBody> createState() => _CreateScheduleBodyState();
}

class _CreateScheduleBodyState extends State<CreateScheduleBody> {
  late final ReservationService _reservationService;
  final TextEditingController _doctorNameController = TextEditingController();
  final TextEditingController _subjectNameController = TextEditingController();

  List<DayModel> _days = [];
  List<TimeSlotModel> _timeSlots = [];

  int? _selectedHallId;
  int? _selectedDayId;
  int? _selectedTimeSlotId;

  bool _isLoadingDays = true;
  bool _isLoadingSlots = true;
  bool _isSubmitting = false;

  // Store localized strings
  late String _primaryFilterKey;

  @override
  void initState() {
    super.initState();
    _reservationService = ReservationService(getIt<ApiService>());
    // Don't load data here - wait for didChangeDependencies
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Initialize localized strings
    _primaryFilterKey = AppLocalizations.of(context)!.primary;

    // Load data now that localization is ready
    _loadData();
    _loadPrimaryHalls();
  }

  void _loadPrimaryHalls() {
    final queryParams = {_primaryFilterKey: true};
    context.read<CollegeHallsCubit>().getCollegeHallsWithFilters(
      queryParams: queryParams,
    );
  }

  @override
  void dispose() {
    _doctorNameController.dispose();
    _subjectNameController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final results = await Future.wait([
        _reservationService.getAllDays(),
        _reservationService.getAllSlots(),
      ]);

      if (mounted) {
        setState(() {
          _days = results[0] as List<DayModel>;
          _timeSlots = results[1] as List<TimeSlotModel>;
          _isLoadingDays = false;
          _isLoadingSlots = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingDays = false;
          _isLoadingSlots = false;
        });
        AppSnackBar.error(
          context,
          AppLocalizations.of(context)!.failedToLoadData,
        );
      }
    }
  }

  Future<void> _createReservation() async {
    if (!_validateForm()) return;

    setState(() => _isSubmitting = true);

    try {
      final success = await _reservationService.createReservation(
        hallId: _selectedHallId!,
        timeSlotId: _selectedTimeSlotId!,
        dayId: _selectedDayId!,
        instName: _doctorNameController.text.trim(),
        subjectName: _subjectNameController.text.trim(),
      );

      if (mounted) {
        setState(() => _isSubmitting = false);

        if (success) {
          AppSnackBar.success(
            context,
            AppLocalizations.of(context)!.reservationCreatedSuccessfully,
          );
          _clearForm();
        }
      }
    } on CustomException catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        // Show specific error message from backend
        AppSnackBar.error(context, e.message);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        AppSnackBar.error(
          context,
          AppLocalizations.of(context)!.failedToCreateReservation,
        );
      }
    }
  }

  bool _validateForm() {
    if (_doctorNameController.text.trim().isEmpty) {
      AppSnackBar.error(
        context,
        AppLocalizations.of(context)!.pleaseEnterDoctorName,
      );
      return false;
    }
    if (_subjectNameController.text.trim().isEmpty) {
      AppSnackBar.error(
        context,
        AppLocalizations.of(context)!.pleaseEnterSubjectName,
      );
      return false;
    }
    if (_selectedHallId == null) {
      AppSnackBar.error(
        context,
        AppLocalizations.of(context)!.pleaseSelectAHall,
      );
      return false;
    }
    if (_selectedDayId == null) {
      AppSnackBar.error(
        context,
        AppLocalizations.of(context)!.pleaseSelectADay,
      );
      return false;
    }
    if (_selectedTimeSlotId == null) {
      AppSnackBar.error(
        context,
        AppLocalizations.of(context)!.pleaseSelectATimeSlot,
      );
      return false;
    }
    return true;
  }

  void _clearForm() {
    _doctorNameController.clear();
    _subjectNameController.clear();
    setState(() {
      _selectedHallId = null;
      _selectedDayId = null;
      _selectedTimeSlotId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1400),
            padding: const EdgeInsets.all(40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                _buildHeader(),
                const SizedBox(height: 40),

                // Main Form Card
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 30,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(48),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Doctor & Subject Info Section
                        _buildSection(
                          title: AppLocalizations.of(
                            context,
                          )!.courseInformation,
                          icon: Icons.school_rounded,
                          color: const Color(0xFF3B82F6),
                          child: _buildTextFieldsSection(),
                        ),

                        const SizedBox(height: 48),
                        const Divider(height: 1, color: Color(0xFFE2E8F0)),
                        const SizedBox(height: 48),

                        // Hall Selection Section
                        _buildSection(
                          title: AppLocalizations.of(context)!.selectHall,
                          icon: Icons.meeting_room_rounded,
                          color: const Color(0xFF8B5CF6),
                          child: _buildHallsSection(),
                        ),

                        const SizedBox(height: 48),
                        const Divider(height: 1, color: Color(0xFFE2E8F0)),
                        const SizedBox(height: 48),

                        // Day Selection Section
                        _buildSection(
                          title: AppLocalizations.of(context)!.selectDay,
                          icon: Icons.calendar_today_rounded,
                          color: const Color(0xFF10B981),
                          child: _buildDayGrid(),
                        ),

                        const SizedBox(height: 48),
                        const Divider(height: 1, color: Color(0xFFE2E8F0)),
                        const SizedBox(height: 48),

                        // Time Slot Selection Section
                        _buildSection(
                          title: AppLocalizations.of(context)!.selectTimeSlot,
                          icon: Icons.access_time_rounded,
                          color: const Color(0xFFF59E0B),
                          child: _buildTimeSlotGrid(),
                        ),

                        const SizedBox(height: 56),

                        // Submit Button
                        _buildSubmitButton(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2563EB), Color(0xFF3B82F6), Color(0xFF60A5FA)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withOpacity(0.3),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.add_circle_outline_rounded,
              color: Colors.white,
              size: 36,
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.createNewReservation,
                  style: GoogleFonts.inter(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(
                    context,
                  )!.bookAHallByFillingCourseDetailsAndSelect,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.9),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Color color,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        child,
      ],
    );
  }

  Widget _buildTextFieldsSection() {
    return Row(
      children: [
        Expanded(
          child: _buildTextField(
            label: AppLocalizations.of(context)!.doctorName,
            controller: _doctorNameController,
            hint: AppLocalizations.of(context)!.enterDoctorName,
            icon: Icons.person_rounded,
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: _buildTextField(
            label: AppLocalizations.of(context)!.subjectName,
            controller: _subjectNameController,
            hint: AppLocalizations.of(context)!.enterSubjectName,
            icon: Icons.book_rounded,
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF475569),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: TextField(
            controller: controller,
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF0F172A),
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.inter(
                fontSize: 14,
                color: const Color(0xFF94A3B8),
              ),
              prefixIcon: Icon(icon, color: const Color(0xFF64748B), size: 20),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHallsSection() {
    return BlocBuilder<CollegeHallsCubit, CollegeHallsState>(
      builder: (context, state) {
        if (state is CollegeHallsLoading &&
            state is! CollegeHallsPaginationSuccess) {
          return Container(
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: const Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF8B5CF6)),
                ),
              ),
            ),
          );
        }

        if (state is CollegeHallsFailure) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFECACA)),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: Color(0xFFEF4444),
                  size: 32,
                ),
                const SizedBox(height: 12),
                Text(
                  state.errorMessage,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFDC2626),
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    _loadPrimaryHalls();
                  },
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: Text(
                    AppLocalizations.of(context)!.retry,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        List<CollegeHall> halls = [];
        if (state is CollegeHallsPaginationSuccess) {
          halls = state.halls;
        } else if (state is CollegeHallsSuccess) {
          halls = state.halls;
        }

        String selectedHallText = AppLocalizations.of(context)!.chooseAHall;
        if (_selectedHallId != null) {
          try {
            final selectedHall = halls.firstWhere(
              (h) => h.id == _selectedHallId,
            );
            selectedHallText =
                '${selectedHall.hallTypeName} - Hall ${selectedHall.number}';
          } catch (e) {
            // Handle case where selected hall is not in the list
          }
        }

        return GestureDetector(
          onTap: () async {
            final result = await showDialog<int>(
              context: context,
              builder: (ctx) => BlocProvider.value(
                value: context.read<CollegeHallsCubit>(),
                child: _HallSelectionSheet(primaryFilterKey: _primaryFilterKey),
              ),
            );
            if (result != null && mounted) {
              setState(() => _selectedHallId = result);
            }
          },
          child: Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.meeting_room_rounded,
                  color: Color(0xFF8B5CF6),
                  size: 20,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    selectedHallText,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: _selectedHallId != null
                          ? const Color(0xFF0F172A)
                          : const Color(0xFF94A3B8),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(
                  Icons.arrow_drop_down_rounded,
                  color: Color(0xFF64748B),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDayGrid() {
    if (_isLoadingDays) {
      return _buildLoadingState(AppLocalizations.of(context)!.loadingDays);
    }

    if (_days.isEmpty) {
      return _buildEmptyState(AppLocalizations.of(context)!.noDaysAvailable);
    }

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: _days.map((day) {
        final isSelected = _selectedDayId == day.id;
        return _buildSelectableCard(
          title: day.name,
          subtitle: '',
          isSelected: isSelected,
          icon: Icons.calendar_today_rounded,
          color: const Color(0xFF10B981),
          onTap: () => setState(() => _selectedDayId = day.id),
        );
      }).toList(),
    );
  }

  Widget _buildTimeSlotGrid() {
    if (_isLoadingSlots) {
      return _buildLoadingState(AppLocalizations.of(context)!.loadingTimeSlots);
    }

    if (_timeSlots.isEmpty) {
      return _buildEmptyState(
        AppLocalizations.of(context)!.noTimeSlotsAvailable,
      );
    }

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: _timeSlots.map((slot) {
        final isSelected = _selectedTimeSlotId == slot.id;
        return _buildSelectableCard(
          title: slot.displayTime,
          subtitle: '',
          isSelected: isSelected,
          icon: Icons.access_time_rounded,
          color: const Color(0xFFF59E0B),
          onTap: () => setState(() => _selectedTimeSlotId = slot.id),
        );
      }).toList(),
    );
  }

  Widget _buildSelectableCard({
    required String title,
    required String subtitle,
    required bool isSelected,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: () {
        SchedulerBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            onTap();
          }
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        key: ValueKey('$title-$isSelected'),
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : const Color(0xFFE2E8F0),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected ? color : color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : color,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (subtitle.isNotEmpty) ...[
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? color : const Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Icon(Icons.check_circle_rounded, color: color, size: 20),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          const SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2563EB)),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message, VoidCallback onRetry) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 48,
            color: Color(0xFFEF4444),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: const Color(0xFFDC2626),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: Text(
              AppLocalizations.of(context)!.retry,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          const Icon(Icons.inbox_outlined, size: 48, color: Color(0xFF94A3B8)),
          const SizedBox(height: 12),
          Text(
            message,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF2563EB), Color(0xFF3B82F6), Color(0xFF60A5FA)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : _createReservation,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        child: _isSubmitting
            ? const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle_rounded, size: 26),
                  const SizedBox(width: 12),
                  Text(
                    AppLocalizations.of(context)!.createReservation,
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _HallSelectionSheet extends StatefulWidget {
  final String primaryFilterKey;

  const _HallSelectionSheet({required this.primaryFilterKey});

  @override
  State<_HallSelectionSheet> createState() => _HallSelectionSheetState();
}

class _HallSelectionSheetState extends State<_HallSelectionSheet> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.9) {
      final cubit = context.read<CollegeHallsCubit>();
      final state = cubit.state;
      if (state is CollegeHallsPaginationSuccess &&
          state.hasNextPage &&
          !state.isLoadingMore) {
        cubit.getCollegeHallsWithFilters(
          queryParams: {widget.primaryFilterKey: true},
          pageNumber: state.pageNumber + 1,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.all(24),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        width: double.infinity,
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.of(context)!.selectHall,
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            // List
            Expanded(
              child: BlocBuilder<CollegeHallsCubit, CollegeHallsState>(
                builder: (context, state) {
                  if (state is CollegeHallsLoading &&
                      state is! CollegeHallsPaginationSuccess) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  List<CollegeHall> halls = [];
                  bool isLoadingMore = false;

                  if (state is CollegeHallsPaginationSuccess) {
                    halls = state.halls;
                    isLoadingMore = state.isLoadingMore;
                  } else if (state is CollegeHallsSuccess) {
                    halls = state.halls;
                  }

                  if (halls.isEmpty) {
                    if (state is CollegeHallsFailure) {
                      return Center(child: Text(state.errorMessage));
                    }
                    return Center(
                      child: Text(
                        'No halls found',
                        style: GoogleFonts.inter(
                          color: const Color(0xFF64748B),
                          fontSize: 16,
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: halls.length + (isLoadingMore ? 1 : 0),
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      if (index == halls.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      final hall = halls[index];
                      return InkWell(
                        onTap: () {
                          Navigator.pop(context, hall.id);
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF8B5CF6,
                                  ).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.meeting_room_rounded,
                                  color: Color(0xFF8B5CF6),
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  '${hall.hallTypeName} - Hall ${hall.number}',
                                  style: GoogleFonts.inter(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF0F172A),
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 16,
                                color: Color(0xFF94A3B8),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
