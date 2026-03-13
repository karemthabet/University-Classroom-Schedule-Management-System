import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class CustomFiltersCard extends StatefulWidget {
  const CustomFiltersCard({
    super.key,
    required this.capacities,
    required this.types,
    required this.states,
    required this.days,
    required this.periods,
    this.faculties,
    this.showFaculties = false,
    this.onFilterChanged,
  });

  final List<String> capacities;
  final List<String> types;
  final List<String> states;
  final List<String> days;
  final List<String> periods;
  final List<String>? faculties;
  final bool showFaculties;
  final Function({
    String? capacity,
    String? type,
    String? state,
    String? day,
    String? period,
    String? faculty,
  })?
  onFilterChanged;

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
      capacity: _selectedCapacity == widget.capacities.first
          ? null
          : _selectedCapacity,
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
          title: AppLocalizations.of(context)!.capacity,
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
          title: AppLocalizations.of(context)!.hallType,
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
          title: AppLocalizations.of(context)!.status,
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
                title: AppLocalizations.of(context)!.day,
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
                title: AppLocalizations.of(context)!.timePeriod,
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
              style: AppTextStyles.bodyLarge(
                context,
              ).copyWith(fontWeight: FontWeight.w600, color: Colors.black87),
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
              icon: const Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.primaryBlue,
              ),
              style: AppTextStyles.bodyMedium(
                context,
              ).copyWith(color: Colors.black87),
              dropdownColor: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              items: items.map((String item) {
                final isAll = item.startsWith(
                  AppLocalizations.of(context)!.all,
                );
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
                            fontWeight: isAll
                                ? FontWeight.w400
                                : FontWeight.w500,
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
    if (item.contains(AppLocalizations.of(context)!.small) ||
        item.contains(AppLocalizations.of(context)!.empty)) {
      return Colors.green;
    } else if (item.contains(AppLocalizations.of(context)!.medium) ||
        item.contains(AppLocalizations.of(context)!.shared)) {
      return Colors.orange;
    } else if (item.contains(AppLocalizations.of(context)!.large) ||
        item.contains(AppLocalizations.of(context)!.occupied)) {
      return Colors.red;
    } else if (item.contains(AppLocalizations.of(context)!.lab)) {
      return Colors.purple;
    } else if (item.contains(AppLocalizations.of(context)!.lecture)) {
      return Colors.blue;
    }
    return AppColors.primaryBlue;
  }
}
