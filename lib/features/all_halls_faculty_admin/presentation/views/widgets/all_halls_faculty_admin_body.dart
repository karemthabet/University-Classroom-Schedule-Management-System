import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/widgets/advanced_filters_card.dart';
import 'package:whatsapp/core/widgets/custom_text_form_field.dart';
import 'package:whatsapp/core/widgets/general_button.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/utils/constants/app_constants.dart';
import 'package:whatsapp/features/college_halls/data/models/college_hall.dart';
import 'package:whatsapp/features/create_schedule/presentation/views/hall_schedule_view.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_cubit.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_state.dart';
import 'package:whatsapp/features/hall_details/data/models/hall_info.dart';
import 'package:whatsapp/l10n/app_localizations.dart';


class AllHallsFacultyAdminView extends StatefulWidget {
  const AllHallsFacultyAdminView({
    super.key,
    this.facultyId = 1,
    this.allFaculties = const [],
  });

  final int facultyId;
  final List<Map<String, dynamic>> allFaculties;

  @override
  State<AllHallsFacultyAdminView> createState() =>
      _AllHallsFacultyAdminViewState();
}

class _AllHallsFacultyAdminViewState extends State<AllHallsFacultyAdminView> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  int? _minCapacity;
  int? _maxCapacity;
  int? _hallTypeId;
  int? _dayId;
  int? _timeSlotId;
  bool? _isAvailable;
  String _hallOwnership = 'primary'; // ✅ Default to primary

  final ScrollController _scrollController = ScrollController();
  late String _mode;

  // Scroll controller for pagination

  @override
  void initState() {
    super.initState();
    _mode = GetStoragePrefs.read<String>(AppConstants.facultyMode) ?? AppConstants.studyMode;
    _scrollController.addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // ✅ Load primary halls
    _loadPrimaryHalls();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchDebounce?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.9) {
      final state = context.read<CollegeHallsCubit>().state;
      if (state is CollegeHallsPaginationSuccess &&
          state.hasNextPage &&
          !state.isLoadingMore) {
        _loadNextPage(state.pageNumber + 1);
      }
    }
  }

  void _loadNextPage(int pageNumber) {
    context.read<CollegeHallsCubit>().getCollegeHallsWithFilters(
      queryParams: _getQueryParams(),
      pageNumber: pageNumber,
    );
  }

  // Changed from getter to method to avoid calling AppLocalizations during build
  Map<String, dynamic> _getQueryParams() {
    final facultyId = GetStoragePrefs.read(AppConstants.facultyId);
    return {
      if (_searchController.text.isNotEmpty)
        'Name': _searchController.text.trim(),
      if (_minCapacity != null) 'MinCapacity': _minCapacity,
      if (_maxCapacity != null) 'MaxCapacity': _maxCapacity,
      if (_hallTypeId != null) 'HallTypeId': _hallTypeId,
      if (_dayId != null) 'DayId': _dayId,
      if (_timeSlotId != null) 'TimeSlotId': _timeSlotId,
      if (_isAvailable != null) 'IsAvailable': _isAvailable,
      'Primary': _hallOwnership == 'primary',
      if (facultyId != null) 'facultyId': facultyId,
    };
  }

  // ✅ Load Primary Halls
  void _loadPrimaryHalls() {
    context.read<CollegeHallsCubit>().getCollegeHallsWithFilters(
      queryParams: _getQueryParams(),
    );
  }

  bool get _hasActiveFilters {
    return _minCapacity != null ||
        _maxCapacity != null ||
        _hallTypeId != null ||
        _dayId != null ||
        _timeSlotId != null ||
        _isAvailable != null ||
        _searchController.text.isNotEmpty;
  }

  void _onApplyFilters({
    int? minCapacity,
    int? maxCapacity,
    int? hallTypeId,
    int? dayId,
    int? timeSlotId,
    bool? isAvailable,
  }) {
    setState(() {
      _minCapacity = minCapacity;
      _maxCapacity = maxCapacity;
      _hallTypeId = hallTypeId;
      _dayId = dayId;
      _timeSlotId = timeSlotId;
      _isAvailable = isAvailable;
    });

    context.read<CollegeHallsCubit>().getCollegeHallsWithFilters(
      queryParams: _getQueryParams(),
    );
  }

  void _clearFilters() {
    setState(() {
      _minCapacity = null;
      _maxCapacity = null;
      _hallTypeId = null;
      _dayId = null;
      _timeSlotId = null;
      _isAvailable = null;
      _hallOwnership = 'primary'; // ✅ Reset to primary
      _searchController.clear();
    });

    // ✅ Load primary halls after clear
    _loadPrimaryHalls();
  }

  void _onSearchChanged(String value) {
    setState(() {});
    if (_searchDebounce?.isActive ?? false) _searchDebounce!.cancel();

    _searchDebounce = Timer(const Duration(milliseconds: 600), () {
      final trimmedValue = value.trim();

      if (trimmedValue.isNotEmpty) {
        final facultyId = GetStoragePrefs.read(AppConstants.facultyId);
        context.read<CollegeHallsCubit>().searchHalls(
          name: trimmedValue,
          isPrimary: _hallOwnership == 'primary',
          facultyId: facultyId,
        );
      } else {
        applyFilters();
      }
    });
  }

  void applyFilters() {
    _onApplyFilters(
      minCapacity: _minCapacity,
      maxCapacity: _maxCapacity,
      hallTypeId: _hallTypeId,
      dayId: _dayId,
      timeSlotId: _timeSlotId,
      isAvailable: _isAvailable,
    );
  }

  void onHallOwnershipChanged(String? value) {
    if (value == null) return;

    setState(() {
      _hallOwnership = value;
    });

    if (_mode == AppConstants.examMode && _hallOwnership == 'shared') {
      context.read<CollegeHallsCubit>().getAssignedHallsInExamMode();
    } else {
      // ✅ Apply filters immediately when ownership changes
      context.read<CollegeHallsCubit>().getCollegeHallsWithFilters(
        queryParams: _getQueryParams(),
      );
    }
  }

  Widget _buildOwnershipTab({
    required String label,
    required IconData icon,
    required String value,
  }) {
    final isSelected = _hallOwnership == value;
    return GestureDetector(
      onTap: () => onHallOwnershipChanged(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOutCubic,
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10.r),
          boxShadow: isSelected
              ? [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 8, offset: const Offset(0, 3))]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16.sp, color: isSelected ? const Color(0xFF12527F) : Colors.white60),
            8.w.pw,
            Text(
              label,
              style: GoogleFonts.cairo(
                fontSize: 13.sp,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? const Color(0xFF12527F) : Colors.white60,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Padding(
          padding: EdgeInsets.all(24.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ==================== HEADER ====================
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 36.h),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(32.r),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF0F172A),
                      Color(0xFF1E293B),
                      Color(0xFF12527F),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF12527F).withOpacity(0.3),
                      blurRadius: 32,
                      offset: const Offset(0, 14),
                    ),
                  ],
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Decorative circles
                    Positioned(
                      top: -50,
                      right: -50,
                      child: Container(
                        width: 180,
                        height: 180,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.04),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -30,
                      right: 80,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.03),
                        ),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top row: icon + title + count badge
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              padding: EdgeInsets.all(14.r),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(18.r),
                                border: Border.all(color: Colors.white.withOpacity(0.2)),
                              ),
                              child: Icon(
                                Icons.meeting_room_rounded,
                                color: Colors.white,
                                size: 30.sp,
                              ),
                            ),
                            20.w.pw,
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Faculty name
                                  Text(
                                    GetStoragePrefs.read(AppConstants.facultyName)?.toString() ??
                                        AppLocalizations.of(context)!.allHalls,
                                    style: GoogleFonts.cairo(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white54,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  Text(
                                    AppLocalizations.of(context)!.allHalls,
                                    style: GoogleFonts.cairo(
                                      fontSize: 30.sp,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      height: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Count badge
                            BlocBuilder<CollegeHallsCubit, CollegeHallsState>(
                              builder: (context, state) {
                                int count = 0;
                                if (state is CollegeHallsSuccess) count = state.halls.length;
                                if (state is CollegeHallsPaginationSuccess) count = state.totalCount;
                                return Container(
                                  padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(20.r),
                                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        '$count',
                                        style: GoogleFonts.cairo(
                                          fontSize: 24.sp,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                          height: 1,
                                        ),
                                      ),
                                      Text(
                                        AppLocalizations.of(context)!.halls,
                                        style: GoogleFonts.cairo(
                                          fontSize: 11.sp,
                                          color: Colors.white60,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        24.h.ph,
                        // Ownership toggle tabs — embedded in header
                        Container(
                          padding: EdgeInsets.all(4.r),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(14.r),
                            border: Border.all(color: Colors.white.withOpacity(0.1)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildOwnershipTab(
                                label: AppLocalizations.of(context)!.primaryCollegeHalls,
                                icon: Icons.home_work_rounded,
                                value: 'primary',
                              ),
                              8.w.pw,
                              _buildOwnershipTab(
                                label: AppLocalizations.of(context)!.sharedHalls,
                                icon: Icons.share_rounded,
                                value: 'shared',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              32.h.ph,

              // ==================== SEARCH =====================
              Container(
                padding: EdgeInsets.all(24.r),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(Icons.search_rounded, color: const Color(0xFF12527F), size: 22.sp),
                    16.w.pw,
                    Expanded(
                      child: CustomTextFormField(
                        controller: _searchController,
                        hintText: AppLocalizations.of(context)!.searchByHallNameOrNumber,
                        prefixIcon: null,
                        onChanged: _onSearchChanged,
                      ),
                    ),
                  ],
                ),
              ),
              24.h.ph,

              if (_mode != AppConstants.examMode) ...[
                // ==================== ADVANCED FILTERS ====================
                Container(
                  padding: EdgeInsets.all(24.r),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 16,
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
                          Row(
                            children: [
                              Text(
                                AppLocalizations.of(context)!.advancedFilters,
                                style: GoogleFonts.cairo(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF1F2937),
                                ),
                              ),
                              if (_hasActiveFilters) ...[
                                12.w.pw,
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF12527F).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(100.r),
                                  ),
                                  child: Text(
                                    AppLocalizations.of(context)!.active,
                                    style: GoogleFonts.cairo(
                                      color: const Color(0xFF12527F),
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          if (_hasActiveFilters)
                            TextButton.icon(
                              onPressed: _clearFilters,
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              label: Text(
                                AppLocalizations.of(context)!.clearAll,
                                style: GoogleFonts.cairo(fontWeight: FontWeight.w600),
                              ),
                              style: TextButton.styleFrom(foregroundColor: Colors.red[600]),
                            ),
                        ],
                      ),
                      16.h.ph,
                      AdvancedFiltersCard(
                        onApplyFilters: _onApplyFilters,
                        facultyId: widget.facultyId,
                      ),
                    ],
                  ),
                ),
                32.h.ph,
              ],

              // ==================== RESULTS ====================
              BlocConsumer<CollegeHallsCubit, CollegeHallsState>(
                listener: (context, state) {
                  if (state is CollegeHallsFailure) {
                    AppSnackBar.error(context, state.errorMessage);
                  }
                },
                builder: (context, state) {
                  return Container(
                    padding: EdgeInsets.all(32.r),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 16,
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
                            Row(
                              children: [
                                Container(
                                  width: 4.w,
                                  height: 24.h,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF12527F),
                                    borderRadius: BorderRadius.circular(2.r),
                                  ),
                                ),
                                12.w.pw,
                                Text(
                                  AppLocalizations.of(context)!.results,
                                  style: GoogleFonts.cairo(
                                    fontSize: 22.sp,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF111827),
                                  ),
                                ),
                              ],
                            ),
                            if (state is CollegeHallsSuccess)
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF12527F).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(100.r),
                                ),
                                child: Text(
                                  '${state.halls.length} ${AppLocalizations.of(context)!.halls}',
                                  style: GoogleFonts.cairo(
                                    color: const Color(0xFF12527F),
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              )
                            else if (state is CollegeHallsPaginationSuccess)
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF12527F).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(100.r),
                                ),
                                child: Text(
                                  '${state.totalCount} ${AppLocalizations.of(context)!.halls}',
                                  style: GoogleFonts.cairo(
                                    color: const Color(0xFF12527F),
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        32.h.ph,
                        buildStateContent(state),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildStateContent(CollegeHallsState state) {
    if (state is CollegeHallsLoading) {
      return SizedBox(
        height: 300.h,
        child: const Center(
          child: CircularProgressIndicator(
            color: Color(0xFF12527F),
          ),
        ),
      );
    } else if (state is CollegeHallsFailure) {
      return SizedBox(
        height: 300.h,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline_rounded, size: 64.sp, color: Colors.red[300]),
              16.h.ph,
              Text(
                AppLocalizations.of(context)!.errorLoadingHalls,
                style: GoogleFonts.cairo(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1F2937),
                ),
              ),
              8.h.ph,
              Text(
                state.errorMessage,
                style: GoogleFonts.cairo(
                  fontSize: 14.sp,
                  color: const Color(0xFF6B7280),
                ),
                textAlign: TextAlign.center,
              ),
              24.h.ph,
              GeneralButton(
                text: AppLocalizations.of(context)!.retry,
                onPressed: _loadPrimaryHalls,
                width: 140.w,
                isFullWidth: false,
              ),
            ],
          ),
        ),
      );
    } else if (state is CollegeHallsSuccess) {
      final halls = state.halls;
      if (halls.isEmpty) {
        return _buildEmptyState();
      }
      return HallsGridViewFacultyAdmin(
        halls: halls,
        onHallPressed: (hall) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => HallScheduleView(hallInfo: hall),
            ),
          );
        },
        facultyId: widget.facultyId,
      );
    } else if (state is CollegeHallsPaginationSuccess) {
      final halls = state.halls;
      if (halls.isEmpty) {
        return _buildEmptyState();
      }
      return Column(
        children: [
          HallsGridViewFacultyAdmin(
            halls: halls,
            onHallPressed: (hall) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => HallScheduleView(hallInfo: hall),
                ),
              );
            },
            facultyId: widget.facultyId,
          ),
          if (state.isLoadingMore) ...[
            32.h.ph,
            const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF12527F),
              ),
            ),
          ],
        ],
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildEmptyState() {
    return SizedBox(
      height: 300.h,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.meeting_room_outlined,
              size: 80.sp,
              color: Colors.grey[300],
            ),
            24.h.ph,
            Text(
              AppLocalizations.of(context)!.noHallsFound,
              style: GoogleFonts.cairo(
                fontSize: 22.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF374151),
              ),
            ),
            8.h.ph,
            Text(
              _hasActiveFilters
                  ? AppLocalizations.of(context)!.tryAdjustingYourFilters
                  : AppLocalizations.of(context)!.noHallsAvailableInThisFaculty,
              style: GoogleFonts.cairo(
                fontSize: 15.sp,
                color: const Color(0xFF6B7280),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HallsGridViewFacultyAdmin extends StatelessWidget {
  const HallsGridViewFacultyAdmin({
    super.key,
    this.onHallPressed,
    required this.halls,
    this.facultyId,
  });

  final void Function(HallInfo hallInfo)? onHallPressed;
  final List<CollegeHall> halls;
  final int? facultyId;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: MediaQuery.of(context).size.width > 1400
            ? 5
            : MediaQuery.of(context).size.width > 1000
                ? 4
                : 3,
        crossAxisSpacing: 24.w,
        mainAxisSpacing: 24.h,
        childAspectRatio: 0.85,
      ),
      itemCount: halls.length,
      itemBuilder: (context, index) {
        final hall = halls[index];
        final hallInfo = HallInfo(
          id: hall.id,
          hallNumber: hall.number,
          capacity: hall.capacityOfStudy.toString(),
          examCapacity: hall.capacityOfExam?.toString(),
          type: hall.hallTypeName,
          faculty: hall.primaryFacultyName,
          facultyNames: hall.facultyNames,
          location: AppLocalizations.of(context)!.buildingFloor,
        );

        return CustomHallGridCardFaculty(
          hallInfo: hallInfo,
          onTap: () => onHallPressed?.call(hallInfo),
          facultyId: facultyId,
        );
      },
    );
  }
}

