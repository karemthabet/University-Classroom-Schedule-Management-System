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
import 'package:whatsapp/features/college_halls/presentation/widgets/add_hall_dialog.dart';
import 'package:whatsapp/features/college_halls/presentation/widgets/halls_grid_view.dart';
import 'package:whatsapp/features/hall_details/data/models/hall_info.dart';

class CollegeHallsView extends StatefulWidget {
  const CollegeHallsView({
    super.key,
    required this.facultyName,
    required this.onView,
    this.facultyId = 1,
    this.allFaculties = const [], // قائمة كل الكليات
  });

  final String facultyName;
  final Function(HallInfo hallInfo) onView;
  final int facultyId;
  final List<Map<String, dynamic>> allFaculties;

  @override
  State<CollegeHallsView> createState() => _CollegeHallsViewState();
}

class _CollegeHallsViewState extends State<CollegeHallsView> {
  final TextEditingController _searchController = TextEditingController();

  // Advanced filter states
  int? _minCapacity;
  int? _maxCapacity;
  int? _hallTypeId;
  int? _facultyId;
  int? _dayId;
  int? _timeSlotId;
  bool? _isAvailable;

  @override
  void initState() {
    super.initState();
    _fetchHalls();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    Future.delayed(const Duration(milliseconds: 500), () {
      if (_searchController.text == _searchController.text) {
        _fetchHalls();
      }
    });
  }

  void _fetchHalls() {
    final searchQuery = _searchController.text.trim();

    // ✅ بناء query parameters
    final Map<String, dynamic> queryParams = {
      'FacultyId': _facultyId ?? widget.facultyId,
    };

    if (searchQuery.isNotEmpty) {
      queryParams['search'] = searchQuery;
    }

    if (_minCapacity != null) {
      queryParams['MinCapacity'] = _minCapacity;
    }

    if (_maxCapacity != null) {
      queryParams['MaxCapacity'] = _maxCapacity;
    }

    if (_hallTypeId != null) {
      queryParams['HallTypeId'] = _hallTypeId;
    }

    if (_dayId != null) {
      queryParams['DayId'] = _dayId;
    }

    if (_timeSlotId != null) {
      queryParams['TimeSlotId'] = _timeSlotId;
    }

    if (_isAvailable != null) {
      queryParams['IsAvailable'] = _isAvailable;
    }

    // ✅ استدعاء الـ API
    context.read<CollegeHallsCubit>().fetchCollegeHallsWithFilters(
          queryParams: queryParams,
        );
  }

  void _onApplyFilters({
    int? minCapacity,
    int? maxCapacity,
    int? hallTypeId,
    int? facultyId,
    int? dayId,
    int? timeSlotId,
    bool? isAvailable,
  }) {
    setState(() {
      _minCapacity = minCapacity;
      _maxCapacity = maxCapacity;
      _hallTypeId = hallTypeId;
      _facultyId = facultyId;
      _dayId = dayId;
      _timeSlotId = timeSlotId;
      _isAvailable = isAvailable;
    });
    _fetchHalls();
  }

  void _clearFilters() {
    setState(() {
      _minCapacity = null;
      _maxCapacity = null;
      _hallTypeId = null;
      _facultyId = null;
      _dayId = null;
      _timeSlotId = null;
      _isAvailable = null;
      _searchController.clear();
    });
    _fetchHalls();
  }

  bool get _hasActiveFilters {
    return _minCapacity != null ||
        _maxCapacity != null ||
        _hallTypeId != null ||
        _facultyId != null ||
        _dayId != null ||
        _timeSlotId != null ||
        _isAvailable != null ||
        _searchController.text.isNotEmpty;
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
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'All Faculties / ',
                            style: AppTextStyles.bodyLarge(context).copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                          TextSpan(
                            text: widget.facultyName,
                            style: AppTextStyles.bodyLarge(context).copyWith(
                              color: AppColors.primaryBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    24.h.ph,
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
                                  final hallCount =
                                      state.collegeHalls.halls?.length ?? 0;
                                  return Text(
                                    '$hallCount Hall${hallCount != 1 ? 's' : ''} Found',
                                    style: AppTextStyles.bodyMedium(context)
                                        .copyWith(
                                      color: Colors.grey[600],
                                    ),
                                  );
                                }
                                return const SizedBox.shrink();
                              },
                            ),
                          ],
                        ),
                        GeneralButton(
                          onPressed: () {
                            showDialog(
                              context: Navigator.of(context, rootNavigator: true).context,
                              builder: (context) => const AddHallDialog(),
                            );
                          },
                          text: 'Add New Hall',
                          icon: const Icon(Icons.add, color: AppColors.white),
                          isFullWidth: false,
                          width: 180.w,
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
                  hintText: 'Search by hall name or number...',
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            _fetchHalls();
                          },
                          icon: const Icon(Icons.clear, color: Colors.grey),
                        )
                      : null,
                  onFieldSubmitted: (value) => _fetchHalls(),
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
                              style: AppTextStyles.titleLarge(context).copyWith(
                                fontWeight: FontWeight.w600,
                              ),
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
                      ],
                    ),
                    16.h.ph,
                    AdvancedFiltersCard(
                      faculties: widget.allFaculties,
                      onApplyFilters: _onApplyFilters,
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
                                  color:
                                      AppColors.primaryBlue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20.r),
                                ),
                                child: Text(
                                  '${state.collegeHalls.halls?.length ?? 0} Halls',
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
                'Error Loading Halls',
                style: AppTextStyles.titleLarge(context).copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              8.h.ph,
              Text(
                state.errorMessage,
                style: AppTextStyles.bodyMedium(context).copyWith(
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              24.h.ph,
              GeneralButton(
                text: 'Retry',
                onPressed: _fetchHalls,
                width: 120.w,
                isFullWidth: false,
              ),
            ],
          ),
        ),
      );
    } else if (state is CollegeHallsSuccess) {
      final halls = state.collegeHalls.halls ?? [];
      if (halls.isEmpty) {
        return SizedBox(
          height: 300.h,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.meeting_room_outlined,
                    size: 64.sp, color: Colors.grey[400]),
                16.h.ph,
                Text(
                  'No Halls Found',
                  style: AppTextStyles.titleLarge(context).copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                8.h.ph,
                Text(
                  'Try adjusting your filters',
                  style: AppTextStyles.bodyMedium(context).copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        );
      }
      return HallsGridView(
        halls: halls,
        onHallPressed: widget.onView,
      );
    }
    return const SizedBox.shrink();
  }
}