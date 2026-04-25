import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
  });

  final String facultyName;
  final Function(HallInfo hallInfo) onView;
  final int facultyId;
  final List<Map<String, dynamic>> allFaculties;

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
                padding: EdgeInsets.all(24.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.facultyName,
                              style: AppTextStyles.displayMedium(context),
                            ),
                            8.h.ph,
                            BlocBuilder<CollegeHallsCubit, CollegeHallsState>(
                              builder: (context, state) {
                                if (state is CollegeHallsSuccess) {
                                  final hallCount = state.halls.length;
                                  return Text(
                                    '$hallCount Primary Hall${hallCount != 1 ? 's' : ''} Found',
                                    style: AppTextStyles.bodyMedium(
                                      context,
                                    ).copyWith(color: Colors.grey[600]),
                                  );
                                }
                                return const SizedBox.shrink();
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              24.h.ph,

              // ==================== SEARCH ====================
              Container(
                padding: EdgeInsets.all(16.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: CustomTextFormField(
                  keyboardType: TextInputType.text,
                  controller: _searchController,
                  hintText: AppLocalizations.of(
                    context,
                  )!.searchByHallNameOrNumber,
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            _onSearchChanged('');
                          },
                          icon: const Icon(Icons.clear, color: Colors.grey),
                        )
                      : null,
                  onChanged: _onSearchChanged,
                ),
              ),

              24.h.ph,

              // ==================== ADVANCED FILTERS ====================
              Container(
                padding: EdgeInsets.all(20.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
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
                              style: AppTextStyles.titleLarge(
                                context,
                              ).copyWith(fontWeight: FontWeight.w600),
                            ),
                            if (_hasActiveFilters) ...[
                              8.w.pw,
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryBlue,
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Text(
                                  AppLocalizations.of(context)!.active,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (_hasActiveFilters)
                          TextButton.icon(
                            onPressed: _clearFilters,
                            icon: const Icon(Icons.clear_all, size: 18),
                            label: Text(AppLocalizations.of(context)!.clearAll),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.red[400],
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
              ),

              32.h.ph,

              // ==================== RESULTS ====================
              BlocConsumer<CollegeHallsCubit, CollegeHallsState>(
                listener: (context, state) {
                  if (state is CollegeHallsFailure) {
                    AppSnackBar.error(context, state.errorMessage);
                  }
                },
                builder: (context, state) {
                  return Container(
                    padding: EdgeInsets.all(24.h),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              AppLocalizations.of(context)!.results,
                              style: AppTextStyles.displayLarge(context),
                            ),
                            if (state is CollegeHallsSuccess)
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 6.h,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryBlue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20.r),
                                ),
                                child: Text(
                                  '${state.halls.length} Halls',
                                  style: AppTextStyles.bodyMedium(context)
                                      .copyWith(
                                        color: AppColors.primaryBlue,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              )
                            else if (state is CollegeHallsPaginationSuccess)
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 6.h,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryBlue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20.r),
                                ),
                                child: Text(
                                  '${state.totalCount} Halls',
                                  style: AppTextStyles.bodyMedium(context)
                                      .copyWith(
                                        color: AppColors.primaryBlue,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                          ],
                        ),
                        24.h.ph,
                        _buildStateContent(state),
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
              Icon(Icons.error_outline, size: 64.sp, color: Colors.red[300]),
              16.h.ph,
              Text(
                AppLocalizations.of(context)!.errorLoadingHalls,
                style: AppTextStyles.titleLarge(
                  context,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
              8.h.ph,
              Text(
                state.errorMessage,
                style: AppTextStyles.bodyMedium(
                  context,
                ).copyWith(color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
              24.h.ph,
              GeneralButton(
                text: AppLocalizations.of(context)!.retry,
                onPressed: () => context
                    .read<CollegeHallsCubit>()
                    .getHallsByPrimaryFacultyIdAsync(
                      facultyId: widget.facultyId,
                    ),
                width: 120.w,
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
      return HallsGridViewPrimary(
        halls: halls,
        onHallPressed: widget.onView,
        facultyId: widget.facultyId,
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
            Icon(
              Icons.meeting_room_outlined,
              size: 64.sp,
              color: Colors.grey[400],
            ),
            16.h.ph,
            Text(
              AppLocalizations.of(context)!.noHallsFound,
              style: AppTextStyles.titleLarge(
                context,
              ).copyWith(fontWeight: FontWeight.w600),
            ),
            8.h.ph,
            Text(
              _hasActiveFilters
                  ? AppLocalizations.of(context)!.tryAdjustingYourFilters
                  : AppLocalizations.of(context)!.noHallsAvailableInThisFaculty,
              style: AppTextStyles.bodyMedium(
                context,
              ).copyWith(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}