class CustomHallGridCardFaculty extends StatefulWidget {
  const CustomHallGridCardFaculty({
    super.key,
    required this.hallInfo,
    this.onTap,
    this.facultyId,
  });

  final HallInfo hallInfo;
  final VoidCallback? onTap;
  final int? facultyId;

  @override
  State<CustomHallGridCardFaculty> createState() => _CustomHallGridCardState();
}

class _CustomHallGridCardState extends State<CustomHallGridCardFaculty> {
  bool _isHovered = false;
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    if (_isProcessing) {
      return Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: const Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Color(0xFF12527F),
          ),
        ),
      );
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOutCubic,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(
            color: _isHovered ? const Color(0xFF12527F).withOpacity(0.3) : const Color(0xFFE5E7EB),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: _isHovered
                  ? const Color(0xFF12527F).withOpacity(0.12)
                  : Colors.black.withOpacity(0.02),
              blurRadius: _isHovered ? 24 : 12,
              offset: Offset(0, _isHovered ? 12 : 4),
            ),
          ],
        ),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(24.r),
          child: Padding(
            padding: EdgeInsets.all(20.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF12527F), Color(0xFF28658F)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12.r),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF12527F).withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.meeting_room_rounded, color: Colors.white, size: 16.sp),
                          8.w.pw,
                          Text(
                            '${AppLocalizations.of(context)!.hall} ${widget.hallInfo.hallNumber}',
                            style: GoogleFonts.cairo(
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              fontSize: 14.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.info_outline_rounded,
                      color: _isHovered ? const Color(0xFF12527F) : Colors.grey[300],
                      size: 20.sp,
                    ),
                  ],
                ),
                24.h.ph,
                _buildInfoRow(
                  iconData: Icons.people_alt_rounded,
                  label: AppLocalizations.of(context)!.capacity,
                  value: (GetStoragePrefs.read(AppConstants.facultyMode) == AppConstants.examMode && widget.hallInfo.examCapacity != null)
                      ? widget.hallInfo.examCapacity!
                      : widget.hallInfo.capacity,
                  color: const Color(0xFF10B981),
                ),
                16.h.ph,
                _buildInfoRow(
                  iconData: Icons.category_rounded,
                  label: AppLocalizations.of(context)!.type,
                  value: widget.hallInfo.type,
                  color: const Color(0xFFF59E0B),
                ),
                if (widget.hallInfo.facultyNames != null && widget.hallInfo.facultyNames!.length > 1) ...[
                  16.h.ph,
                  _buildInfoRow(
                    iconData: Icons.account_balance_rounded,
                    label: AppLocalizations.of(context)!.sharedWith,
                    value: widget.hallInfo.facultyNames!.where((f) => f != widget.hallInfo.faculty).join(', '),
                    color: const Color(0xFF3B82F6),
                    maxLines: 2,
                  ),
                ],
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => HallScheduleView(hallInfo: widget.hallInfo),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isHovered ? const Color(0xFF12527F) : const Color(0xFFF3F4F6),
                      foregroundColor: _isHovered ? Colors.white : const Color(0xFF4B5563),
                      elevation: 0,
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.calendar_today_rounded, size: 14.sp),
                        8.w.pw,
                        Text(
                          AppLocalizations.of(context)!.viewSchedule,
                          style: GoogleFonts.cairo(
                            fontWeight: FontWeight.w700,
                            fontSize: 12.sp,
                          ),
                        ),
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

  Widget _buildInfoRow({
    String? icon,
    IconData? iconData,
    required String label,
    required String value,
    required Color color,
    int maxLines = 1,
  }) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8.r),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: icon != null
              ? SvgPicture.asset(
                  icon,
                  width: 16.w,
                  height: 16.h,
                  colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                )
              : Icon(iconData, size: 16.sp, color: color),
        ),
        16.w.pw,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.cairo(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF9CA3AF),
                  height: 1.2,
                ),
              ),
              2.h.ph,
              Text(
                value,
                style: GoogleFonts.cairo(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF374151),
                  height: 1.2,
                ),
                maxLines: maxLines,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
