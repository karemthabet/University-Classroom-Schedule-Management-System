import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/widgets/advanced_filters_card.dart';
import 'package:whatsapp/core/widgets/custom_text_form_field.dart';
import 'package:whatsapp/core/widgets/general_button.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/utils/constants/app_constants.dart';
import 'package:whatsapp/features/all_halls/presentation/views/all_halls_views.dart';
import 'package:whatsapp/features/college_halls/data/models/college_hall.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_cubit.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_state.dart';
import 'package:whatsapp/features/create_schedule/presentation/views/hall_schedule_view.dart';
import 'package:whatsapp/features/hall_details/data/models/hall_info.dart';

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

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    // ✅ Load primary halls on init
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
      queryParams: _queryParams,
      pageNumber: pageNumber,
    );
  }

  Map<String, dynamic> get _queryParams {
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
      queryParams: _queryParams,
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
      queryParams: _queryParams,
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

    // ✅ Apply filters immediately when ownership changes
    context.read<CollegeHallsCubit>().getCollegeHallsWithFilters(
      queryParams: _queryParams,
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
                                  final hallType =
                                      _hallOwnership == 'primary'
                                          ? 'Primary'
                                          : 'Shared';
                                  return Text(
                                    '$hallCount $hallType Hall${hallCount != 1 ? 's' : ''} Found',
                                    style: AppTextStyles.bodyMedium(
                                      context,
                                    ).copyWith(color: Colors.grey[600]),
                                  );
                                } else if (state
                                    is CollegeHallsPaginationSuccess) {
                                  final hallCount = state.totalCount;
                                  final hallType =
                                      _hallOwnership == 'primary'
                                          ? 'Primary'
                                          : 'Shared';
                                  return Text(
                                    '$hallCount $hallType Hall${hallCount != 1 ? 's' : ''} Found',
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
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _hallOwnership,
                          isExpanded: true,
                          icon: const Icon(
                            Icons.keyboard_arrow_down,
                            color: AppColors.primaryBlue,
                          ),
                          items: [
                            DropdownMenuItem<String>(
                              value: 'primary',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.school,
                                    size: 20.sp,
                                    color: AppColors.primaryBlue,
                                  ),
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
                                  Icon(
                                    Icons.share,
                                    size: 20.sp,
                                    color: Colors.orange,
                                  ),
                                  12.w.pw,
                                  Text(
                                    'Shared Halls',
                                    style: AppTextStyles.bodyMedium(context),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          onChanged: onHallOwnershipChanged,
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
                onPressed: _loadPrimaryHalls,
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
                      : 'No ${_hallOwnership == 'primary' ? 'primary' : 'shared'} halls available',
                  style: AppTextStyles.bodyMedium(
                    context,
                  ).copyWith(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        );
      }
      return HallsGridViewFacultyAdmin(
        halls: halls,
        onHallPressed: (hall) {},
        facultyId: widget.facultyId,
      );
    } else if (state is CollegeHallsPaginationSuccess) {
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
                      : 'No ${_hallOwnership == 'primary' ? 'primary' : 'shared'} halls available',
                  style: AppTextStyles.bodyMedium(
                    context,
                  ).copyWith(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        );
      }
      return Column(
        children: [
          HallsGridViewFacultyAdmin(
            halls: halls,
            onHallPressed: (hall) {},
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
  bool isHovered = false;
  bool isProcessing = false;

  void showDeleteConfirmation() {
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
                  await deleteHall();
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

  Future<void> deleteHall() async {
    setState(() => isProcessing = true);

    try {
      final success = await context.read<CollegeHallsCubit>().deleteHall(
        id: widget.hallInfo.id,
        facultyId:
            widget.facultyId ??
            GetStoragePrefs.read(AppConstants.facultyId) ??
            1,
      );

      if (mounted) {
        if (success) {
          AppSnackBar.success(context, 'Hall deleted successfully');
          context.read<CollegeHallsCubit>().getAllHalls();
        } else {
          setState(() => isProcessing = false);
          AppSnackBar.error(context, 'Failed to delete hall');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => isProcessing = false);
        AppSnackBar.error(context, 'Error: ${e.toString()}');
      }
    }
  }

  void showEditDialog() {
    showDialog(
      context: context,
      builder:
          (dialogContext) => BlocProvider.value(
            value: context.read<CollegeHallsCubit>(),
            child: EditHallDialogAllHalls(
              hallInfo: widget.hallInfo,
              facultyId: widget.facultyId,
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isProcessing) {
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
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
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
                  isHovered
                      ? AppColors.primaryBlue.withOpacity(0.3)
                      : Colors.transparent,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color:
                    isHovered
                        ? AppColors.primaryBlue.withOpacity(0.15)
                        : Colors.black.withOpacity(0.04),
                blurRadius: isHovered ? 20 : 10,
                offset: Offset(0, isHovered ? 8 : 4),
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
                  buildInfoRow(
                    icon: 'assets/icons/users.svg',
                    label: 'Capacity',
                    value: widget.hallInfo.capacity,
                    color: Colors.green[600]!,
                  ),

                  12.h.ph,

                  // Type
                  buildInfoRow(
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

  Widget buildInfoRow({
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
