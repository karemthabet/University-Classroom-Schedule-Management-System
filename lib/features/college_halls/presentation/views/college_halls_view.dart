import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/widgets/custom_text_form_field.dart';
import 'package:whatsapp/core/widgets/general_button.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_cubit.dart';
import 'package:whatsapp/features/college_halls/presentation/widgets/add_hall_dialog.dart';
import 'package:whatsapp/features/college_halls/presentation/widgets/halls_grid_view.dart';
import 'package:whatsapp/features/hall_details/data/models/hall_info.dart';

class CustomFiltersCard extends StatefulWidget {
  const CustomFiltersCard({
    super.key,
    required this.capacities,
    required this.types,
    required this.states,
    required this.days,
    required this.periods,
    this.onFilterChanged,
  });

  final List<String> capacities;
  final List<String> types;
  final List<String> states;
  final List<String> days;
  final List<String> periods;
  final Function({
    String? capacity,
    String? type,
    String? state,
    String? day,
    String? period,
  })? onFilterChanged;

  @override
  State<CustomFiltersCard> createState() => _CustomFiltersCardState();
}

class _CustomFiltersCardState extends State<CustomFiltersCard> {
  String? _selectedCapacity;
  String? _selectedType;
  String? _selectedState;
  String? _selectedDay;
  String? _selectedPeriod;

