import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/widgets/advanced_filters_card.dart';
import 'package:whatsapp/core/widgets/custom_text_form_field.dart';
import 'package:whatsapp/core/widgets/general_button.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_cubit.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_state.dart';
import 'package:whatsapp/features/college_halls/presentation/widgets/halls_grid_view.dart';

class AllHallsFacultyAdminView extends StatefulWidget {
  const AllHallsFacultyAdminView({
    super.key,
    this.facultyId = 1,
    this.allFaculties = const [],
  });

  final int facultyId;
  final List<Map<String, dynamic>> allFaculties;

  @override
  State<AllHallsFacultyAdminView> createState() => _AllHallsFacultyAdminViewState();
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
  String? _hallOwnership; // null = All, 'primary' = Primary, 'shared' = Shared

  @override
  void initState() {
    super.initState();
    context.read<CollegeHallsCubit>().fetchHalls();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchDebounce?.cancel();
    super.dispose();
  }

  bool get _hasActiveFilters {
    return _minCapacity != null ||
        _maxCapacity != null ||
        _hallTypeId != null ||
        _dayId != null ||
        _timeSlotId != null ||
        _isAvailable != null ||
        _hallOwnership != null ||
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

    final queryParams = {
      'FacultyId': widget.facultyId,
      if (_searchController.text.isNotEmpty)
        'Name': _searchController.text.trim(),
      if (minCapacity != null) 'MinCapacity': minCapacity,
      if (maxCapacity != null) 'MaxCapacity': maxCapacity,
      if (hallTypeId != null) 'HallTypeId': hallTypeId,
      if (dayId != null) 'DayId': dayId,
      if (timeSlotId != null) 'TimeSlotId': timeSlotId,
      if (isAvailable != null) 'IsAvailable': isAvailable,
      if (_hallOwnership == 'primary') 'Primary': true,
      if (_hallOwnership == 'shared') 'Primary': false,
    };

    context.read<CollegeHallsCubit>().fetchCollegeHallsWithFilters(
      queryParams: queryParams,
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
      _hallOwnership = null;
      _searchController.clear();
    });

    context.read<CollegeHallsCubit>().fetchHalls();
  }

  void _onSearchChanged(String value) {
    if (_searchDebounce?.isActive ?? false) _searchDebounce!.cancel();

    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      if (value.trim().isEmpty) {
        if (_hasOtherActiveFilters) {
          _applyFilters();
        } else {
          context.read<CollegeHallsCubit>().getHallsByPrimaryFacultyIdAsync(
            facultyId: widget.facultyId,
          );
        }
      } else {
        final queryParams = {
          'FacultyId': widget.facultyId,
          'Name': value.trim(),
          if (_minCapacity != null) 'MinCapacity': _minCapacity,
          if (_maxCapacity != null) 'MaxCapacity': _maxCapacity,
          if (_hallTypeId != null) 'HallTypeId': _hallTypeId,
          if (_dayId != null) 'DayId': _dayId,
          if (_timeSlotId != null) 'TimeSlotId': _timeSlotId,
          if (_isAvailable != null) 'IsAvailable': _isAvailable,
          if (_hallOwnership == 'primary') 'Primary': true,
          if (_hallOwnership == 'shared') 'Primary': false,
        };

        context.read<CollegeHallsCubit>().fetchCollegeHallsWithFilters(
          queryParams: queryParams,
        );
      }
    });
  }

  bool get _hasOtherActiveFilters {
    return _minCapacity != null ||
        _maxCapacity != null ||
        _hallTypeId != null ||
        _dayId != null ||
        _timeSlotId != null ||
        _isAvailable != null ||
        _hallOwnership != null;
  }

  void _applyFilters() {
    _onApplyFilters(
      minCapacity: _minCapacity,
      maxCapacity: _maxCapacity,
      hallTypeId: _hallTypeId,
      dayId: _dayId,
      timeSlotId: _timeSlotId,
      isAvailable: _isAvailable,
    );
  }

  void _onHallOwnershipChanged(String? value) {
    setState(() {
      _hallOwnership = value;
    });
    
    // Apply filters immediately when ownership changes
    _applyFilters();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SingleChildScrollView(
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
                            BlocBuilder<CollegeHallsCubit, CollegeHallsState>(
                              builder: (context, state) {
                                if (state is CollegeHallsSuccess) {
                                  final hallCount = state.halls.length;
                                  return Text(
                                    '$hallCount Assigned Hall${hallCount != 1 ? 's' : ''} Found',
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

              // ==================== HALL OWNERSHIP FILTER ====================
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
                    Text(
                      'Hall Ownership',
                      style: AppTextStyles.titleMedium(context).copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                    12.h.ph,
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _hallOwnership,
                          isExpanded: true,
                          icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.primaryBlue),
                          hint: Text(
                            'All Halls (Primary & Shared)',
                            style: AppTextStyles.bodyMedium(context).copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                          items: [
                            DropdownMenuItem<String>(
                              value: null,
                              child: Row(
                                children: [
                                  Icon(Icons.view_list, size: 20.sp, color: Colors.grey[700]),
                                  12.w.pw,
                                  Text(
                                    'All Halls (Primary & Shared)',
                                    style: AppTextStyles.bodyMedium(context),
                                  ),
                                ],
                              ),
                            ),
                            DropdownMenuItem<String>(
                              value: 'primary',
                              child: Row(
                                children: [
                                  Icon(Icons.school, size: 20.sp, color: AppColors.primaryBlue),
                                  12.w.pw,
                                  Text(
                                    'Primary College Halls',
                                    style: AppTextStyles.bodyMedium(context),
                                  ),
                                ],
                              ),
                            ),
                            DropdownMenuItem<String>(
                              value: 'shared',
                              child: Row(
                                children: [
                                  Icon(Icons.share, size: 20.sp, color: Colors.orange),
                                  12.w.pw,
                                  Text(
                                    'Shared Halls',
                                    style: AppTextStyles.bodyMedium(context),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          onChanged: _onHallOwnershipChanged,
                        ),
                      ),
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
                  hintText: 'Search by hall name or number...',
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  suffixIcon:
                      _searchController.text.isNotEmpty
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
                              'Advanced Filters',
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
                                  'Active',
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
                            label: const Text('Clear All'),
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
              BlocBuilder<CollegeHallsCubit, CollegeHallsState>(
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
                              'Results',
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
                                  style: AppTextStyles.bodyMedium(
                                    context,
                                  ).copyWith(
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
                'Error Loading Halls',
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
                text: 'Retry',
                onPressed:
                    () => context
                        .read<CollegeHallsCubit>()
                        .getAssignHallsForFacultyIdAsync(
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
                  'No Halls Found',
                  style: AppTextStyles.titleLarge(
                    context,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
                8.h.ph,
                Text(
                  _hasActiveFilters
                      ? 'Try adjusting your filters'
                      : 'No halls available in this faculty',
                  style: AppTextStyles.bodyMedium(
                    context,
                  ).copyWith(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        );
      }
      return HallsGridView(halls: halls, onHallPressed: (hall){});
    }
    return const SizedBox.shrink();
  }
}