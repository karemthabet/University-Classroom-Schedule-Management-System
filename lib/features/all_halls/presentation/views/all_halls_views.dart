import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/widgets/advanced_filters_card.dart';
import 'package:whatsapp/core/widgets/custom_text_form_field.dart';
import 'package:whatsapp/core/widgets/general_button.dart';
import 'package:whatsapp/features/college_halls/data/models/college_hall.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_cubit.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_state.dart';
import 'package:whatsapp/features/college_halls/presentation/widgets/add_hall_dialog.dart';
import 'package:whatsapp/features/create_schedule/presentation/views/hall_schedule_view.dart';
import 'package:whatsapp/features/faculty_admin/data/models/update_hall.dart';
import 'package:whatsapp/features/hall_details/data/models/hall_info.dart';
import 'package:whatsapp/features/request_hall/data/models/hall_type_model.dart';
import 'package:whatsapp/features/requests/data/services/request_service.dart';

class AllHallsView extends StatefulWidget {
  const AllHallsView({
    super.key,
    required this.onView,
    this.facultyId = 1,
    this.allFaculties = const [],
  });

  final Function(HallInfo hallInfo) onView;
  final int facultyId;
  final List<Map<String, dynamic>> allFaculties;

  @override
  State<AllHallsView> createState() => _AllHallsViewState();
}