  void _updateFilters() {
    widget.onFilterChanged?.call(
      capacity: _selectedCapacity == widget.capacities.first ? null : _selectedCapacity,
      type: _selectedType == widget.types.first ? null : _selectedType,
      state: _selectedState == widget.states.first ? null : _selectedState,
      day: _selectedDay == widget.days.first ? null : _selectedDay,
      period: _selectedPeriod == widget.periods.first ? null : _selectedPeriod,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Capacity Filter
        _buildFilterSection(
          title: 'Capacity',
          icon: Icons.people_outline,
          items: widget.capacities,
          selectedItem: _selectedCapacity,
          onChanged: (value) {
            setState(() => _selectedCapacity = value);
            _updateFilters();
          },
        ),
        
        16.h.ph,
        
        // Type Filter
        _buildFilterSection(
          title: 'Hall Type',
          icon: Icons.category_outlined,
          items: widget.types,
          selectedItem: _selectedType,
          onChanged: (value) {
            setState(() => _selectedType = value);
            _updateFilters();
          },
        ),
        
        16.h.ph,
        
        // State Filter
        _buildFilterSection(
          title: 'Status',
          icon: Icons.info_outline,
          items: widget.states,
          selectedItem: _selectedState,
          onChanged: (value) {
            setState(() => _selectedState = value);
            _updateFilters();
          },
        ),
        
        16.h.ph,
        
        // Schedule Filters Row
        Row(
          children: [
            Expanded(
              child: _buildFilterSection(
                title: 'Day',
                icon: Icons.calendar_today_outlined,
                items: widget.days,
                selectedItem: _selectedDay,
                onChanged: (value) {
                  setState(() => _selectedDay = value);
                  _updateFilters();
                },
              ),
            ),
            16.w.pw,
            Expanded(
              child: _buildFilterSection(
                title: 'Time Period',
                icon: Icons.access_time_outlined,
                items: widget.periods,
                selectedItem: _selectedPeriod,
                onChanged: (value) {
                  setState(() => _selectedPeriod = value);
                  _updateFilters();
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFilterSection({
    required String title,
    required IconData icon,
    required List<String> items,
    required String? selectedItem,
    required Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18.sp, color: AppColors.primaryBlue),
            8.w.pw,
            Text(
              title,
              style: AppTextStyles.bodyLarge(context).copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        12.h.ph,
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: selectedItem ?? items.first,
              icon: const  Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.primaryBlue,
              ),
              style: AppTextStyles.bodyMedium(context).copyWith(
                color: Colors.black87,
              ),
              dropdownColor: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              items: items.map((String item) {
                final isAll = item.startsWith('All');
                return DropdownMenuItem<String>(
                  value: item,
                  child: Row(
                    children: [
                      if (!isAll) ...[
                        Container(
                          width: 8.w,
                          height: 8.h,
                          decoration: BoxDecoration(
                            color: _getColorForItem(item),
                            shape: BoxShape.circle,
                          ),
                        ),
                        12.w.pw,
                      ],
                      Expanded(
                        child: Text(
                          item,
                          style: TextStyle(
                            fontWeight: isAll ? FontWeight.w400 : FontWeight.w500,
                            color: isAll ? Colors.grey[600] : Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Color _getColorForItem(String item) {
    // Add color coding for different items
    if (item.contains('Small') || item.contains('Empty')) {
      return Colors.green;
    } else if (item.contains('Medium') || item.contains('Shared')) {
      return Colors.orange;
    } else if (item.contains('Large') || item.contains('Occupied')) {
      return Colors.red;
    } else if (item.contains('Lab')) {
      return Colors.purple;
    } else if (item.contains('Lecture')) {
      return Colors.blue;
    }
    return AppColors.primaryBlue;
  }
}
class CollegeHallsView extends StatefulWidget {
  const CollegeHallsView({
    super.key,
    required this.facultyName,
    required this.onView,
    this.facultyId = 1,
  });
  final String facultyName;
  final Function(HallInfo hallInfo) onView;
  final int facultyId;

  @override
  State<CollegeHallsView> createState() => _CollegeHallsViewState();
}

class _CollegeHallsViewState extends State<CollegeHallsView> {
  final TextEditingController _searchController = TextEditingController();
  
  // Filter states
  String? _selectedCapacity;
  String? _selectedType;
  String? _selectedState;
  String? _selectedDay;
  String? _selectedPeriod;

  @override
  void initState() {
    super.initState();
    // Load initial data
    _fetchHalls();
    
    // Add listener for real-time search
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    // Debounce search - only search after user stops typing for 500ms
    Future.delayed(const Duration(milliseconds: 500), () {
      if (_searchController.text == _searchController.text) {
        _fetchHalls();
      }
    });
  }

  void _fetchHalls() {
    final searchQuery = _searchController.text.trim();
    
    context.read<CollegeHallsCubit>().fetchCollegeHalls(
      facultyId: widget.facultyId,
      searchQuery: searchQuery.isEmpty ? null : searchQuery,
      hallType: _selectedType,
      capacity: _selectedCapacity,
      status: _selectedState,
    );
  }

  void _onFilterChanged({
    String? capacity,
    String? type,
    String? state,
    String? day,
    String? period,
  }) {
    setState(() {
      _selectedCapacity = capacity;
      _selectedType = type;
      _selectedState = state;
      _selectedDay = day;
      _selectedPeriod = period;
    });
    _fetchHalls();
  }

  void _clearFilters() {
    setState(() {
      _selectedCapacity = null;
      _selectedType = null;
      _selectedState = null;
      _selectedDay = null;
      _selectedPeriod = null;
      _searchController.clear();
    });
    _fetchHalls();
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
              // Header Section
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
                    // Breadcrumb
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
                    
                    // Title and Add Button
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
                                  final hallCount = state.collegeHalls.halls?.length ?? 0;
                                  return Text(
                                    '$hallCount Hall${hallCount != 1 ? 's' : ''} Available',
                                    style: AppTextStyles.bodyMedium(context).copyWith(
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

              // Search Bar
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

              // Filters Section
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
                        Text(
                          'Filters',
                          style: AppTextStyles.titleLarge(context).copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (_selectedCapacity != null ||
                            _selectedType != null ||
                            _selectedState != null)
                          TextButton.icon(
                            onPressed: _clearFilters,
                            icon: const Icon(Icons.clear_all, size: 18),
                            label: const Text('Clear All'),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primaryBlue,
                            ),
                          ),
                      ],
                    ),
                    16.h.ph,
                    CustomFiltersCard(
                      capacities: const [
                        'All Capacity',
                        'Small (Less than 100)',
                        'Medium (100-150)',
                        'Large (More than 150)',
                      ],
                      types: const [
                        'All Types',
                        'Lecture Hall',
                        'Lab',
                        'Drawing Hall'
                      ],
                      states: const [
                        'All State',
                        'Empty',
                        'Occupied',
                        'Shared'
                      ],
                      days: const [
                        'All Days',
                        'Sunday',
                        'Monday',
                        'Tuesday',
                        'Wednesday',
                        'Thursday',
                      ],
                      periods: const [
                        'All Time',
                        '8:45 AM',
                        '10:30 AM',
                        '12:30 PM',
                        '2:20 PM',
                      ],
                      onFilterChanged: _onFilterChanged,
                    ),
                  ],
                ),
              ),

              32.h.ph,

              // Results Section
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
                              'All Halls',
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
                                  '${state.collegeHalls.halls?.length ?? 0} Results',
                                  style: AppTextStyles.bodyMedium(context).copyWith(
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
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    } else if (state is CollegeHallsFailure) {
      return SizedBox(
        height: 300.h,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64.sp,
                color: Colors.red[300],
              ),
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
                Icon(
                  Icons.meeting_room_outlined,
                  size: 64.sp,
                  color: Colors.grey[400],
                ),
                16.h.ph,
                Text(
                  'No Halls Found',
                  style: AppTextStyles.titleLarge(context).copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                8.h.ph,
                Text(
                  'Try adjusting your filters or search query',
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