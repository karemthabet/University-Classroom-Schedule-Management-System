import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/widgets/custom_filters_card.dart';
import 'package:whatsapp/core/helper/extensions.dart';

class AllHallsBody extends StatefulWidget {
  final Function(Map<String, dynamic>)? onHallSelected;

  const AllHallsBody({super.key, this.onHallSelected});

  @override
  State<AllHallsBody> createState() => _AllHallsBodyState();
}

class _AllHallsBodyState extends State<AllHallsBody> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedFaculty;
  String? _selectedType;
  String? _selectedCapacity;
  String? _selectedLocation;

  final List<Map<String, dynamic>> _halls = [
    {
      'name': 'Hall 1101',
      'capacity': '100',
      'type': 'Lecture Hall',
      'faculty': 'Engineering',
      'location': 'building1,First Floor',
    },
    {
      'name': 'Hall 1102',
      'capacity': '80',
      'type': 'Lab',
      'faculty': 'Engineering',
      'location': 'building1,First Floor',
    },
    {
      'name': 'Hall 1103',
      'capacity': '120',
      'type': 'Lecture Hall',
      'faculty': 'Engineering',
      'location': 'building3,Second Floor',
    },
    {
      'name': 'Hall 1104',
      'capacity': '60',
      'type': 'Conference Room',
      'faculty': 'Engineering',
      'location': 'building2,Third Floor',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPageTitle(context),

          24.h.ph,

          _buildSearchBar(context),

          32.h.ph,

          _buildFiltersSection(context),

          32.h.ph,

          _buildHallsGrid(context),
        ],
      ),
    );
  }

  Widget _buildPageTitle(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'All Halls',
          style: AppTextStyles.displayMedium(
            context,
          ).copyWith(color: const Color(0xFF061023)),
        ),
        8.h.ph,
        Text(
          'view all halls across the faculty',
          style: AppTextStyles.bodyLarge(context).copyWith(
            color: const Color(0xFF7E7E7E),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 56.h,
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFCECECE)),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search by hall name ......',
                  hintStyle: AppTextStyles.bodyLarge(context).copyWith(
                    color: const Color(0xFF7E7E7E),
                    fontWeight: FontWeight.w500,
                  ),
                  border: InputBorder.none,
                ),
              ),
            ),
            Icon(Icons.search, color: const Color(0xFF7E7E7E), size: 24.sp),
          ],
        ),
      ),
    );
  }

  Widget _buildFiltersSection(BuildContext context) {
    return const CustomFiltersCard(
      faculties: ['Engineering', 'Medicine', 'Business', 'Arts'],
      capacities: ['50', '100', '150', '200', '250'],
      types: ['Lecture Hall', 'Lab', 'Conference Room', 'Auditorium'],
      states: ['Available', 'Occupied', 'Maintenance'],
      days: [
        'Saturday',
        'Sunday',
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
      ],
      periods: ['08:00-10:00', '10:00-12:00', '12:00-14:00', '14:00-16:00'],
      showFaculties: false,
    );
  }

  Widget _buildHallsGrid(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'All Halls',
          style: AppTextStyles.titleLarge(
            context,
          ).copyWith(color: Colors.black, fontWeight: FontWeight.w500),
        ),

        24.h.ph,

        Wrap(
          spacing: 20.w,
          runSpacing: 20.h,
          children: _halls
              .map((hall) => _buildHallCard(hall, context))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildHallCard(Map<String, dynamic> hall, BuildContext context) {
    return Container(
      width: 375.w,
      height: 350.h,
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        border: Border.all(color: const Color(0xFFE5E5E5), width: 1.0),
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24.w, 20.h, 24.w, 0),
            child: Text(
              hall['name'],
              style: AppTextStyles.titleLarge(context).copyWith(
                color: const Color(0xFF061023),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(24.w, 20.h, 24.w, 16.h),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetailRow(
                    icon: Icons.people,
                    label: 'Capacity:',
                    value: hall['capacity'],
                    context: context,
                  ),
                  18.h.ph,
                  _buildDetailRow(
                    icon: Icons.door_front_door,
                    label: 'Type:',
                    value: hall['type'],
                    context: context,
                  ),
                  18.h.ph,
                  _buildDetailRow(
                    icon: Icons.school,
                    label: 'Faculty:',
                    value: hall['faculty'],
                    context: context,
                  ),
                  18.h.ph,
                  _buildDetailRow(
                    icon: Icons.location_on,
                    label: 'Location:',
                    value: hall['location'],
                    context: context,
                  ),
                ],
              ),
            ),
          ),

          Container(
            width: double.infinity,
            padding: EdgeInsets.only(bottom: 20.h),
            child: Center(
              child: SizedBox(
                width: 140.w,
                height: 44.h,
                child: ElevatedButton(
                  onPressed: () {
                    widget.onHallSelected?.call(hall);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF12527F),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'View',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFFF5F6F7),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    required BuildContext context,
  }) {
    return Row(
      children: [
        Container(
          width: 24.w,
          height: 24.h,
          alignment: Alignment.center,
          child: Icon(icon, size: 20.sp, color: const Color(0xFF7E7E7E)),
        ),
        8.w.pw,
        Text(
          label,
          style: AppTextStyles.bodyLarge(context).copyWith(
            fontWeight: FontWeight.w500,
            color: const Color(0xFF7E7E7E),
          ),
        ),
        8.w.pw,
        Text(
          value,
          style: AppTextStyles.bodyLarge(context).copyWith(
            fontWeight: FontWeight.w500,
            color: const Color(0xFF061023),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
