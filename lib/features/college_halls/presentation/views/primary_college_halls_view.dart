import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/widgets/advanced_filters_card.dart';
import 'package:whatsapp/core/widgets/custom_text_form_field.dart';
import 'package:whatsapp/core/widgets/general_button.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_cubit.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_state.dart';
import 'package:whatsapp/features/college_halls/presentation/widgets/halls_grid_view.dart';
import 'package:whatsapp/features/hall_details/data/models/hall_info.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class PrimaryCollegeHallsView extends StatefulWidget {
  const PrimaryCollegeHallsView({
    super.key,
    required this.facultyName,
    required this.onView,
    this.facultyId = 1,
    this.allFaculties = const [],
    this.onBack,
    this.isReadOnly = false,
  });

  final String facultyName;
  final Function(HallInfo hallInfo) onView;
  final int facultyId;
  final List<Map<String, dynamic>> allFaculties;
  final VoidCallback? onBack;
  final bool isReadOnly;

  @override
  State<PrimaryCollegeHallsView> createState() =>
      _PrimaryCollegeHallsViewState();
}

class _PrimaryCollegeHallsViewState extends State<PrimaryCollegeHallsView> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  int? _minCapacity;
  int? _maxCapacity;
  int? _hallTypeId;
  int? _dayId;
  int? _timeSlotId;
  bool? _isAvailable;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    context.read<CollegeHallsCubit>().getHallsByPrimaryFacultyIdAsync(
      facultyId: widget.facultyId,
    );
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.9) {
      final state = context.read<CollegeHallsCubit>().state;
      if (state is CollegeHallsPaginationSuccess &&
          state.hasNextPage &&
          !state.isLoadingMore) {
        if (_hasActiveFilters) {
          _applyCurrentFilters(pageNumber: state.pageNumber + 1);
        } else {
          context.read<CollegeHallsCubit>().getHallsByPrimaryFacultyIdAsync(
            facultyId: widget.facultyId,
            pageNumber: state.pageNumber + 1,
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchDebounce?.cancel();
    _scrollController.dispose();
    super.dispose();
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

  bool get _hasOtherActiveFilters {
    return _minCapacity != null ||
        _maxCapacity != null ||
        _hallTypeId != null ||
        _dayId != null ||
        _timeSlotId != null ||
        _isAvailable != null;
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

    _applyCurrentFilters();
  }

  void _applyCurrentFilters({int pageNumber = 1}) {
    final queryParams = {
      'FacultyId': widget.facultyId,
      AppLocalizations.of(context)!.primary: true,
      if (_searchController.text.trim().isNotEmpty)
        AppLocalizations.of(context)!.name1: _searchController.text.trim(),
      if (_minCapacity != null) 'MinCapacity': _minCapacity,
      if (_maxCapacity != null) 'MaxCapacity': _maxCapacity,
      if (_hallTypeId != null) 'HallTypeId': _hallTypeId,
      if (_dayId != null) 'DayId': _dayId,
      if (_timeSlotId != null) 'TimeSlotId': _timeSlotId,
      if (_isAvailable != null) 'IsAvailable': _isAvailable,
    };

    context.read<CollegeHallsCubit>().getCollegeHallsWithFilters(
      queryParams: queryParams,
      pageNumber: pageNumber,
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
      _searchController.clear();
    });

    context.read<CollegeHallsCubit>().getHallsByPrimaryFacultyIdAsync(
      facultyId: widget.facultyId,
    );
  }

  void _onSearchChanged(String value) {
    setState(() {});
    if (_searchDebounce?.isActive ?? false) _searchDebounce!.cancel();

    _searchDebounce = Timer(const Duration(milliseconds: 600), () {
      final trimmedValue = value.trim();

      if (trimmedValue.isNotEmpty) {
        context.read<CollegeHallsCubit>().searchHalls(
          name: trimmedValue,
          isPrimary: true,
          facultyId: widget.facultyId,
        );
      } else if (!_hasOtherActiveFilters) {
        // ✅ لو البحث فاضي ومفيش فلاتر، نجيب كل الـ Primary Halls
        context.read<CollegeHallsCubit>().getHallsByPrimaryFacultyIdAsync(
          facultyId: widget.facultyId,
        );
      } else {
        // ✅ لو فيه فلاتر تانية، نستخدم GetFilteredHalls
        _applyCurrentFilters();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          _buildPremiumHeader(context),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSearchAndFiltersRow(context),
                  24.h.ph,
                  _buildAdvancedFiltersSection(context),
                  32.h.ph,
                  _buildResultsSection(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 20.h,
        bottom: 32.h,
        left: 24.w,
        right: 24.w,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF12527F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32.r),
          bottomRight: Radius.circular(32.r),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF12527F).withValues(alpha: 0.3),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 140.r,
              height: 140.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.04),
              ),
            ),
          ),
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  if (widget.onBack != null) {
                    widget.onBack!();
                  } else {
                    Navigator.pop(context);
                  }
                },
                child: Container(
                  padding: EdgeInsets.all(10.r),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                  ),
                  child: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18.sp),
                ),
              ),
              20.w.pw,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.facultyName,
                      style: GoogleFonts.cairo(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                    4.h.ph,
                    Text(
                      AppLocalizations.of(context)!.primary,
                      style: GoogleFonts.cairo(
                        fontSize: 13.sp,
                        color: Colors.white.withValues(alpha: 0.6),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              BlocBuilder<CollegeHallsCubit, CollegeHallsState>(
                builder: (context, state) {
                  int count = 0;
                  if (state is CollegeHallsSuccess) count = state.halls.length;
                  if (state is CollegeHallsPaginationSuccess) count = state.totalCount;

                  return Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(18.r),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '$count',
                          style: GoogleFonts.cairo(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1,
                          ),
                        ),
                        Text(
                          AppLocalizations.of(context)!.halls,
                          style: GoogleFonts.cairo(
                            fontSize: 10.sp,
                            color: Colors.white60,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFiltersRow(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.r),
            decoration: BoxDecoration(
              color: const Color(0xFF12527F).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(Icons.search_rounded, color: const Color(0xFF12527F), size: 20.sp),
          ),
          12.w.pw,
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              style: GoogleFonts.cairo(fontSize: 14.sp, fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context)!.searchByHallNameOrNumber,
                hintStyle: GoogleFonts.cairo(
                  color: const Color(0xFF94A3B8),
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          if (_searchController.text.isNotEmpty)
            GestureDetector(
              onTap: () {
                _searchController.clear();
                _onSearchChanged('');
              },
              child: Icon(Icons.close_rounded, color: const Color(0xFF94A3B8), size: 20.sp),
            ),
        ],
      ),
    );
  }

  Widget _buildAdvancedFiltersSection(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.tune_rounded, color: const Color(0xFF12527F), size: 20.sp),
                  12.w.pw,
                  Text(
                    AppLocalizations.of(context)!.advancedFilters,
                    style: GoogleFonts.cairo(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                  if (_hasActiveFilters) ...[
                    12.w.pw,
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFF12527F),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        AppLocalizations.of(context)!.active,
                        style: GoogleFonts.cairo(
                          color: Colors.white,
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (_hasActiveFilters)
                TextButton(
                  onPressed: _clearFilters,
                  child: Text(
                    AppLocalizations.of(context)!.clearAll,
                    style: GoogleFonts.cairo(
                      color: const Color(0xFFEF4444),
                      fontWeight: FontWeight.w700,
                      fontSize: 13.sp,
                    ),
                  ),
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
    );
  }

  Widget _buildResultsSection(BuildContext context) {
    return BlocConsumer<CollegeHallsCubit, CollegeHallsState>(
      listener: (context, state) {
        if (state is CollegeHallsFailure) AppSnackBar.error(context, state.errorMessage);
      },
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 4.w,
                  height: 24.h,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF12527F), Color(0xFF1A6B9A)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(3.r),
                  ),
                ),
                14.w.pw,
                Text(
                  AppLocalizations.of(context)!.results,
                  style: GoogleFonts.cairo(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF111827),
                  ),
                ),
              ],
            ),
            24.h.ph,
            _buildStateContent(state),
          ],
        );
      },
    );
  }

  Widget _buildStateContent(CollegeHallsState state) {
    if (state is CollegeHallsLoading) {
      return SizedBox(
        height: 300.h,
        child: const Center(child: CircularProgressIndicator()),
      );
    } else if (state is CollegeHallsFailure) {
      return SizedBox(
        height: 300.h,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(20.r),
                decoration: BoxDecoration(color: const Color(0xFFFEF2F2), shape: BoxShape.circle),
                child: Icon(Icons.error_outline_rounded, size: 48.r, color: const Color(0xFFEF4444)),
              ),
              24.h.ph,
              Text(
                AppLocalizations.of(context)!.errorLoadingHalls,
                style: GoogleFonts.cairo(fontSize: 18.sp, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
              ),
              8.h.ph,
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 40.w),
                child: Text(
                  state.errorMessage,
                  style: GoogleFonts.cairo(fontSize: 14.sp, color: const Color(0xFF64748B)),
                  textAlign: TextAlign.center,
                ),
              ),
              32.h.ph,
              GestureDetector(
                onTap: () => context.read<CollegeHallsCubit>().getHallsByPrimaryFacultyIdAsync(facultyId: widget.facultyId),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 12.h),
                  decoration: BoxDecoration(color: const Color(0xFF12527F), borderRadius: BorderRadius.circular(12.r)),
                  child: Text(
                    AppLocalizations.of(context)!.retry,
                    style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                ),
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
      return HallsGridViewPrimary(
        halls: halls,
        onHallPressed: widget.onView,
        facultyId: widget.facultyId,
        isReadOnly: widget.isReadOnly,
      );
    } else if (state is CollegeHallsPaginationSuccess) {
      final halls = state.halls;
      if (halls.isEmpty) {
        return _buildEmptyState();
      }
      return Column(
        children: [
          HallsGridViewPrimary(
            halls: halls,
            onHallPressed: widget.onView,
            facultyId: widget.facultyId,
            isReadOnly: widget.isReadOnly,
          ),
          if (state.isLoadingMore) ...[
            24.h.ph,
            const Center(child: CircularProgressIndicator()),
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
            Container(
              padding: EdgeInsets.all(24.r),
              decoration: BoxDecoration(color: const Color(0xFFF1F5F9), shape: BoxShape.circle),
              child: Icon(Icons.meeting_room_outlined, size: 48.r, color: const Color(0xFF94A3B8)),
            ),
            24.h.ph,
            Text(
              AppLocalizations.of(context)!.noHallsFound,
              style: GoogleFonts.cairo(fontSize: 18.sp, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
            ),
            8.h.ph,
            Text(
              _hasActiveFilters
                  ? AppLocalizations.of(context)!.tryAdjustingYourFilters
                  : AppLocalizations.of(context)!.noHallsAvailableInThisFaculty,
              style: GoogleFonts.cairo(fontSize: 14.sp, color: const Color(0xFF64748B)),
            ),
          ],
        ),
      ),
    );
  }
}