class _AllHallsViewState extends State<AllHallsView> {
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
    context.read<CollegeHallsCubit>().getAllHalls();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.9) {
      final state = context.read<CollegeHallsCubit>().state;
      if (state is CollegeHallsPaginationSuccess &&
          state.hasNextPage &&
          !state.isLoadingMore) {
        // Check if filters are active
        if (_hasActiveFilters) {
          // Load next page with filters
          final queryParams = {
            if (_searchController.text.isNotEmpty)
              'Name': _searchController.text.trim(),
            if (_minCapacity != null) 'MinCapacity': _minCapacity,
            if (_maxCapacity != null) 'MaxCapacity': _maxCapacity,
            if (_hallTypeId != null) 'HallTypeId': _hallTypeId,
            if (_dayId != null) 'DayId': _dayId,
            if (_timeSlotId != null) 'TimeSlotId': _timeSlotId,
            if (_isAvailable != null) 'IsAvailable': _isAvailable,
          };
          context.read<CollegeHallsCubit>().getCollegeHallsWithFilters(
            queryParams: queryParams,
            pageNumber: state.pageNumber + 1,
          );
        } else {
          // Load next page without filters
          context.read<CollegeHallsCubit>().getAllHalls(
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
      //'FacultyId': widget.facultyId,
      if (_searchController.text.isNotEmpty)
        'Name': _searchController.text.trim(),
      if (minCapacity != null) 'MinCapacity': minCapacity,
      if (maxCapacity != null) 'MaxCapacity': maxCapacity,
      if (hallTypeId != null) 'HallTypeId': hallTypeId,
      if (dayId != null) 'DayId': dayId,
      if (timeSlotId != null) 'TimeSlotId': timeSlotId,
      if (isAvailable != null) 'IsAvailable': isAvailable,
      //'Primary': true,
    };

    context.read<CollegeHallsCubit>().getCollegeHallsWithFilters(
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
      _searchController.clear();
    });

    context.read<CollegeHallsCubit>().getAllHalls();
  }

  void _onSearchChanged(String value) {
    setState(() {});
    if (_searchDebounce?.isActive ?? false) _searchDebounce!.cancel();

    _searchDebounce = Timer(const Duration(milliseconds: 600), () {
      final trimmedValue = value.trim();

      if (trimmedValue.isNotEmpty) {
        context.read<CollegeHallsCubit>().searchHalls(
          name: trimmedValue,
          isPrimary: null,
          // facultyId: widget.facultyId,
        );
      } else if (!_hasOtherActiveFilters) {
        context.read<CollegeHallsCubit>().getAllHalls();
      } else {
        _applyFilters();
      }
    });
  }

  bool get _hasOtherActiveFilters {
    return _minCapacity != null ||
        _maxCapacity != null ||
        _hallTypeId != null ||
        _dayId != null ||
        _timeSlotId != null ||
        _isAvailable != null;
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
              Container(
                padding: EdgeInsets.all(24.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // ✅ Left Side: Title & Description
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(12.h),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade900.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Icon(
                                  Icons.hotel,
                                  color: Colors.blue.shade900,
                                  size: 28.sp,
                                ),
                              ),
                              16.w.pw,
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'All Halls',
                                    style: AppTextStyles.displayMedium(
                                      context,
                                    ).copyWith(
                                      color: Colors.blue.shade900,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  4.h.ph,
                                  Text(
                                    'Explore all halls',
                                    style: AppTextStyles.bodyMedium(
                                      context,
                                    ).copyWith(color: Colors.grey.shade600),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    16.w.pw,
                    GeneralButton(
                      onPressed: () async {
                        final result = await showDialog<bool>(
                          context: context,
                          builder: (context) => const AddHallDialog(),
                        );

                        if (result == true && mounted) {
                          context.read<CollegeHallsCubit>().getAllHalls();
                        }
                      },
                      text: 'Add New Hall',
                      icon: const Icon(Icons.add, color: AppColors.white),
                      isFullWidth: false,
                      width: 180.w,
                    ),
                  ],
                ),
              ),
              16.h.ph,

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
    print('🔍 Current state: ${state.runtimeType}');
    if (state is CollegeHallsPaginationSuccess) {
      print(
        '📊 Halls count: ${state.halls.length}, Total: ${state.totalCount}',
      );
    }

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
                    () => context.read<CollegeHallsCubit>().getAllHalls(),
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
      return HallsGridViewPrimaryAllHalls(
        halls: halls,
        onHallPressed: widget.onView,
      );
    } else if (state is CollegeHallsPaginationSuccess) {
      final halls = state.halls;
      print('🎯 Rendering ${halls.length} halls');
      if (halls.isEmpty) {
        return _buildEmptyState();
      }
      return Column(
        children: [
          HallsGridViewPrimaryAllHalls(
            halls: halls,
            onHallPressed: widget.onView,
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
}

class HallsGridViewPrimaryAllHalls extends StatelessWidget {
  const HallsGridViewPrimaryAllHalls({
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
    if (halls.isEmpty) {
      return const Center(child: Text('No halls available'));
    }

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount:
            MediaQuery.of(context).size.width > 1200
                ? 5
                : MediaQuery.of(context).size.width > 800
                ? 4
                : 3,
        crossAxisSpacing: 16.w,
        mainAxisSpacing: 16.h,
        childAspectRatio: 1.1,
      ),
      itemCount: halls.length,
      itemBuilder: (context, index) {
        final hall = halls[index];
        final hallInfo = HallInfo(
          id: hall.id,
          hallNumber: hall.number,
          capacity: hall.capacityOfStudy.toString(),
          type: hall.hallTypeName,
          faculty: hall.primaryFacultyName,
          location: 'Building ?, Floor ?',
        );

        return CustomHallGridCardAllHalls(
          hallInfo: hallInfo,
          onTap: () => onHallPressed?.call(hallInfo),
          facultyId: facultyId,
        );
      },
    );
  }
}

class CustomHallGridCardAllHalls extends StatefulWidget {
  const CustomHallGridCardAllHalls({
    super.key,
    required this.hallInfo,
    this.onTap,
    this.facultyId,
  });

  final HallInfo hallInfo;
  final VoidCallback? onTap;
  final int? facultyId;

  @override
  State<CustomHallGridCardAllHalls> createState() => _CustomHallGridCardState();
}

class _CustomHallGridCardState extends State<CustomHallGridCardAllHalls> {
  bool _isHovered = false;
  bool _isProcessing = false;

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
            title: Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.red[400],
                  size: 28.sp,
                ),
                12.w.pw,
                Text(
                  'Delete Hall',
                  style: AppTextStyles.titleLarge(
                    context,
                  ).copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            content: Text(
              'Are you sure you want to delete Hall ${widget.hallInfo.hallNumber}? This action cannot be undone.',
              style: AppTextStyles.bodyMedium(context),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Cancel',
                  style: AppTextStyles.bodyMedium(context).copyWith(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context);
                  await _deleteHall();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[400],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                child: Text(
                  'Delete',
                  style: AppTextStyles.bodyMedium(
                    context,
                  ).copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
    );
  }

  Future<void> _deleteHall() async {
    setState(() => _isProcessing = true);

    try {
      final success = await context.read<CollegeHallsCubit>().deleteHall(
        id: widget.hallInfo.id,
        facultyId: widget.facultyId!,
      );

      if (mounted) {
        if (success) {
          AppSnackBar.success(context, 'Hall deleted successfully');
          if (widget.facultyId != null) {
            context.read<CollegeHallsCubit>().getAllHalls();
          }
        } else {
          setState(() => _isProcessing = false);
          AppSnackBar.error(context, 'Failed to delete hall');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        AppSnackBar.error(context, 'Error: ${e.toString()}');
      }
    }
  }

  void _showEditDialog() {
    showDialog(
      context: context,
      builder:
          (dialogContext) => BlocProvider.value(
            value: context.read<CollegeHallsCubit>(),
            child: EditHallDialogAllHalls(
              hallInfo: widget.hallInfo,
              facultyId: widget.facultyId!,
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isProcessing) {
      return Container(
        padding: EdgeInsets.all(20.h),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppColors.primaryBlue,
                ),
              ),
              12.h.ph,
              Text(
                'Processing...',
                style: AppTextStyles.bodySmall(
                  context,
                ).copyWith(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      );
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.all(20.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color:
                  _isHovered
                      ? AppColors.primaryBlue.withOpacity(0.3)
                      : Colors.transparent,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color:
                    _isHovered
                        ? AppColors.primaryBlue.withOpacity(0.15)
                        : Colors.black.withOpacity(0.04),
                blurRadius: _isHovered ? 20 : 10,
                offset: Offset(0, _isHovered ? 8 : 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Hall Number Badge
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primaryBlue,
                      AppColors.primaryBlue.withOpacity(0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.meeting_room, color: Colors.white, size: 16.sp),
                    6.w.pw,
                    Flexible(
                      child: Text(
                        'Hall ${widget.hallInfo.hallNumber}',
                        style: AppTextStyles.titleMedium(context).copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontSize: 14.sp,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),

              16.h.ph,

              // Hall Details
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Capacity
                  _buildInfoRow(
                    icon: 'assets/icons/users.svg',
                    label: 'Capacity',
                    value: widget.hallInfo.capacity,
                    color: Colors.green[600]!,
                  ),

                  12.h.ph,

                  // Type
                  _buildInfoRow(
                    icon: 'assets/icons/type.svg',
                    label: 'Type',
                    value: widget.hallInfo.type,
                    color: Colors.orange[600]!,
                  ),
                ],
              ),

              const Spacer(),

              16.h.ph,
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) =>
                                HallScheduleView(hallInfo: widget.hallInfo),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 11.h),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.calendar_month_rounded, size: 16.sp),
                      8.w.pw,
                      Text(
                        'View Schedule',
                        style: AppTextStyles.bodyMedium(context).copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 12.sp,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // // Action Buttons
              // Row(
              //   children: [
              //     // Edit Button
              //     Expanded(
              //       child: OutlinedButton.icon(
              //         onPressed: _showEditDialog,
              //         style: OutlinedButton.styleFrom(
              //           foregroundColor: Colors.blue[600],
              //           side: BorderSide(color: Colors.blue[200]!, width: 1.5),
              //           shape: RoundedRectangleBorder(
              //             borderRadius: BorderRadius.circular(10.r),
              //           ),
              //           padding: EdgeInsets.symmetric(vertical: 10.h),
              //         ),
              //         icon: Icon(Icons.edit, size: 16.sp),
              //         label: Text(
              //           'Edit',
              //           style: AppTextStyles.bodySmall(context).copyWith(
              //             fontWeight: FontWeight.w600,
              //             fontSize: 12.sp,
              //           ),
              //         ),
              //       ),
              //     ),

              //     8.w.pw,

              //     // Delete Button
              //     Expanded(
              //       child: OutlinedButton.icon(
              //         onPressed: _showDeleteConfirmation,
              //         style: OutlinedButton.styleFrom(
              //           foregroundColor: Colors.red[400],
              //           side: BorderSide(color: Colors.red[200]!, width: 1.5),
              //           shape: RoundedRectangleBorder(
              //             borderRadius: BorderRadius.circular(10.r),
              //           ),
              //           padding: EdgeInsets.symmetric(vertical: 10.h),
              //         ),
              //         icon: Icon(Icons.delete, size: 16.sp),
              //         label: Text(
              //           'Delete',
              //           style: AppTextStyles.bodySmall(context).copyWith(
              //             fontWeight: FontWeight.w600,
              //             fontSize: 12.sp,
              //           ),
              //         ),
              //       ),
              //     ),
              //   ],
              // ),
            ],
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
  }) {
    return Row(
      children: [
        // Icon Container
        Container(
          padding: EdgeInsets.all(8.h),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child:
              icon != null
                  ? SvgPicture.asset(
                    icon,
                    width: 14.w,
                    height: 14.h,
                    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                  )
                  : Icon(iconData, size: 14.sp, color: color),
        ),
        12.w.pw,
        // Text Info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.bodySmall(
                  context,
                ).copyWith(color: Colors.grey[600], fontSize: 10.sp),
              ),
              2.h.ph,
              Text(
                value,
                style: AppTextStyles.bodyMedium(context).copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                  fontSize: 13.sp,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class EditHallDialogAllHalls extends StatefulWidget {
  const EditHallDialogAllHalls({
    super.key,
    required this.hallInfo,
    this.facultyId,
  });

  final HallInfo hallInfo;
  final int? facultyId;

  @override
  State<EditHallDialogAllHalls> createState() => _EditHallDialogPrimaryState();
}

class _EditHallDialogPrimaryState extends State<EditHallDialogAllHalls> {
  final _formKey = GlobalKey<FormState>();
  final _requestsService = getIt<RequestsService>();

  late final TextEditingController _hallNumberController;
  late final TextEditingController _capacityController;

  int? _selectedHallTypeId;
  String? _selectedFacultyName;

  late String _originalHallNumber;
  late String _originalCapacity;
  int? _originalHallTypeId;
  late String? _originalFacultyName;

  List<HallTypeModel> _hallTypes = [];
  bool _isLoadingTypes = false;
  bool _isSubmitting = false;

  static const Map<String, int> _faculties = {
    'Faculty of Medicine and Surgery': 1,
    'Faculty of Dentistry': 2,
    'Faculty of Pharmacy': 3,
    'Faculty of Physical Therapy': 4,
    'Faculty of Applied Health Sciences Technology': 5,
    'Faculty of Nursing': 6,
    'Faculty of Engineering': 7,
    'Faculty of Information Systems and Computer Science': 8,
    'Faculty of Applied Arts': 9,
    'Faculty of Economics': 10,
    'Faculty of Languages and Translation': 11,
    'Faculty of Media and Communication Arts': 12,
    'Faculty of Education': 13,
    'Faculty of Tourism and Hotels': 14,
  };

  @override
  void initState() {
    super.initState();

    // تهيئة الـ Controllers
    _hallNumberController = TextEditingController(
      text: widget.hallInfo.hallNumber,
    );
    _capacityController = TextEditingController(text: widget.hallInfo.capacity);

    // حفظ القيم الأصلية
    _originalHallNumber = widget.hallInfo.hallNumber;
    _originalCapacity = widget.hallInfo.capacity;

    // تهيئة Faculty Name من widget.facultyId
    if (widget.facultyId != null) {
      _selectedFacultyName =
          _faculties.entries
              .firstWhere(
                (entry) => entry.value == widget.facultyId,
                orElse: () => _faculties.entries.first,
              )
              .key;
      _originalFacultyName = _selectedFacultyName;
    }

    _loadHallTypes();
  }

  @override
  void dispose() {
    _hallNumberController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  // ✅ التحقق من صحة النموذج
  bool get _isFormValid {
    // التحقق من صحة الحقول المطلوبة
    final isHallNumberValid = _hallNumberController.text.trim().isNotEmpty;
    final isCapacityValid =
        _capacityController.text.trim().isNotEmpty &&
        int.tryParse(_capacityController.text.trim()) != null;
    final isHallTypeValid = _selectedHallTypeId != null;

    return isHallNumberValid && isCapacityValid && isHallTypeValid;
  }

  // ✅ التحقق من وجود تغييرات
  bool get _hasChanges {
    // نسمح بالحفظ طالما النموذج صالح
    return _isFormValid;
  }

  Future<void> _loadHallTypes() async {
    setState(() => _isLoadingTypes = true);
    try {
      final types = await _requestsService.getAllTypes();
      if (mounted) {
        setState(() {
          _hallTypes = types;
          // Match the current type name to typeId
          final currentType = types.firstWhere(
            (type) => type.typeName == widget.hallInfo.type,
            orElse: () => types.first,
          );
          _selectedHallTypeId = currentType.typeId;
          _originalHallTypeId = currentType.typeId;
          _isLoadingTypes = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingTypes = false);
        AppSnackBar.error(context, 'Failed to load hall types: $e');
      }
    }
  }

  Future<void> _updateHall() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_hasChanges) {
      if (mounted) {
        AppSnackBar.warning(context, 'No changes detected');
      }
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      String? number;
      int? capacityOfStudy;
      int? hallTypeId;
      int? primaryFacultyId;

      if (_hallNumberController.text.trim() != _originalHallNumber) {
        number = _hallNumberController.text.trim();
      }

      if (_capacityController.text.trim() != _originalCapacity) {
        capacityOfStudy = int.tryParse(_capacityController.text.trim());
      }

      if (_selectedHallTypeId != _originalHallTypeId) {
        hallTypeId = _selectedHallTypeId;
      }

      if (_selectedFacultyName != _originalFacultyName &&
          _selectedFacultyName != null) {
        primaryFacultyId = _faculties[_selectedFacultyName];
      }

      final updateHallModel = UpdateHallModel(
        number: number,
        capacityOfStudy: capacityOfStudy,
        hallTypeId: hallTypeId,
        primaryFacultyId: primaryFacultyId,
      );

      if (!updateHallModel.hasChanges) {
        if (mounted) {
          AppSnackBar.warning(context, 'No valid changes to save');
          setState(() => _isSubmitting = false);
        }
        return;
      }

      await context.read<CollegeHallsCubit>().updateHall(
        id: widget.hallInfo.id,
        updateHall: updateHallModel,
      );

      if (mounted) {
        Navigator.pop(context, true);
        AppSnackBar.success(context, 'Hall Updated Successfully');

        if (widget.facultyId != null) {
          context.read<CollegeHallsCubit>().getAllHalls();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        AppSnackBar.error(context, 'Failed to update hall: $e');
      }
    }
  }

  // ✅ تحديث حالة الحقول عند التغيير
  void _onFieldChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      backgroundColor: Colors.white,
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 600.w, maxHeight: 700.h),
        child: Padding(
          padding: EdgeInsets.all(32.h),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ==================== HEADER ====================
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(12.h),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        Icons.edit,
                        color: Colors.orange[600],
                        size: 28.sp,
                      ),
                    ),
                    16.w.pw,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Edit Hall ${widget.hallInfo.hallNumber}',
                            style: AppTextStyles.bodySmall(context).copyWith(
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF061023),
                            ),
                          ),
                          4.h.ph,
                          Text(
                            'Update hall information',
                            style: AppTextStyles.bodyMedium(
                              context,
                            ).copyWith(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.grey),
                      onPressed:
                          _isSubmitting
                              ? null
                              : () => Navigator.pop(context, null),
                    ),
                  ],
                ),

                32.h.ph,
                Divider(color: Colors.grey.shade200, thickness: 1),
                24.h.ph,

                // ==================== FORM CONTENT ====================
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _buildLabeledField(
                                label: 'Hall Number',
                                isRequired: true,
                                child: CustomTextFormField(
                                  onChanged: (value) => _onFieldChanged(),
                                  controller: _hallNumberController,
                                  hintText: 'e.g., 102',
                                  keyboardType: TextInputType.text,
                                  enabled: !_isSubmitting,
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Required';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ),
                            24.w.pw,
                            Expanded(
                              child: _buildLabeledField(
                                label: 'Capacity',
                                isRequired: true,
                                child: CustomTextFormField(
                                  onChanged: (value) => _onFieldChanged(),
                                  controller: _capacityController,
                                  hintText: 'e.g., 50',
                                  keyboardType: TextInputType.number,
                                  enabled: !_isSubmitting,
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Required';
                                    }
                                    final capacity = int.tryParse(value.trim());
                                    if (capacity == null || capacity <= 0) {
                                      return 'Invalid';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                        24.h.ph,

                        Row(
                          children: [
                            Expanded(
                              child: _buildLabeledField(
                                label: 'Hall Type',
                                isRequired: true,
                                child:
                                    _isLoadingTypes
                                        ? Container(
                                          height: 56.h,
                                          decoration: BoxDecoration(
                                            color: Colors.grey[100],
                                            borderRadius: BorderRadius.circular(
                                              12.r,
                                            ),
                                            border: Border.all(
                                              color: Colors.grey[300]!,
                                            ),
                                          ),
                                          child: const Center(
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          ),
                                        )
                                        : DropdownButtonFormField<int>(
                                          value: _selectedHallTypeId,
                                          isExpanded: true,
                                          decoration: _dropdownDecoration(
                                            'Select Hall Type',
                                          ),
                                          items:
                                              _hallTypes.map<
                                                DropdownMenuItem<int>
                                              >((type) {
                                                return DropdownMenuItem<int>(
                                                  value: type.typeId,
                                                  child: Text(
                                                    type.typeName,
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                );
                                              }).toList(),
                                          onChanged: (value) {
                                            setState(() {
                                              _selectedHallTypeId = value;
                                              _onFieldChanged();
                                            });
                                          },
                                        ),
                              ),
                            ),
                            24.w.pw,
                            Expanded(
                              child: _buildLabeledField(
                                label: 'Faculty',
                                isRequired: true,
                                child: DropdownButtonFormField<String>(
                                  value: _selectedFacultyName,
                                  isExpanded: true,
                                  decoration: _dropdownDecoration(
                                    'Select Faculty',
                                  ),
                                  items:
                                      _faculties.keys.map((faculty) {
                                        return DropdownMenuItem<String>(
                                          value: faculty,
                                          child: Text(
                                            faculty,
                                            style: GoogleFonts.poppins(
                                              fontSize: 14,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        );
                                      }).toList(),
                                  onChanged:
                                      _isSubmitting
                                          ? null
                                          : (value) {
                                            _selectedFacultyName = value;
                                            _onFieldChanged();
                                          },
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Required';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                24.h.ph,
                Divider(color: Colors.grey.shade200, thickness: 1),
                24.h.ph,

                // ==================== ACTION BUTTONS ====================
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed:
                            _isSubmitting
                                ? null
                                : () => Navigator.pop(context, null),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.grey.shade700,
                          side: BorderSide(
                            color: Colors.grey.shade300,
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                        ),
                        child: Text(
                          'Cancel',
                          style: AppTextStyles.bodyLarge(
                            context,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    16.w.pw,
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed:
                            (_isSubmitting || !_hasChanges)
                                ? null
                                : _updateHall,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange[600],
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey[300],
                          disabledForegroundColor: Colors.grey[500],
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                        ),
                        icon:
                            _isSubmitting
                                ? SizedBox(
                                  width: 20.w,
                                  height: 20.h,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                                : Icon(Icons.check, size: 20.sp),
                        label: Text(
                          _isSubmitting ? 'Updating...' : 'Update Hall',
                          style: AppTextStyles.bodyLarge(context).copyWith(
                            fontWeight: FontWeight.w600,
                            color:
                                (_isSubmitting || !_hasChanges)
                                    ? Colors.grey[500]
                                    : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _dropdownDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(
        color: const Color(0xFF7E7E7E),
        fontSize: 14,
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: Color(0xFFCECECE)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: Color(0xFFCECECE)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: Color(0xFF12527F), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
    );
  }

  Widget _buildLabeledField({
    required String label,
    required Widget child,
    bool isRequired = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: AppTextStyles.bodyLarge(context).copyWith(
                fontWeight: FontWeight.w600,
                color: const Color(0xFF061023),
              ),
            ),
            if (isRequired) ...[
              4.w.pw,
              Text(
                '*',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
        8.h.ph,
        child,
      ],
    );
  }
}
